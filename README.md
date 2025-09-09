# Stripe — Déploiement (OLTP + ETL batch + DW + NoSQL)

## Démarrage

1. `cp .env .env` et adaptez les variables.
2. `docker compose up -d --build`
3. Airflow: http://localhost:8080 (admin/admin)
4. Lancez le DAG `stripe_batch_dw`, puis `stripe_dw_aggregations`.
5. Vérifiez:
   - DW (port 5434): `SELECT * FROM mv_revenue_daily LIMIT 10;`
   - Mongo: `risk_events` (si vous poussez des messages Kafka)

## Structure

- OLTP: Postgres (port 5433) — `db/oltp_init.sql`, `db/seed_oltp.sql`
- ETL: Airflow + `airflow/scripts/etl_batch.py`
- DW: Postgres (port 5434) — `db/dw_init.sql`, `mv_revenue_daily`
- NoSQL: MongoDB — `nosql/indexes.js`
- Streaming (optionnel): Kafka + `streaming/consumer_fraud_scoring.py`

## Sécurité

- RLS, rôles, vue masquée: `db/security_compliance.sql`
- Secrets: utilisez `.env`, évitez de commiter les vrais secrets.
