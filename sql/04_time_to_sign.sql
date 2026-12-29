-- The median, so a few very long contracts don't skew the answer.
-- Requests with no needed-by date are left out of the on-time share, not counted as late.
SELECT p.year,
       MEDIAN(r.cycle_days) AS median_days_to_sign,
       COUNT(CASE WHEN r.closed <= r.needed_by THEN 1 END) / COUNT(r.needed_by) AS signed_by_needed_date,
       COUNT(*) - COUNT(r.needed_by) AS no_needed_by_date,
       SUM(r.contract_value) AS value_signed
FROM period p
JOIN pipeline r ON r.closed BETWEEN p.first_day AND p.last_day AND r.status = 'Completed'
GROUP BY p.year
ORDER BY p.year;
