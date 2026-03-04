from pydantic import BaseModel
# Contact model
class Contact(BaseModel):
    owner: str  # username of the user who owns the contact list
    contact_name: str
    contact_email: str

# Request model for adding a contact
class ContactAddRequest(BaseModel):
    owner: str
    contact_name: str
    contact_email: str

# Request model for listing contacts
class ContactListRequest(BaseModel):
    owner: str

# Request model for deleting a contact
class ContactDeleteRequest(BaseModel):
    owner: str
    contact_email: str


class User(BaseModel):
    username: str
    email: str
    password: str


# Model for sending OTP
class OTPRequest(BaseModel):
    email: str

# Model for verifying OTP
class OTPVerifyRequest(BaseModel):
    email: str
    otp: str


# Chat message model
class ChatMessage(BaseModel):
    sender: str
    receiver: str
    message: str
    timestamp: str  # ISO format string

# Request model for sending a chat message
class ChatSendRequest(BaseModel):
    sender: str
    receiver: str
    message: str

# Request model for listing chat messages between two users
class ChatListRequest(BaseModel):
    user1: str
    user2: str

# Model for call captioning request
class CallCaptionRequest(BaseModel):
    text: str  # Text or transcript from audio
    language: str  # Target Indian language (e.g., 'hi' for Hindi, 'ta' for Tamil)

# Model for call captioning response
class CallCaptionResponse(BaseModel):
    caption: str

# Gesture backend models
class GestureData(BaseModel):
    user: str  # username or session id
    gesture_type: str  # e.g., 'sign', 'touch', 'swipe', etc.
    data: dict  # raw gesture data (coordinates, image, etc.)
    timestamp: str  # ISO format string

class GestureRecognitionRequest(BaseModel):
    user: str
    gesture_type: str
    data: dict

class GestureRecognitionResponse(BaseModel):
    result: str  # recognized action or text
    confidence: float  # recognition confidence
