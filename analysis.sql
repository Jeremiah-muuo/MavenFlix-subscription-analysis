-- Setup: paid subscriptions only, blank cancel dates as NULL
DROP VIEW IF EXISTS subs;
CREATE VIEW subs AS
SELECT customer_id, created_date AS created, NULLIF(canceled_date, '') AS canceled
FROM raw
WHERE was_subscription_paid = 'Yes';

-- How have subscriptions trended over time?
WITH RECURSIVE m(start) AS (
  SELECT '2022-09-01'
  UNION ALL
  SELECT date(start, '+1 month') FROM m WHERE start < '2023-09-01'
)
SELECT strftime('%Y-%m', start) AS month,
       SUM(created >= start AND created < date(start, '+1 month')) AS new_subs,
       SUM(canceled IS NOT NULL AND canceled >= start
           AND canceled < date(start, '+1 month')) AS canceled_subs,
       SUM(created < date(start, '+1 month')
           AND (canceled IS NULL OR canceled >= date(start, '+1 month'))) AS active_at_end
FROM m CROSS JOIN subs
GROUP BY start
ORDER BY start;

-- What percentage of customers have subscribed for 5 months or more?
-- eligible = joined at least 5 months before the last date in the data
WITH c AS (
  SELECT customer_id,
         MAX(COALESCE(canceled, '2023-09-08') >= date(created, '+5 months')) AS five_plus,
         MAX(created <= date('2023-09-08', '-5 months')) AS eligible
  FROM subs
  GROUP BY customer_id
)
SELECT COUNT(*) AS customers,
       SUM(five_plus) AS five_plus,
       ROUND(100.0 * SUM(five_plus) / COUNT(*), 1) AS pct_of_all,
       SUM(eligible) AS eligible,
       ROUND(100.0 * SUM(five_plus) / SUM(eligible), 1) AS pct_of_eligible
FROM c;

-- What month has the highest and lowest retention?
-- share of subscriptions active on the 1st that were not canceled that month
WITH RECURSIVE m(start) AS (
  SELECT '2022-10-01'
  UNION ALL
  SELECT date(start, '+1 month') FROM m WHERE start < '2023-08-01'
)
SELECT strftime('%Y-%m', start) AS month,
       COUNT(*) AS active_at_start,
       ROUND(100.0 * SUM(canceled IS NULL OR canceled >= date(start, '+1 month'))
             / COUNT(*), 1) AS retention_pct
FROM m
JOIN subs ON created < start AND (canceled IS NULL OR canceled >= start)
GROUP BY start
ORDER BY retention_pct DESC;
