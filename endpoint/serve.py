"""Flask prediction server for Vertex AI custom container."""

import pickle
import os
from flask import Flask, jsonify, request

app = Flask(__name__)

with open("model_artifacts/model.pkl", "rb") as f:
    model = pickle.load(f)


@app.route("/predict", methods=["POST"])
def predict():
    data = request.get_json()
    instances = data.get("instances", [])
    predictions = []
    for instance in instances:
        text = instance if isinstance(instance, str) else instance.get("text", "")
        pred = model.predict([text])[0]
        prob = model.predict_proba([text])[0].tolist()
        predictions.append({
            "label": "positive" if pred == 1 else "negative",
            "confidence": max(prob),
        })
    return jsonify({"predictions": predictions})


@app.route("/health", methods=["GET"])
def health():
    return jsonify({"status": "healthy"})


if __name__ == "__main__":
    port = int(os.environ.get("AIP_HTTP_PORT", 8080))
    app.run(host="0.0.0.0", port=port)
