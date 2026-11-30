"""Trains a tiny sklearn sentiment classifier and exports it for Vertex AI."""

import pickle
import os
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import Pipeline

texts = [
    "This service is running great", "Everything works perfectly", "Fast response time",
    "Deployment succeeded", "No errors in the logs", "System healthy and stable",
    "Service is down", "Error 500 internal server error", "Deployment failed",
    "Connection timeout", "Out of memory crash", "High latency detected",
]
labels = [1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0]  # 1=positive, 0=negative

model = Pipeline([
    ("tfidf", TfidfVectorizer(max_features=100)),
    ("clf", LogisticRegression()),
])
model.fit(texts, labels)

os.makedirs("model_artifacts", exist_ok=True)
with open("model_artifacts/model.pkl", "wb") as f:
    pickle.dump(model, f)

print("Model exported to model_artifacts/model.pkl")
print(f"Test: '{texts[0]}' → {'positive' if model.predict([texts[0]])[0] == 1 else 'negative'}")
print(f"Test: '{texts[6]}' → {'positive' if model.predict([texts[6]])[0] == 1 else 'negative'}")
