CREATE TABLE dim_date (
  date_id DATE PRIMARY KEY,
  year INT, month INT, day INT, dow INT
);

CREATE TABLE dim_merchant (
  merchant_key BIGSERIAL PRIMARY KEY,
  merchant_id BIGINT,
  name TEXT,
  country_code CHAR(2)
);

CREATE TABLE dim_customer (
  customer_key BIGSERIAL PRIMARY KEY,
  customer_id BIGINT,
  country_code CHAR(2)
);

CREATE TABLE dim_payment_method (
  pm_key BIGSERIAL PRIMARY KEY,
  pm_id BIGINT,
  type TEXT
);

CREATE TABLE dim_device (
  device_key BIGSERIAL PRIMARY KEY,
  device_id BIGINT,
  device_type TEXT
);

CREATE TABLE fact_transactions (
  txn_id BIGINT PRIMARY KEY,
  date_id DATE REFERENCES dim_date(date_id),
  merchant_key BIGINT REFERENCES dim_merchant(merchant_key),
  customer_key BIGINT REFERENCES dim_customer(customer_key),
  pm_key BIGINT REFERENCES dim_payment_method(pm_key),
  device_key BIGINT REFERENCES dim_device(device_key),
  amount_eur NUMERIC(12,2),
  status TEXT,
  fraud_score NUMERIC(5,2)
);



CREATE INDEX ON fact_transactions (date_id);

ALTER TABLE dim_merchant       ADD CONSTRAINT uq_dim_merchant_merchant_id UNIQUE (merchant_id);
ALTER TABLE dim_customer       ADD CONSTRAINT uq_dim_customer_customer_id UNIQUE (customer_id);
ALTER TABLE dim_payment_method ADD CONSTRAINT uq_dim_payment_pm_id UNIQUE (pm_id);
ALTER TABLE dim_device         ADD CONSTRAINT uq_dim_device_device_id UNIQUE (device_id);
