INSERT INTO merchants (name, country_code) VALUES ('Acme Inc', 'US'), ('Shopify EU', 'FR');
INSERT INTO customers (email, phone, country_code) VALUES ('a@x.com','+33123456789','FR'), ('b@x.com','+49123456789','DE');
INSERT INTO payment_methods (customer_id, type, last4) VALUES (1,'card','4242'), (2,'card','1881');
INSERT INTO devices (device_type, user_agent) VALUES ('mobile','Mozilla/5.0'),('desktop','Mozilla/5.0');
INSERT INTO transactions (merchant_id, customer_id, pm_id, device_id, amount_cents, currency, status, ip, location, fraud_score)
VALUES (1,1,1,1, 2599,'EUR','successful','192.168.1.10','Paris', 2.1),
       (2,2,2,2, 1099,'EUR','failed','192.168.1.20','Berlin', 7.5);
