
from fastapi import APIRouter, HTTPException, Depends
from app.models import User
from app.models import OTPRequest, OTPVerifyRequest, ChatMessage, ChatSendRequest, ChatListRequest, Contact, ContactAddRequest, ContactListRequest, ContactDeleteRequest, CallCaptionRequest, CallCaptionResponse
from app.models import GestureData, GestureRecognitionRequest, GestureRecognitionResponse
from app.database import user_collection
from app.auth import get_password_hash, create_access_token, verify_password, oauth2_scheme
from fastapi.security import OAuth2PasswordRequestForm
from datetime import timedelta, datetime
from jose import JWTError, jwt
from app.auth import SECRET_KEY, ALGORITHM
import random
import string
import smtplib
from email.mime.text import MIMEText
import os


router = APIRouter()
otp_collection = user_collection.database.get_collection("otps")
chat_collection = user_collection.database.get_collection("chats")
contacts_collection = user_collection.database.get_collection("contacts")
gesture_collection = user_collection.database.get_collection("gestures")

# Call captioning endpoint (demo: translates text to target language)
from fastapi.responses import JSONResponse
from googletrans import Translator

@router.post('/caption', response_model=CallCaptionResponse)
async def call_caption(request: CallCaptionRequest):
    translator = Translator()
    try:
        # Translate the text to the target language
        translated = translator.translate(request.text, dest=request.language)
        return CallCaptionResponse(caption=translated.text)
    except Exception as e:
        return JSONResponse(status_code=500, content={"caption": f"Error: {str(e)}"})

# Contacts backend endpoints
@router.post('/contacts/add')
async def add_contact(request: ContactAddRequest):
    contact_doc = {
        "owner": request.owner,
        "contact_name": request.contact_name,
        "contact_email": request.contact_email
    }
    existing = await contacts_collection.find_one({"owner": request.owner, "contact_email": request.contact_email})
    if existing:
        raise HTTPException(status_code=400, detail="Contact already exists.")
    await contacts_collection.insert_one(contact_doc)
    return {"msg": "Contact added"}

@router.post('/contacts/list')
async def list_contacts(request: ContactListRequest):
    query = {"owner": request.owner}
    contacts = []
    async for doc in contacts_collection.find(query):
        doc["_id"] = str(doc["_id"])
        contacts.append(doc)
    return {"contacts": contacts}

@router.post('/contacts/delete')
async def delete_contact(request: ContactDeleteRequest):
    result = await contacts_collection.delete_one({"owner": request.owner, "contact_email": request.contact_email})
    if result.deleted_count == 0:
        raise HTTPException(status_code=404, detail="Contact not found.")
    return {"msg": "Contact deleted"}
OTP_EXPIRY_MINUTES = 10
def generate_otp(length=6):
    return ''.join(random.choices(string.digits, k=length))

# Helper to send email (Gmail SMTP)
def send_otp_email(recipient_email, otp):
    sender_email = os.getenv("SMTP_EMAIL")
    sender_password = os.getenv("SMTP_PASSWORD")
    if not sender_email or not sender_password:
        print("SMTP credentials not set in environment variables.")
        return False
    subject = "Nagish India OTP Verification"
    body = f"Your OTP code is: {otp}\nThis code will expire in {OTP_EXPIRY_MINUTES} minutes."
    msg = MIMEText(body)
    msg["Subject"] = subject
    msg["From"] = sender_email
    msg["To"] = recipient_email
    try:
        with smtplib.SMTP_SSL("smtp.gmail.com", 465) as server:
            server.login(sender_email, sender_password)
            server.sendmail(sender_email, recipient_email, msg.as_string())
        return True
    except Exception as e:
        print(f"Failed to send OTP email: {e}")
        return False


# Pydantic model for OTP request

from app.models import OTPRequest, OTPVerifyRequest

# Send OTP endpoint (accepts JSON body)
@router.post('/send-otp')
async def send_otp(request: OTPRequest):
    email = request.email
    print(f"Received send OTP request for: {email}")
    otp = generate_otp()
    expiry = datetime.utcnow() + timedelta(minutes=OTP_EXPIRY_MINUTES)
    await otp_collection.delete_many({"email": email})  # Remove old OTPs
    await otp_collection.insert_one({"email": email, "otp": otp, "expiry": expiry, "verified": False})
    try:
        sent = send_otp_email(email, otp)
        print(f"OTP send result: {sent}")
        if sent:
            return {"msg": "OTP sent to email"}
        else:
            return {"msg": "Failed to send OTP email. Check server logs."}
    except Exception as e:
        print(f"Exception in send_otp: {e}")
        return {"msg": f"Error sending OTP: {e}"}



# Verify OTP endpoint (accepts JSON body)
@router.post('/verify-otp')
async def verify_otp(request: OTPVerifyRequest):
    email = request.email
    otp = request.otp
    record = await otp_collection.find_one({"email": email, "otp": otp})
    if not record:
        raise HTTPException(status_code=400, detail="Invalid OTP")
    if record["expiry"] < datetime.utcnow():
        raise HTTPException(status_code=400, detail="OTP expired")
    await otp_collection.update_one({"_id": record["_id"]}, {"$set": {"verified": True}})
    return {"msg": "OTP verified"}

# Chat backend endpoints
@router.post('/chat/send')
async def send_chat_message(request: ChatSendRequest):
    chat_doc = {
        "sender": request.sender,
        "receiver": request.receiver,
        "message": request.message,
        "timestamp": datetime.utcnow().isoformat()
    }
    await chat_collection.insert_one(chat_doc)
    return {"msg": "Message sent"}

@router.post('/chat/list')
async def list_chat_messages(request: ChatListRequest):
    # Get all messages between user1 and user2
    query = {
        "$or": [
            {"sender": request.user1, "receiver": request.user2},
            {"sender": request.user2, "receiver": request.user1}
        ]
    }
    messages = []
    async for doc in chat_collection.find(query).sort("timestamp", 1):
        doc["_id"] = str(doc["_id"])
        messages.append(doc)
    return {"messages": messages}

@router.post('/register')
async def register(user: User):
    user_dict = user.dict()
    user_dict['password'] = get_password_hash(user_dict['password'])
    # Check OTP verification
    otp_record = await otp_collection.find_one({"email": user.email, "verified": True})
    if not otp_record:
        raise HTTPException(status_code=400, detail=f"OTP not verified for email {user.email}. Please verify OTP before registering.")
    existing = await user_collection.find_one({"username": user.username})
    if existing:
        raise HTTPException(status_code=400, detail=f"Username '{user.username}' already exists. Please choose another.")
    await user_collection.insert_one(user_dict)
    await otp_collection.delete_many({"email": user.email})  # Clean up OTPs
    return {"msg": "User registered successfully"}

@router.post('/token')
async def login(form_data: OAuth2PasswordRequestForm = Depends()):
    user = await user_collection.find_one({"username": form_data.username})
    if not user or not verify_password(form_data.password, user['password']):
        raise HTTPException(status_code=401, detail="Invalid credentials")
    access_token = create_access_token(
        data={"sub": user['username']},
        expires_delta=timedelta(minutes=30)
    )
    return {"access_token": access_token, "token_type": "bearer"}


# Protected profile endpoint
@router.get('/profile')
async def get_profile(token: str = Depends(oauth2_scheme)):
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        username: str = payload.get("sub")
        if username is None:
            raise HTTPException(status_code=401, detail="Invalid token")
    except JWTError:
        raise HTTPException(status_code=401, detail="Invalid token")
    user = await user_collection.find_one({"username": username})
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    user.pop('password', None)
    # Convert ObjectId to string for JSON serialization
    if "_id" in user:
        user["_id"] = str(user["_id"])
    return user

# Gesture recognition endpoint
@router.post('/gesture/submit', response_model=GestureRecognitionResponse)
async def submit_gesture(request: GestureRecognitionRequest):
    gesture_doc = {
        "user": request.user,
        "gesture_type": request.gesture_type,
        "data": request.data,
        "timestamp": datetime.utcnow().isoformat()
    }
    await gesture_collection.insert_one(gesture_doc)
    # Dummy recognition logic: echo gesture_type and data
    result = f"Recognized gesture: {request.gesture_type}"
    confidence = 0.95  # Placeholder confidence
    return GestureRecognitionResponse(result=result, confidence=confidence)
