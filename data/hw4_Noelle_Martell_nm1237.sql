/* Problem 1: Find maximal departure delay in minutes for each airline. Sort results from
smallest to largest maximum delay. Output airline names and values of the delay. */
SELECT a.Name AS airline_name,
       MAX(p.DepDelay) AS max_departure_delay_minutes
FROM FAA.al_perf p
JOIN FAA.L_AIRLINE_ID a
  ON p.DOT_ID_Reporting_Airline = a.ID
GROUP BY a.Name
ORDER BY max_departure_delay_minutes ASC;
-- Rows returned: 15


/* Problem 2: Find maximal early departures in minutes for each airline. Sort results from
largest to smallest. Output airline names. */
SELECT a.Name AS airline_name,
       -MIN(p.DepDelay) AS max_early_departure_minutes
FROM FAA.al_perf p
JOIN FAA.L_AIRLINE_ID a
  ON p.DOT_ID_Reporting_Airline = a.ID
WHERE p.DepDelay < 0
GROUP BY a.Name
ORDER BY max_early_departure_minutes DESC;
-- Rows returned: 15


/* Problem 3: Rank days of the week by the number of flights performed by all airlines on that day
(1 is the busiest). Output the day of the week names, number of flights and ranks in the rank increasing order. */
SELECT w.Day AS day_of_week,
       COUNT(*) AS number_of_flights,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS day_rank
FROM FAA.al_perf p
JOIN FAA.L_WEEKDAYS w
  ON p.DayOfWeek = w.Code
GROUP BY w.Day
ORDER BY day_rank;
-- Rows returned: 7


/* Problem 4: Find the airport that has the highest average departure delay among all airports.
Consider 0 minutes delay for flights that departed early. Output one line of results:
the airport name, code, and average delay. */
SELECT ap.Name AS airport_name,
       p.Origin AS airport_code,
       ROUND(AVG(p.DepDelayMinutes), 2) AS avg_departure_delay_minutes
FROM FAA.al_perf p
JOIN FAA.L_AIRPORT ap
  ON p.Origin = ap.Code
WHERE p.Cancelled = 0
GROUP BY ap.Name, p.Origin
ORDER BY avg_departure_delay_minutes DESC
LIMIT 1;
-- Rows returned: 1


/* Problem 5: For each airline find an airport where it has the highest average departure delay.
Output an airline name, a name of the airport that has the highest average delay,
and the value of that average delay. */
WITH airline_airport AS (
    SELECT p.DOT_ID_Reporting_Airline AS airline_id,
           p.Origin AS airport_code,
           AVG(p.DepDelayMinutes) AS avg_delay,
           RANK() OVER (PARTITION BY p.DOT_ID_Reporting_Airline
                        ORDER BY AVG(p.DepDelayMinutes) DESC) AS delay_rank
    FROM FAA.al_perf p
    WHERE p.Cancelled = 0
    GROUP BY p.DOT_ID_Reporting_Airline, p.Origin
)
SELECT a.Name AS airline_name,
       ap.Name AS airport_name,
       ROUND(aa.avg_delay, 2) AS avg_departure_delay_minutes
FROM airline_airport aa
JOIN FAA.L_AIRLINE_ID a
  ON aa.airline_id = a.ID
JOIN FAA.L_AIRPORT ap
  ON aa.airport_code = ap.Code
WHERE aa.delay_rank = 1
ORDER BY avg_departure_delay_minutes DESC;
-- Rows returned: 15


-- Problem 6a: Check if your dataset has any canceled flights.
SELECT COUNT(*) AS number_of_cancelled_flights
FROM FAA.al_perf
WHERE Cancelled = 1;
-- Rows returned: 1
-- Answer: Yes, there are 12219 canceled flights in June 2023.


/* Problem 6b: If it does, what was the most frequent reason for each departure airport?
Output airport name, the most frequent reason, and the number of cancelations for that reason. */
WITH airport_reasons AS (
    SELECT p.Origin AS airport_code,
           p.CancellationCode AS reason_code,
           COUNT(*) AS n_cancellations,
           RANK() OVER (PARTITION BY p.Origin
                        ORDER BY COUNT(*) DESC) AS reason_rank
    FROM FAA.al_perf p
    WHERE p.Cancelled = 1
    GROUP BY p.Origin, p.CancellationCode
)
SELECT ap.Name AS airport_name,
       c.Reason AS most_frequent_reason,
       ar.n_cancellations AS number_of_cancellations
FROM airport_reasons ar
JOIN FAA.L_AIRPORT ap
  ON ar.airport_code = ap.Code
JOIN FAA.L_CANCELATION c
  ON ar.reason_code = c.Code
WHERE ar.reason_rank = 1
ORDER BY number_of_cancellations DESC, airport_name;
-- Rows returned: 287


/* Problem 7: Build a report that for each day output average number of flights considering
the current and the previous two days. */
WITH daily_flights AS (
    SELECT p.FlightDate,
           COUNT(*) AS number_of_flights
    FROM FAA.al_perf p
    WHERE p.Year = 2023
    GROUP BY p.FlightDate
)
SELECT FlightDate,
       number_of_flights,
       ROUND(AVG(number_of_flights) OVER (
           ORDER BY FlightDate
           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 2) AS avg_flights_3_days
FROM daily_flights
ORDER BY FlightDate;
-- Rows returned: 30