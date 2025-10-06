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
