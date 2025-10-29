#1
SELECT id_client
FROM Transactions
GROUP BY id_client
HAVING COUNT(DISTINCT MONTH(date_new))=12;


SELECT SUM(sum_payment)/COUNT(Id_check) as 'средний чек'
FROM Transactions;

SELECT SUM(sum_payment)/12 as 'средняя сумма покупок за месяц'
FROM Transactions;

SELECT count(*) as 'количество всех операций по клиенту'
FROM Transactions;

#2
SELECT MONTH(date_new) as month, SUM(sum_payment)/12 as 'средняя сумма чека в месяц'
FROM Transactions
GROUP BY month
ORDER BY month;

SELECT MONTH(date_new) as month, count(*)/12 as 'среднее количество операций в месяц'
FROM Transactions
GROUP BY month
ORDER BY month;

SELECT MONTH(date_new) as month, count(DISTINCT ID_client)/12 as 'среднее количество клиентов, которые совершали операции'
FROM Transactions
GROUP BY month
ORDER BY month;

SELECT MONTH(date_new) as month, count(*) as 'количества операций', round(count(*)/sum(count(*)) over () *100,2) as 'долю от общего количества операций за год'
FROM Transactions
GROUP BY MONTH(date_new)
ORDER BY MONTH(date_new);

SELECT MONTH(date_new) as month, sum(sum_payment) as 'сумма операций', round(sum(sum_payment)/sum(sum(sum_payment)) over () *100,2) as 'долю в месяц от общей суммы операций'
FROM Transactions
GROUP BY month
ORDER BY month;

SELECT c.GENDER, sum(t.sum_payment) AS 'сумма операций', round(sum(t.sum_payment)/sum(sum(t.sum_payment)) OVER () *100,2)
FROM Customers c
JOIN Transactions t ON c.id_client = t.id_client
GROUP BY GENDER;

#3
WITH base AS (
    SELECT 
		CASE
            WHEN c.age IS NULL THEN 'Не указано'
            WHEN c.age BETWEEN 0 AND 9 THEN '0–9'
            WHEN c.age BETWEEN 10 AND 19 THEN '10–19'
            WHEN c.age BETWEEN 20 AND 29 THEN '20–29'
            WHEN c.age BETWEEN 30 AND 39 THEN '30–39'
            WHEN c.age BETWEEN 40 AND 49 THEN '40–49'
            WHEN c.age BETWEEN 50 AND 59 THEN '50–59'
            WHEN c.age BETWEEN 60 AND 69 THEN '60–69'
            WHEN c.age BETWEEN 70 AND 79 THEN '70–79'
            WHEN c.age BETWEEN 80 AND 89 THEN '80–89'
            ELSE '90+'
        END AS age_group, YEAR(t.date_new) AS year, QUARTER(t.date_new) AS quarter, t.sum_payment
    FROM Customers c
    JOIN Transactions t ON c.id_client = t.id_client
)
, quarterly AS (
    SELECT age_group, year, quarter, COUNT(*) AS operations_count, SUM(sum_payment) AS total_sum
    FROM base
    GROUP BY age_group, year, quarter
)
, totals AS (
    SELECT
        age_group,
        SUM(total_sum) AS total_sum_all,
        SUM(operations_count) AS total_ops_all
    FROM quarterly
    GROUP BY age_group
)
SELECT q.age_group, q.year, q.quarter, q.total_sum, q.operations_count, 
ROUND(AVG(q.total_sum) OVER (PARTITION BY q.age_group), 2) AS avg_quarter_sum_by_group,
ROUND(AVG(q.operations_count) OVER (PARTITION BY q.age_group), 2) AS avg_quarter_ops_by_group,
ROUND(q.total_sum / SUM(q.total_sum) OVER (PARTITION BY q.year, q.quarter) * 100, 2) AS percent_of_sum,
ROUND(q.operations_count / SUM(q.operations_count) OVER (PARTITION BY q.year, q.quarter) * 100, 2) AS percent_of_count,
t.total_sum_all, t.total_ops_all
FROM quarterly q
JOIN totals t USING (age_group)
ORDER BY q.age_group, q.year, q.quarter;



