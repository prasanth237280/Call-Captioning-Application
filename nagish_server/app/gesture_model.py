# gesture_model.py
# Example: Load a pretrained Keras model for static hand gesture recognition


import tensorflow as tf
import numpy as np
from PIL import Image
import io
import os

# Load your trained model using absolute path
model_path = os.path.join(os.path.dirname(__file__), 'model.h5')
model = tf.keras.models.load_model(model_path)

# Map class indices to letters (Sign Language MNIST: 0=A, 1=B, ..., 8=I, 9=K, ..., 24=Y; J and Z are not included)
CLASS_LABELS = [
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I',
    'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y'
]

def preprocess_image(image_bytes):
    image = Image.open(io.BytesIO(image_bytes)).convert('L')  # grayscale
    image = image.resize((28, 28))
    arr = np.array(image) / 255.0
    arr = arr.reshape(1, 28, 28, 1)
    return arr

def predict_gesture(image_bytes):
    arr = preprocess_image(image_bytes)
    preds = model.predict(arr)
    idx = np.argmax(preds)
    gesture = CLASS_LABELS[idx]
    confidence = float(np.max(preds))
    return gesture, confidence
