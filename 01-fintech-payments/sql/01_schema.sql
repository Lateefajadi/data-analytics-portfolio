-- MySQL 8.0+ schema for the payments practice dataset (synthetic data)
DROP TABLE IF EXISTS chargebacks;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS merchants;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
  customer_id  VARCHAR(10) PRIMARY KEY,
  signup_date  DATE NOT NULL,
  region       VARCHAR(30) NOT NULL,
  segment      VARCHAR(20) NOT NULL,
  age_band     VARCHAR(10) NOT NULL
);

CREATE TABLE merchants (
  merchant_id   VARCHAR(10) PRIMARY KEY,
  merchant_name VARCHAR(60) NOT NULL,
  category      VARCHAR(40) NOT NULL,
  risk_tier     VARCHAR(10) NOT NULL
);

CREATE TABLE transactions (
  transaction_id VARCHAR(12) PRIMARY KEY,
  customer_id    VARCHAR(10) NOT NULL,
  merchant_id    VARCHAR(10) NOT NULL,
  transaction_ts DATETIME NOT NULL,
  amount_ngn     DECIMAL(14,2) NOT NULL,
  channel        VARCHAR(10) NOT NULL,
  status         VARCHAR(10) NOT NULL,
  decline_reason VARCHAR(40),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (merchant_id) REFERENCES merchants(merchant_id),
  INDEX idx_txn_ts (transaction_ts),
  INDEX idx_txn_customer (customer_id),
  INDEX idx_txn_merchant (merchant_id)
);

CREATE TABLE chargebacks (
  chargeback_id  VARCHAR(10) PRIMARY KEY,
  transaction_id VARCHAR(12) NOT NULL,
  opened_date    DATE NOT NULL,
  reason         VARCHAR(40) NOT NULL,
  outcome        VARCHAR(20) NOT NULL,
  FOREIGN KEY (transaction_id) REFERENCES transactions(transaction_id)
);

-- Load (run from this folder with: mysql --local-infile=1 -u USER -p DB < sql/01_schema.sql, then the loads below)
-- LOAD DATA LOCAL INFILE 'data/customers.csv'    INTO TABLE customers    FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES;
-- LOAD DATA LOCAL INFILE 'data/merchants.csv'    INTO TABLE merchants    FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES;
-- LOAD DATA LOCAL INFILE 'data/transactions.csv' INTO TABLE transactions FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES;
-- LOAD DATA LOCAL INFILE 'data/chargebacks.csv'  INTO TABLE chargebacks  FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES;
