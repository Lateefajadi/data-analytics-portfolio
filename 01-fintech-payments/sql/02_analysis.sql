-- Practice analysis queries (MySQL 8.0+). Each block answers one business question.

-- Q1. Monthly approved volume and approval rate
SELECT DATE_FORMAT(transaction_ts, '%Y-%m') AS month,
       COUNT(*) AS attempts,
       SUM(status = 'Approved') AS approved,
       ROUND(100 * AVG(status = 'Approved'), 2) AS approval_rate_pct,
       ROUND(SUM(CASE WHEN status = 'Approved' THEN amount_ngn END), 2) AS approved_value_ngn
FROM transactions
GROUP BY month
ORDER BY month;

-- Q2. Top 10 merchant categories by approved value, with share of total
SELECT m.category,
       ROUND(SUM(t.amount_ngn), 2) AS approved_value_ngn,
       ROUND(100 * SUM(t.amount_ngn) / SUM(SUM(t.amount_ngn)) OVER (), 2) AS share_pct
FROM transactions t
JOIN merchants m ON m.merchant_id = t.merchant_id
WHERE t.status = 'Approved'
GROUP BY m.category
ORDER BY approved_value_ngn DESC
LIMIT 10;

-- Q3. Chargeback rate by merchant risk tier
SELECT m.risk_tier,
       COUNT(DISTINCT t.transaction_id) AS approved_txns,
       COUNT(cb.chargeback_id) AS chargebacks,
       ROUND(100 * COUNT(cb.chargeback_id) / COUNT(DISTINCT t.transaction_id), 3) AS chargeback_rate_pct
FROM transactions t
JOIN merchants m ON m.merchant_id = t.merchant_id
LEFT JOIN chargebacks cb ON cb.transaction_id = t.transaction_id
WHERE t.status = 'Approved'
GROUP BY m.risk_tier
ORDER BY chargeback_rate_pct DESC;

-- Q4. Customer value: top 20 customers by lifetime approved spend, with segment
WITH spend AS (
  SELECT customer_id, SUM(amount_ngn) AS total_spend, COUNT(*) AS txn_count
  FROM transactions
  WHERE status = 'Approved'
  GROUP BY customer_id
)
SELECT c.customer_id, c.segment, c.region, s.txn_count,
       ROUND(s.total_spend, 2) AS total_spend_ngn
FROM spend s
JOIN customers c ON c.customer_id = s.customer_id
ORDER BY s.total_spend DESC
LIMIT 20;

-- Q5. Decline reasons and their share of declines
SELECT decline_reason,
       COUNT(*) AS declines,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_of_declines_pct
FROM transactions
WHERE status = 'Declined'
GROUP BY decline_reason
ORDER BY declines DESC;

-- Q6. Channel performance: approval rate and average ticket size
SELECT channel,
       COUNT(*) AS attempts,
       ROUND(100 * AVG(status = 'Approved'), 2) AS approval_rate_pct,
       ROUND(AVG(CASE WHEN status = 'Approved' THEN amount_ngn END), 2) AS avg_approved_ticket_ngn
FROM transactions
GROUP BY channel;

-- Q7. Customers who transacted every month of 2025 (retention check)
SELECT customer_id
FROM transactions
WHERE status = 'Approved' AND YEAR(transaction_ts) = 2025
GROUP BY customer_id
HAVING COUNT(DISTINCT DATE_FORMAT(transaction_ts, '%m')) = 12;

-- Q8. Running 30-day approved value by day (window function)
WITH daily AS (
  SELECT DATE(transaction_ts) AS day, SUM(amount_ngn) AS value_ngn
  FROM transactions
  WHERE status = 'Approved'
  GROUP BY day
)
SELECT day,
       ROUND(value_ngn, 2) AS value_ngn,
       ROUND(SUM(value_ngn) OVER (ORDER BY day ROWS BETWEEN 29 PRECEDING AND CURRENT ROW), 2) AS rolling_30d_ngn
FROM daily
ORDER BY day;
