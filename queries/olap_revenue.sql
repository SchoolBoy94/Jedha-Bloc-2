SELECT f.date_id AS date,
       SUM(f.amount_eur) AS revenue,
       COUNT(*) AS tx_count
FROM fact_transactions f
GROUP BY f.date_id
ORDER BY date DESC
LIMIT 100;
