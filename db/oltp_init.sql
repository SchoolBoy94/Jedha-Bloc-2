CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE merchants (
  merchant_id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  country_code CHAR(2) NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE customers (
  customer_id BIGSERIAL PRIMARY KEY,
  email TEXT NOT NULL,
  phone TEXT,
  country_code CHAR(2),
  created_at TIMESTAMPTZ DEFAULT now(),
  email_hash BYTEA GENERATED ALWAYS AS (digest(email, 'sha256')) STORED
);

CREATE TABLE payment_methods (
  pm_id BIGSERIAL PRIMARY KEY,
  customer_id BIGINT REFERENCES customers(customer_id),
  type TEXT CHECK (type IN ('card','paypal','bank_transfer')),
  last4 TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE devices (
  device_id BIGSERIAL PRIMARY KEY,
  device_type TEXT,
  user_agent TEXT
);

CREATE TABLE transactions (
  txn_id BIGSERIAL PRIMARY KEY,
  merchant_id BIGINT REFERENCES merchants(merchant_id),
  customer_id BIGINT REFERENCES customers(customer_id),
  pm_id BIGINT REFERENCES payment_methods(pm_id),
  device_id BIGINT REFERENCES devices(device_id),
  amount_cents BIGINT NOT NULL,
  currency CHAR(3) NOT NULL,
  status TEXT CHECK (status IN ('successful','failed','refunded')) NOT NULL,
  ip INET,
  location TEXT,
  fraud_score NUMERIC(5,2) DEFAULT 0.0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX ON transactions (created_at);
CREATE INDEX ON transactions (merchant_id);
CREATE INDEX ON transactions (customer_id);
CREATE INDEX ON transactions (status);

CREATE TABLE audit_log (
  id BIGSERIAL PRIMARY KEY,
  actor TEXT,
  action TEXT,
  entity TEXT,
  entity_id BIGINT,
  at TIMESTAMPTZ DEFAULT now()
);

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END; $$ LANGUAGE plpgsql;

CREATE TRIGGER trg_txn_updated
BEFORE UPDATE ON transactions
FOR EACH ROW EXECUTE FUNCTION set_updated_at();
