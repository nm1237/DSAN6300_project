/* Supplementary 1: Overall departure delay for flights that actually departed.
Gives the average delay (early = 0) and the share of flights that left on time or early. */
SELECT COUNT(*) AS departed_flights,
       ROUND(AVG(p.DepDelayMinutes), 2) AS avg_departure_delay_minutes,
       ROUND(100 * AVG(p.DepDelay <= 0), 1) AS pct_on_time_or_early
FROM FAA.al_perf p
WHERE p.Cancelled = 0
  AND p.Year = 2023;
-- Result: departed_flights 565043 | avg_departure_delay_minutes 21.37 | pct_on_time_or_early 54.5
-- Since more than 50% left on time or early (delay = 0), the median delay is 0 minutes.


/* Supplementary 2a: Airports with the highest average departure delay, with the number of
departures behind each average (supports the small-sample point in Problem 4). */
SELECT p.Origin AS airport_code,
       COUNT(*) AS n_departures,
       ROUND(AVG(p.DepDelayMinutes), 2) AS avg_departure_delay_minutes
FROM FAA.al_perf p
WHERE p.Cancelled = 0
GROUP BY p.Origin
ORDER BY avg_departure_delay_minutes DESC
LIMIT 5;
-- Result (top 5): SMX 9 departures 71.89 | HTS 69 58.38 | CLL 85 57.15 | DDC 47 56.83 | PRC 60 56.70


/* Supplementary 2b: Same, but only airports with at least 1,000 departures. */
SELECT p.Origin AS airport_code,
       COUNT(*) AS n_departures,
       ROUND(AVG(p.DepDelayMinutes), 2) AS avg_departure_delay_minutes
FROM FAA.al_perf p
WHERE p.Cancelled = 0
GROUP BY p.Origin
HAVING COUNT(*) >= 1000
ORDER BY avg_departure_delay_minutes DESC
LIMIT 5;
-- Result (top 5): FLL 6668 departures 40.19 | MIA 7936 36.27 | MCO 12860 35.85 | EWR 10378 34.96 | SJU 2928 34.93


/* Supplementary 3: Number of departures behind each airline's worst-airport average (Problem 5). */
WITH airline_airport AS (
    SELECT p.DOT_ID_Reporting_Airline AS airline_id,
           p.Origin AS airport_code,
           COUNT(*) AS n_departures,
           AVG(p.DepDelayMinutes) AS avg_delay,
           RANK() OVER (PARTITION BY p.DOT_ID_Reporting_Airline
                        ORDER BY AVG(p.DepDelayMinutes) DESC) AS delay_rank
    FROM FAA.al_perf p
    WHERE p.Cancelled = 0
    GROUP BY p.DOT_ID_Reporting_Airline, p.Origin
)
SELECT a.Name AS airline_name,
       aa.airport_code,
       aa.n_departures,
       ROUND(aa.avg_delay, 2) AS avg_departure_delay_minutes
FROM airline_airport aa
JOIN FAA.L_AIRLINE_ID a
  ON aa.airline_id = a.ID
WHERE aa.delay_rank = 1
ORDER BY avg_departure_delay_minutes DESC;
-- Result: 15 rows; averages identical to Problem 5. Departures behind each average:
-- SkyWest BWI 3 | American HSV 25 | PSA MSY 14 | Frontier ORD 58 | Alaska RSW 8 | Envoy GRB 1 |
-- JetBlue ONT 30 | United OKC 28 | Allegiant TRI 18 | Delta DAL 229 | Endeavor AVL 52 |
-- Spirit RIC 89 | Republic ROA 24 | Hawaiian PPG 13 | Southwest MTJ 30  (9 of 15 are under 30)


/* Supplementary 4: Total cancellations by reason (sums to the 12,219 in Problem 6a). */
SELECT c.Reason AS cancellation_reason,
       COUNT(*) AS n_cancellations
FROM FAA.al_perf p
JOIN FAA.L_CANCELATION c
  ON p.CancellationCode = c.Code
WHERE p.Cancelled = 1
GROUP BY c.Reason
ORDER BY n_cancellations DESC;
-- Result: Weather 5223 | Carrier 4669 | National Air System 2314 | Security 13  (total 12219 = Problem 6a)