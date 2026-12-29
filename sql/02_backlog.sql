-- Open on a date means received by then and not closed yet.
-- Counting it this way gives the backlog for any day without storing daily snapshots.
SELECT p.year,
       COUNT(CASE WHEN r.received <= p.last_day AND (r.closed IS NULL OR r.closed > p.last_day) THEN 1 END) AS open_requests,
       COUNT(CASE WHEN r.received BETWEEN p.first_day AND p.last_day THEN 1 END) AS received,
       COUNT(CASE WHEN r.closed BETWEEN p.first_day AND p.last_day AND r.status = 'Completed' THEN 1 END) AS completed,
       COUNT(CASE WHEN r.closed BETWEEN p.first_day AND p.last_day AND r.status <> 'Completed' THEN 1 END) AS canceled,
       SUM(CASE WHEN r.received <= p.last_day AND (r.closed IS NULL OR r.closed > p.last_day) THEN r.contract_value END) AS open_value
FROM period p
CROSS JOIN pipeline r
GROUP BY p.year
ORDER BY p.year;
