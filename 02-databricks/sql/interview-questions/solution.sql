
--1 Remove duplicate values from the employee table.

with cte as (
select *, row_number() over(partition by employeeID order by updated_at desc ) as rnk from employees
)delete from cte where rnk > 1

--2 Find duplicate values in the employee table.

with cte as(
select *, row_number() over(partition by employeeID order by updated_at desc) as rnk from employees 
)select * from cte where rnk > 1

--3 Find the highest-earning employee based on each position.
with cte as(
select *, dense_rank() over (partition by position order by salary desc) as salaryRank from employees
)select * from cte where salaryRank = 1

--4 Get the top 3 highest-earning employees.
with cte as(
select *, dense_rank() over (order by salary desc) as salaryrank from employees
)select * from cte where salaryrank <= 3

--5 Get the top 3 lowest-earning employees.
with cte as(
select *, dense_rank() over (order by salary ) as salaryrank from employees
)select * from cte where salaryrank <=3

--6 Find the top 3 highest-paid employees in each department.
with cte as(
select *, dense_rank() over (partition by department order by salary desc) as rnk from employees
)select * from cte where rnk <=3

--7 Find employees who joined in the last 6 months from today.
select * from employees where joining_date >= dateadd(month, -6, getdate())
and joining_date <= getdate();

--8 Calculate the running total of salaries ordered by employee ID.
with cte as(
select *, sum(salary) over (order by employeeID) as rnk from employees 
)select * from cte 

--9 Find departments with more than 5 employees.

select count(distinct employeeID), department from employees group by department having count(distinct employeeID)>5

--10 Remove duplicate records from a table without using `DISTINCT`.
with cte as(
select *, row_number() over (partition by employeeID order by updated_at desc) as rnk from employees
)delete from cte where rnk > 1

--11 Find employees whose salary is higher than the average salary of their department.

with cte as(
select *, avg(salary) as avg_sal over (partition by department) as rnk from employees
)select *  from cte where salary>avg_sal;

--12 Find the numbers that are not present in a column (missing sequence).
input: 
num
1
3
4
7
10

output: 
2
5
6
8
9

-- 
with cte as (
select num, lead(num) over (order by num) as next_num from employees 
)
select num + 1  as missing_num from cte where next_num > num+1


--13 Create pairs of `A - B` with talking time, without any duplicates.
person1   person2 talk_time
A         B       5
B         C       3
B         A       8
C         D       2
C         B       6


select * from calls;

select 
case when person1 <= person2 then person1 else person2 end as p1,
case when person1 <= person2 then person2 else person1 end as p2,
sum(talk_time) as callTime from calls 
group by case when person1 <= person2 then person1 else person2 end,
case when person1 <= person2 then person2 else person1 end


--14 Split a single record containing 3 comma-separated values into 3 separate rows (`CROSS APPLY STRING_SPLIT`).

id		names_csv
1	kartik, kartikey, shrish	

select * from people_raw

select p.id, s.value as name_value from people_raw as p 
cross apply string_split(p.names_csv, ',') as s;

--15 [NTT-1] TableA and TableB each have 7 rows. Build data so that INNER=7, LEFT=9, RIGHT=10, FULL=12, and CROSS=49. Explain why.

-- 16 [PWC-4] List every join type and when to use it. Add semi join and anti join.
Left, right, Inner, Full outer 

Left - when 
-- 17 [NTT-2] Get the first 3 characters of a string (LEFT or SUBSTRING). Also get the last 3.
select left(name, 3) as firstThree, right(name, 3) as Lastthree from employees 

-- 18 [NTT-3] ★ Validate a PAN number: 5 uppercase letters, 4 digits, 1 uppercase letter, length 10.

select * from employees where PAN like '[A-Z][A-Z][A-Z][A-Z][A-Z][0-9][0-9][0-9][0-9][A-Z]' and len(PAN) = 10

-- 19 [SQL-1] Remove duplicate values from the employee table.
with cte as (
select *, row_number() over (partition by employeeID order by updated_at desc) as rnk from employees
)
select * from cte where rnk = 1

-- 20 [SQL-2] Find duplicate values in the employee table.
with cte as (
select *, row_number() over (partition by employeeID order by updated_at desc) as rnk from employees
)
select * from cte where rnk >1

-- 21 [ACC-1] Detect duplicate records based on multiple columns.
with cte as (
select *, row_number() over (partition by employeeID, order_ID order by updated_at desc) as rnk from employees
) select * from cte where rnk>1

-- 22 [AS-1] ★ Remove duplicates while retaining one row per employee.
with cte as (
select *, row_number() over (partition by employeeID order by updated_at desc) as rnk from employees
) delete from cte where rnk>1

-- 23 [SQL-10] Remove duplicate records without using DISTINCT.
with cte as(
select *, row_number() over (partition by employeeID order by updated_at desc) as rnk from employees
)Delete from cte where rnk>1

-- 24 [PWC-1] Find and remove duplicates efficiently on a very large table. Compare the ROW_NUMBER CTE delete with a self-join delete.

row_number -> with cte as(
select *, row_number() over (partition by employeeID order by updated_at desc) as rnk from employees
)Delete from cte where rnk>1


join -> Delete e1 from employees e1 join employee e2 on e1.employeeID = e2.employeeID where e1.Id<e2.ID

-- 25 [ARP-C Align/Mastercard] Remove duplicate records from a dataset.
select distinct * from employees

-- 26 [SQL-3] Highest earning employee for each position.
with cte as (
select *, dense_rank() over (partition by designation order by salary desc) as rnk from employees 
) select * from cte where rnk = 1

-- 27 [ARP-C HTC] Highest salary in each department.
with cte as(
select *, dense_rank() over  (partition by department order by salary desc) as rnk from employees 
)select * from cte where rnk = 1

-- 28 [SQL-4] Top 3 highest earning employees.
with cte as (
select *, row_number() over (order by salary desc) as salaryrnk from employees
)select * from cte where salaryrnk <= 3

-- 29 [SQL-5] Top 3 lowest earning employees.
with cte as (
select *, row_number() over (order by salary) as salaryrnk from employees
)select * from cte where salaryrnk <=3

-- 30 [NTT-4] Top 3 employees by salary with no duplicate ranking positions (ROW_NUMBER).
with cte as (
select *, row_number() over (order by salary desc) as rnk from employees
)select * from cte where rnk <=3

--31 [SQL-6] Top 3 highest-paid employees in each department.
with cte as(
select *, DENSE_RANK() over (partition by department order by salary desc) as rnk from employees 
)select * from cte where rnk <= 3

-- 32 [AS-3] ★ Top 2 or top 3 salaries department-wise, with ties handled (DENSE_RANK).
with cte as(
select *, DENSE_RANK() over (partition by department order by salary desc) as rnk from employees
) select * from cte where rnk<= 3

-- 33 [AS-9] Second-highest distinct salary. Return NULL if it does not exist.

SELECT (
    SELECT DISTINCT salary
    FROM employees
    ORDER BY salary DESC
    OFFSET 1 ROW
    FETCH NEXT 1 ROW ONLY
) AS second_highest_salary;

-- 34 [LTM-6] 2nd highest salary in every department.
with cte as(
select *, DENSE_RANK() over (partition by department order by salary desc) as rnk from employees 
)select * from cte where rnk = 2


-- 35 [LTM-5] 3rd highest-paid employee per department.
WITH cte AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY department
               ORDER BY salary DESC, employeeID
           ) AS rnk
    FROM employees
)
SELECT *
FROM cte
WHERE rnk = 3;

-- 36 [PWC-2] ROW_NUMBER vs RANK vs DENSE_RANK with a worked example.
Row_number -> without skip, no duplicate Eg. top3 highest paid employee
rank -> skip, no duplicate Eg. 
dense_rank -> without skip, duplicate  Eg. 2nd highest salary

-- 37 [SQL-11] Employees whose salary is above their department average.

with cte as (
select *, avg(salary) as avg_salary over (partition by department ) as rnk from employees 
) select * from cte where salary> avg_salary



-- 38 [LTM-7] R: Same question, solved with a window AVG instead of a join or subquery.

WITH cte AS (
    SELECT AVG(salary) AS avg_salary,
           department
    FROM employees
    GROUP BY department
)
SELECT *
FROM cte
WHERE salary > avg_salary;

-- 39 [LTM-8] Employees earning more than the average salary of the IT department.
SELECT *
FROM employees
WHERE department = 'IT'
  AND salary > (
      SELECT AVG(salary)
      FROM employees
      WHERE department = 'IT'
  );

-- 40 [AS-10] Department with the maximum average salary. Return all departments if there is a tie.
WITH cte AS (
    SELECT department,
           AVG(salary) AS avg_salary
    FROM employees
    GROUP BY department
),
ranked AS (
    SELECT *,
           DENSE_RANK() OVER (
               ORDER BY avg_salary DESC
           ) AS rnk
    FROM cte
)
SELECT department, avg_salary
FROM ranked
WHERE rnk = 1;

-- 41 [LTM-3 + NAG-8] Location-wise average salary, and the location with the maximum average.
WITH cte AS (
    SELECT location,
           AVG(salary) AS avg_salary
    FROM employees
    GROUP BY location
),
ranked AS (
    SELECT *,
           DENSE_RANK() OVER (
               ORDER BY avg_salary DESC
           ) AS rnk
    FROM cte
)
SELECT *
FROM ranked
WHERE rnk = 1;

-- 42 [SQL-9] Departments with more than 5 employees (HAVING).
select count(employeeID) as employeecount, department from employees group by department having count(employeeID)>5

-- 43 [LTM-2] Department-wise employee count, including departments with 0 employees.
SELECT
    d.department,
    COUNT(e.employeeID) AS employeecount
FROM departments d
LEFT JOIN employees e
    ON d.department = e.department
GROUP BY d.department;