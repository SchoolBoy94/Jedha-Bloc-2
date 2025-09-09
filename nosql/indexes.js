db = db.getSiblingDB("stripe");

db.createCollection("risk_events");
db.risk_events.createIndex({ txn_id: 1 }, { unique: true });
db.risk_events.createIndex({ created_at: -1 });
db.risk_events.createIndex({ fraud_score: -1 });

db.createCollection("clickstream");
db.clickstream.createIndex({ user_id: 1, ts: -1 });
