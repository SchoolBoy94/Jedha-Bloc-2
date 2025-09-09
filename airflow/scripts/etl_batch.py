import os
import psycopg2
from decimal import Decimal

OLTP_CONN = dict(host="oltp_db", dbname=os.getenv("OLTP_POSTGRES_DB"),
                 user=os.getenv("OLTP_POSTGRES_USER"), password=os.getenv("OLTP_POSTGRES_PASSWORD"))
DW_CONN   = dict(host="dw_db",   dbname=os.getenv("DW_POSTGRES_DB"),
                 user=os.getenv("DW_POSTGRES_USER"),   password=os.getenv("DW_POSTGRES_PASSWORD"))

EUR_RATES = {"EUR": Decimal("1.0"), "USD": Decimal("0.92")}

def run_batch(**_):
    with psycopg2.connect(**OLTP_CONN) as c1, c1.cursor() as cur1:
        cur1.execute("""
            SELECT t.txn_id, t.created_at::date as date_id, m.merchant_id, c.customer_id, pm.pm_id, d.device_id,
                   t.amount_cents, t.currency, t.status, t.fraud_score
            FROM transactions t
            JOIN merchants m ON t.merchant_id=m.merchant_id
            JOIN customers c ON t.customer_id=c.customer_id
            JOIN payment_methods pm ON t.pm_id=pm.pm_id
            JOIN devices d ON t.device_id=d.device_id
            WHERE t.created_at >= now() - interval '2 hours';
        """)
        rows = cur1.fetchall()

    with psycopg2.connect(**DW_CONN) as c2:
        c2.autocommit = False
        cur2 = c2.cursor()
        for (txn_id, date_id, merchant_id, customer_id, pm_id, device_id, amount_cents, currency, status, fraud_score) in rows:
            amount_eur = (Decimal(amount_cents)/100) * EUR_RATES.get(currency, Decimal("1.0"))
            cur2.execute("INSERT INTO dim_date(date_id, year, month, day, dow) VALUES(%s, EXTRACT(YEAR FROM %s), EXTRACT(MONTH FROM %s), EXTRACT(DAY FROM %s), EXTRACT(DOW FROM %s)) ON CONFLICT (date_id) DO NOTHING;", (date_id, date_id, date_id, date_id, date_id))
            cur2.execute("INSERT INTO dim_merchant(merchant_id, name, country_code) SELECT %s, NULL::text, NULL::char(2) ON CONFLICT DO NOTHING;", (merchant_id,))
            cur2.execute("INSERT INTO dim_customer(customer_id, country_code) SELECT %s, NULL::char(2) ON CONFLICT DO NOTHING;", (customer_id,))
            cur2.execute("INSERT INTO dim_payment_method(pm_id, type) SELECT %s, NULL::text ON CONFLICT DO NOTHING;", (pm_id,))
            cur2.execute("INSERT INTO dim_device(device_id, device_type) SELECT %s, NULL::text ON CONFLICT DO NOTHING;", (device_id,))
            cur2.execute("""
                INSERT INTO fact_transactions(txn_id, date_id, merchant_key, customer_key, pm_key, device_key, amount_eur, status, fraud_score)
                SELECT %s, %s,
                       (SELECT merchant_key FROM dim_merchant WHERE merchant_id=%s LIMIT 1),
                       (SELECT customer_key FROM dim_customer WHERE customer_id=%s LIMIT 1),
                       (SELECT pm_key FROM dim_payment_method WHERE pm_id=%s LIMIT 1),
                       (SELECT device_key FROM dim_device WHERE device_id=%s LIMIT 1),
                       %s, %s, %s
                ON CONFLICT (txn_id) DO UPDATE SET amount_eur=EXCLUDED.amount_eur, status=EXCLUDED.status, fraud_score=EXCLUDED.fraud_score;
            """, (txn_id, date_id, merchant_id, customer_id, pm_id, device_id, amount_eur, status, fraud_score))
        c2.commit()
