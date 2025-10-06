import joblib

model = joblib.load("model/model.joblib")

def predict(features: list):
    pred = model.predict([features])[0]
    prob = model.predict_proba([features]).max()
    return {"prediction": int(pred), "confidence": float(prob)}
