import numpy as np
import pandas as pd
from tensorflow import keras
from tensorflow.keras import layers

# Load the Sign Language MNIST dataset (update path as needed)
train = pd.read_csv('sign_mnist_train.csv')
test = pd.read_csv('sign_mnist_test.csv')

X_train = train.iloc[:, 1:].values.reshape(-1, 28, 28, 1) / 255.0
y_train = keras.utils.to_categorical(train.iloc[:, 0], num_classes=25)
X_test = test.iloc[:, 1:].values.reshape(-1, 28, 28, 1) / 255.0
y_test = keras.utils.to_categorical(test.iloc[:, 0], num_classes=25)

model = keras.Sequential([
    layers.Conv2D(32, (3,3), activation='relu', input_shape=(28,28,1)),
    layers.MaxPooling2D(2,2),
    layers.Conv2D(64, (3,3), activation='relu'),
    layers.MaxPooling2D(2,2),
    layers.Flatten(),
    layers.Dense(128, activation='relu'),
    layers.Dense(25, activation='softmax')
])

model.compile(optimizer='adam', loss='categorical_crossentropy', metrics=['accuracy'])
model.fit(X_train, y_train, epochs=5, validation_data=(X_test, y_test))
model.save('model.h5')
