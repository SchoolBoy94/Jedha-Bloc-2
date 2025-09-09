FROM python:3.11-slim
WORKDIR /app
RUN pip install kafka-python pymongo
COPY consumer_fraud_scoring.py .
CMD ["python", "consumer_fraud_scoring.py"]
