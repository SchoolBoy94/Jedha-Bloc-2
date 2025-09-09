CREATE ROLE dba NOINHERIT LOGIN;
CREATE ROLE analyst LOGIN;
CREATE ROLE app LOGIN;

GRANT USAGE ON SCHEMA public TO analyst, app;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO analyst;
GRANT SELECT, INSERT, UPDATE ON transactions TO app;

ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
CREATE POLICY merchant_scope ON transactions
  USING (merchant_id::text = current_setting('app.merchant_id', true));

CREATE VIEW v_transactions_masked AS
SELECT txn_id, merchant_id, amount_cents, currency, status, created_at,
       NULL::inet AS ip, NULL::text AS location, fraud_score
FROM transactions;

REVOKE ALL ON transactions FROM analyst;
GRANT SELECT ON v_transactions_masked TO analyst;

ALTER SYSTEM SET log_statement = 'ddl';
