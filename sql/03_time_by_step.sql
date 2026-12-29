-- Where does the time go? Days in steps finished in the period, by who the step waits on.
SELECT p.year,
       l."Waiting on" AS waiting_on,
       SUM(s."Days") AS days,
       SUM(s."Days") / SUM(SUM(s."Days")) OVER (PARTITION BY p.year) AS share_of_time
FROM period p
JOIN step s ON s."Finished" BETWEEN p.first_day AND p.last_day
JOIN step_list l ON l."StepKey" = s."StepKey"
GROUP BY p.year, l."Waiting on"
ORDER BY p.year, days DESC;
