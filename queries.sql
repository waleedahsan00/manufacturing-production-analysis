use metallizer_db;

-- Task 1: Total actual production (actual_kg) per machine. Show machine_name.
SELECT 
m.machine_name,
sum(actual_kg) as total_kg
FROM machines m
join production p on
p.machine_id=m.machine_id
GROUP BY m.machine_name
order by sum(actual_kg) desc;

-- Task 2: Achievement % (actual ÷ target × 100) per shift.
SELECT
shift_id,
sum(actual_kg) as totalac_kg, 
sum(target_kg) as totaltr_kg,
round((sum(actual_kg)/sum(target_kg)*100),2) as Achievement
FROM production 
group by shift_id
order by Achievement desc;


-- Task 3: Total downtime minutes per machine
SELECT 
m.machine_name,
sum(d.minutes) as downtime_min
FROM production p
join downtime d on
p.prod_id=d.prod_id
join machines m on
p.machine_id=m.machine_id
GROUP BY m.machine_name
order by sum(d.minutes) desc;

-- Task 4: Top 3 downtime reasons
SELECT 
reason,
sum(minutes) as downtime_min,
round(sum(minutes)/60,1) as downtime_hour
FROM downtime
group by reason
order by sum(minutes) desc
limit 3;

-- Task 5: Monthly wastage %
select
month(prod_date) as month_no,
sum(material_used_kg) as total_material,
sum(wastage_kg) as total_waste,
round(sum(wastage_kg)/sum(material_used_kg)*100,2) as wastageper
from production
group by month(prod_date)
order by month(prod_date);


-- task 6: Machine with the highest wastage
select
m.machine_name,
sum(p.wastage_kg) as total_waste
from production p
join machines m on
p.machine_id=m.machine_id
group by m.machine_name
order by sum(p.wastage_kg) desc;

-- task 7: Rank machines by total downtime within each shift. 

WITH cte_total AS (
  SELECT p.shift_id, m.machine_name, SUM(d.minutes) AS total_min
  FROM downtime d
  JOIN production p ON d.prod_id = p.prod_id
  JOIN machines m ON p.machine_id = m.machine_id
  GROUP BY p.shift_id, m.machine_name
)
SELECT shift_id, machine_name, total_min,
       RANK() OVER (PARTITION BY shift_id ORDER BY total_min DESC) AS rnk
FROM cte_total
ORDER BY shift_id, rnk;

-- task 8: Month-over-month production: show each month's total actual_kg, the previous month's total (LAG), the change, and the % change.
select
date_month,
current_kg,
lag(current_kg) over(order by date_month) previous,
current_kg-lag(current_kg) over(order by date_month) as diff,
round(
(current_kg-lag(current_kg) over(order by date_month))/
nullif(lag(current_kg) over(order by date_month),0)*100,2) as per
from
(select
DATE_FORMAT(prod_date, '%Y-%m') date_month,
sum(actual_kg) as current_kg
from production
group by DATE_FORMAT(prod_date, '%Y-%m'))t;

-- task 9: List the days where the total actual production was below 80% of the total target. 

WITH cte_total AS (
  SELECT 
  prod_date,
  sum(actual_kg) as actual,
  sum(target_kg) as target 
  from production
  GROUP BY prod_date
)
SELECT
prod_date, 
actual,
target,
ROUND((actual / NULLIF(target, 0)) * 100, 2) as per
FROM cte_total
where ROUND((actual / target) * 100, 2)<80;

-- task 10: Find the defect type that caused the most rejected kg 

select
defect_type,
sum(rejected_kg) as total_rej
from quality
group by defect_type
order by total_rej desc;



-- task 11: Classify each production row as Met (actual ≥ target), Near (actual ≥ 90% of target) or Missed (CASE). Then count each class per machine.

with cte_class as
(select
machine_id,
actual_kg,
target_kg,
case
when actual_kg >= target_kg then 'Met'
when actual_kg >= 0.90*target_kg then 'Near'
else 'missed' end as class
from production)

select
machine_id,
count(*),
class
from cte_class
group by machine_id,class
order by machine_id,class;

-- Task 12: Monthly availability % per machine
WITH cte_plan AS (
  SELECT machine_id,
         YEAR(prod_date) AS yr,
         MONTH(prod_date) AS mon,
         SUM(planned_minutes) AS plan_min
  FROM production
  GROUP BY machine_id, YEAR(prod_date), MONTH(prod_date)
),
cte_dt AS (
  SELECT p.machine_id,
         YEAR(p.prod_date) AS yr,
         MONTH(p.prod_date) AS mon,
         SUM(d.minutes) AS dt_min
  FROM downtime d
  JOIN production p ON d.prod_id = p.prod_id
  GROUP BY p.machine_id, YEAR(p.prod_date), MONTH(p.prod_date)
)
SELECT m.machine_name, cp.yr, cp.mon, cp.plan_min,
       COALESCE(cd.dt_min, 0) AS dt_min,
       ROUND((cp.plan_min - COALESCE(cd.dt_min, 0))
             / NULLIF(cp.plan_min, 0) * 100, 2) AS availability_pct
FROM cte_plan cp
JOIN machines m ON cp.machine_id = m.machine_id
LEFT JOIN cte_dt cd ON cp.machine_id = cd.machine_id
                   AND cp.yr = cd.yr
                   AND cp.mon = cd.mon
ORDER BY m.machine_name, cp.yr, cp.mon;