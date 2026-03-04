from fastapi import APIRouter, UploadFile, File
from fastapi.responses import JSONResponse
from PIL import Image
import io

router = APIRouter(prefix="/gesture")

# Dummy ML model for gesture recognition
# Replace with actual ML model inference

from app.gesture_model import predict_gesture

@router.post('/gesture/recognize')
async def gesture_recognize(file: UploadFile = File(...)):
    image_bytes = await file.read()
    result = recognize_gesture(image_bytes)
    return JSONResponse(content=result)
@router.post('/gesture/recognize')
async def gesture_recognize(file: UploadFile = File(...)):
    image_bytes = await file.read()
    gesture, confidence = predict_gesture(image_bytes)
    return JSONResponse(content={"gesture": gesture, "confidence": confidence})
