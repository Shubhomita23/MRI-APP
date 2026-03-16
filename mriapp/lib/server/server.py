"""
FastAPI server to host the Alzheimer/Dementia MRI classification model.
Hosts privately on your laptop — run with: uvicorn server:app --host 0.0.0.0 --port 8000
"""

from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import torch
import torch.nn as nn
import torchvision.transforms as transforms
from PIL import Image
import io
import numpy as np
import uvicorn
from typing import Dict, Any

# ─── Model Architecture (must match best_alzheimer_model.pth exactly) ───────
class AlzheimerCNN(nn.Module):
    def __init__(self, num_classes: int = 4):
        super(AlzheimerCNN, self).__init__()

        # Named 'conv_layers' to match saved state dict
        self.conv_layers = nn.Sequential(
            # Block 1 — 32 feature maps
            nn.Conv2d(3, 32, kernel_size=3, padding=1),
            nn.BatchNorm2d(32),
            nn.ReLU(inplace=True),
            nn.MaxPool2d(2, 2),

            # Block 2 — 64 feature maps
            nn.Conv2d(32, 64, kernel_size=3, padding=1),
            nn.BatchNorm2d(64),
            nn.ReLU(inplace=True),
            nn.MaxPool2d(2, 2),

            # Block 3 — 128 feature maps
            nn.Conv2d(64, 128, kernel_size=3, padding=1),
            nn.BatchNorm2d(128),
            nn.ReLU(inplace=True),
            nn.MaxPool2d(2, 2),
        )

        # Named 'classifier' to match saved state dict
        self.classifier = nn.Sequential(
            nn.Flatten(),
            nn.Linear(128 * 8 * 8, 256),
            nn.ReLU(inplace=True),
            nn.Dropout(0.5),
            nn.Linear(256, num_classes),
        )

    def forward(self, x):
        x = self.conv_layers(x)
        x = self.classifier(x)
        return x


# ─── Class Labels (from Falah/Alzheimer_MRI dataset) ────────────────────────
CLASS_LABELS = [
    "Non Demented",
    "Very Mild Demented",
    "Mild Demented",
    "Moderate Demented",
]

CLASS_DESCRIPTIONS = {
    "Non Demented":        "No signs of Alzheimer's disease detected.",
    "Very Mild Demented":  "Very early stage — subtle memory lapses. Recommend routine monitoring.",
    "Mild Demented":       "Early-to-moderate stage — noticeable memory & cognitive issues.",
    "Moderate Demented":   "Advanced stage — significant cognitive decline. Immediate medical consultation advised.",
}

# ─── Image Preprocessing (must match training pipeline) ─────────────────────
TRANSFORM = transforms.Compose([
    transforms.Resize((64, 64)),
    transforms.RandomHorizontalFlip(p=0.0),   # no augmentation at inference
    transforms.ToTensor(),
    transforms.Normalize(
        mean=[0.485, 0.456, 0.406],   # ImageNet stats (used in training)
        std=[0.229, 0.224, 0.225],
    ),
])


# ─── App Setup ───────────────────────────────────────────────────────────────
app = FastAPI(
    title="Dementia MRI Classifier API",
    description="Classifies brain MRI scans into Alzheimer's disease stages.",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # change to your Flutter app's IP in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Global model variable
model: AlzheimerCNN | None = None
device = torch.device("cuda" if torch.cuda.is_available() else "cpu")


@app.on_event("startup")
async def load_model():
    global model
    model = AlzheimerCNN(num_classes=len(CLASS_LABELS))
    try:
        state = torch.load("best_alzheimer_model.pth", map_location=device)
        model.load_state_dict(state)
        model.to(device)
        model.eval()
        print(f"✅ Model loaded on {device}")
    except FileNotFoundError:
        print("⚠️  best_alzheimer_model.pth not found — place it in the same directory as server.py")
        raise RuntimeError("Model file not found.")


# ─── Routes ──────────────────────────────────────────────────────────────────
@app.get("/health")
async def health_check() -> Dict[str, str]:
    return {"status": "ok", "device": str(device)}


@app.post("/predict")
async def predict(file: UploadFile = File(...)) -> Dict[str, Any]:
    """
    Accepts a JPEG/PNG brain MRI image and returns:
      - predicted_class: label string
      - confidence: float 0–1
      - all_probabilities: dict of label -> probability
      - description: clinical note string
    """
    if model is None:
        raise HTTPException(status_code=503, detail="Model not loaded.")

    # Validate file type
    if file.content_type not in ("image/jpeg", "image/png", "image/jpg"):
        raise HTTPException(status_code=400, detail="Only JPEG/PNG images are accepted.")

    # Read and preprocess image
    try:
        contents = await file.read()
        image = Image.open(io.BytesIO(contents)).convert("RGB")
        tensor = TRANSFORM(image).unsqueeze(0).to(device)  # [1, 3, 64, 64]
    except Exception as e:
        raise HTTPException(status_code=400, detail=f"Image processing failed: {str(e)}")

    # Inference
    with torch.no_grad():
        logits = model(tensor)                           # [1, 4]
        probs = torch.softmax(logits, dim=1)[0]          # [4]
        pred_idx = int(torch.argmax(probs).item())
        confidence = float(probs[pred_idx].item())

    predicted_class = CLASS_LABELS[pred_idx]
    all_probs = {CLASS_LABELS[i]: round(float(probs[i].item()), 4) for i in range(len(CLASS_LABELS))}

    return {
        "predicted_class": predicted_class,
        "confidence": round(confidence, 4),
        "all_probabilities": all_probs,
        "description": CLASS_DESCRIPTIONS[predicted_class],
    }


if __name__ == "__main__":
    uvicorn.run("server:app", host="0.0.0.0", port=8000, reload=False)