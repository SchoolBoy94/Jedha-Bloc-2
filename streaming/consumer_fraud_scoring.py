import os, json, random
from kafka import KafkaConsumer
from pymongo import MongoClient

broker = os.getenv("KAFKA_BROKER", "kafka:9092")
topic = os.getenv("TRANSACTIONS_TOPIC", "transactions")
client = MongoClient(os.getenv("MONGO_URI", "mongodb://mongo:27017"))
col = client[os.getenv("MONGO_DB", "stripe")]["risk_events"]

# Champs requis pour considérer le message comme valide
REQUIRED = {"txn_id", "amount_eur", "created_at"}

consumer = KafkaConsumer(
    topic,
    bootstrap_servers=[broker],
    value_deserializer=lambda v: json.loads(v.decode("utf-8")),
    auto_offset_reset="earliest",
    enable_auto_commit=True,
)

for msg in consumer:
    txn = msg.value

    # 1) Validation minimale de présence des champs
    if not isinstance(txn, dict) or not REQUIRED.issubset(txn):
        print("[skip] invalid payload (missing keys):", txn)
        continue

    # 2) Normalisations/rattrapages très simples
    try:
        txn_id = int(txn["txn_id"])
    except Exception:
        print("[skip] invalid txn_id:", txn.get("txn_id"))
        continue

    try:
        amount_eur = float(txn["amount_eur"])
    except Exception:
        print("[skip] invalid amount_eur:", txn.get("amount_eur"))
        continue

    created_at = txn.get("created_at")  # on laisse en string ISO tel quel
    ip = txn.get("ip")
    location = txn.get("location")

    # 3) Scoring (démo)
    fraud_score = min(10.0, (amount_eur) + random.random() * 2)

    doc = {
        "txn_id": txn_id,
        "fraud_score": round(fraud_score, 2),
        "signals": {"ip": ip, "geo": location},
        "created_at": created_at,
    }

    # 4) Upsert idempotent dans Mongo
    try:
        col.update_one({"txn_id": txn_id}, {"$set": doc}, upsert=True)
    except Exception as e:
        print("[risk_events upsert error]", e)
