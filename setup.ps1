# Create folders
New-Item -ItemType Directory -Force -Path "app"
New-Item -ItemType Directory -Force -Path "app/templates"
New-Item -ItemType Directory -Force -Path "model"

# Create files with code
@"
from sklearn.datasets import load_iris
from sklearn.linear_model import LogisticRegression
import joblib
import os

iris = load_iris()
X, y = iris.data, iris.target

model = LogisticRegression(max_iter=200)
model.fit(X, y)

os.makedirs("model", exist_ok=True)
joblib.dump(model, "model/model.joblib")

print("✅ Model trained and saved at model/model.joblib")
"@ | Set-Content "train_model.py"

@"
# This file can be empty, it just tells Python that app/ is a package
"@ | Set-Content "app/__init__.py"

@"
import joblib

model = joblib.load("model/model.joblib")

def predict(features: list):
    pred = model.predict([features])[0]
    prob = model.predict_proba([features]).max()
    return {"prediction": int(pred), "confidence": float(prob)}
"@ | Set-Content "app/model_loader.py"

@"
cache = {}

def get_from_cache(key):
    return cache.get(key)

def set_to_cache(key, value):
    cache[key] = value
"@ | Set-Content "app/cache.py"

@"
from fastapi import FastAPI, Request
from fastapi.responses import HTMLResponse
from fastapi.templating import Jinja2Templates
from app.model_loader import predict

app = FastAPI(title="InsightFlow Pro")

templates = Jinja2Templates(directory="app/templates")

@app.get("/", response_class=HTMLResponse)
async def home(request: Request):
    return templates.TemplateResponse("index.html", {"request": request})

@app.post("/predict")
async def get_prediction(payload: dict):
    features = payload.get("features")
    result = predict(features)
    return result
"@ | Set-Content "app/main.py"

@"
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>InsightFlow Pro - Prediction Demo</title>
  <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 min-h-screen flex items-center justify-center">
  <div class="bg-white p-8 rounded-xl shadow-lg w-full max-w-md">
    <h1 class="text-2xl font-bold mb-6 text-center">InsightFlow Pro Demo</h1>

    <form id="predictForm" class="space-y-4">
      <div>
        <label class="block mb-1 font-medium">Feature 1:</label>
        <input type="number" step="any" name="f1" class="w-full border rounded p-2" required>
      </div>
      <div>
        <label class="block mb-1 font-medium">Feature 2:</label>
        <input type="number" step="any" name="f2" class="w-full border rounded p-2" required>
      </div>
      <div>
        <label class="block mb-1 font-medium">Feature 3:</label>
        <input type="number" step="any" name="f3" class="w-full border rounded p-2" required>
      </div>
      <div>
        <label class="block mb-1 font-medium">Feature 4:</label>
        <input type="number" step="any" name="f4" class="w-full border rounded p-2" required>
      </div>

      <button type="submit" class="w-full bg-blue-600 text-white py-2 rounded hover:bg-blue-700">
        Predict
      </button>
    </form>

    <div id="result" class="mt-6 text-center font-semibold"></div>
  </div>

  <script>
    document.getElementById("predictForm").addEventListener("submit", async function (e) {
      e.preventDefault();
      const formData = new FormData(this);
      const features = [
        parseFloat(formData.get("f1")),
        parseFloat(formData.get("f2")),
        parseFloat(formData.get("f3")),
        parseFloat(formData.get("f4"))
      ];

      const response = await fetch("/predict", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ features })
      });

      const data = await response.json();
      document.getElementById("result").innerText =
        `Prediction: ${data.prediction} (Confidence: ${data.confidence.toFixed(2)})`;
    });
  </script>
</body>
</html>
"@ | Set-Content "app/templates/index.html"

@"
fastapi
uvicorn
joblib
scikit-learn
jinja2
python-multipart
"@ | Set-Content "requirements.txt"
