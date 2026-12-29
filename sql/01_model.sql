-- One row per request, with its dates and what describes it.
CREATE OR REPLACE VIEW pipeline AS
SELECT r."RequestKey" AS request_key, r."ManagerKey" AS manager_key,
       r."Received date" AS received, r."Assigned date" AS assigned, r."Closed date" AS closed,
       r."Cycle days" AS cycle_days, r."Contract value" AS contract_value,
       d."Request type" AS request_type, d."Status" AS status, d."Needed by" AS needed_by
FROM request r
JOIN request_details d USING ("RequestKey");

-- The periods the report compares. 2026 stops on the last day in the data,
-- so 2025 stops on the same day. Otherwise a full year would be compared with a partial one.
CREATE OR REPLACE VIEW period AS
WITH d AS (SELECT MAX(received) AS last_day FROM pipeline)
SELECT 2025 AS year, DATE '2025-01-01' AS first_day, CAST(last_day - INTERVAL 1 YEAR AS DATE) AS last_day FROM d
UNION ALL
SELECT 2026, DATE '2026-01-01', last_day FROM d;
