FROM python:3.12-slim

RUN pip install --no-cache-dir flask scikit-learn gunicorn

WORKDIR /app
COPY serve.py .
COPY model_artifacts/ model_artifacts/

ENV AIP_HTTP_PORT=8080
EXPOSE 8080

CMD ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "1", "--timeout", "120", "serve:app"]
