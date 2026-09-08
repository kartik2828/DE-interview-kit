-- 1. Write a SQL query to find the best 3 marks for each student based on Student_ID and calculate the average of those best 3 marks.

with cte as(
select *, row_number() over (partition by student_ID order by marks desc) as rnk from students
)
select avg(marks) as avgMarks, student_ID from cte where rnk <= 3 group by student_ID 

-- 2. Write a SQL query to find the top 3 customers based on their total purchase amount.


SELECT TOP 3 
    customer_id,
    customer_name,
    SUM(amount) AS total_purchase
FROM Purchases
GROUP BY customer_id, customer_name
ORDER BY SUM(amount) DESC;


-- 3. Find departments where the average employee salary is greater than the company's overall average salary.
select department , avg(salary) as avgSalary from employee group by department having avg(salary)>(select avg(salary) from employee) 

-- 4. Find employees whose salary is greater than the average salary of their department.
select e1.employee_name, e1.department, e1.salary from employee e1 where e1.salary>(
    select avg(e2.salary) from employee e2 where e2.department = e1.department
)

--5. Find the second-highest salary without using LIMIT or TOP.
select max(salary) as 2ndMax_Salary from employee where salary<(select max(salary) from employee)

--or 
select salary from employee order by salary desc offset 1 row fetch next 1 row only;

-- or 
with cte as(
select *, dense_rank() over (order by salary desc) as rnk from employee 
)
select * from cte where rnk = 2


--6. Find the top 3 salaries in each department using ROW_NUMBER(), RANK(), or DENSE_RANK().
with cte as (
select *, dense_rank() over (partition by department order by salary desc) as rnk from employee
)
select * from cte where rnk <=3

-- or 
with cte as (
select *, rank() over (partition by department order by salary desc) as rnk from employee
)
select * from cte where rnk <=3

--7. Find customers who made repeat purchases within 7 days of their previous purchase.
with cte as(
select customerID, purchase_Date, lag(purchase_date) over (partition by customer_ID order by purchase_date) as prev_purchase from customerd )
select * from cte where datediff(day, purchase_date, prev_purchase)<= 7

--8. Calculate daily, weekly, and monthly flight revenue from a bookings/revenue table.

select cast(booking_date as Date) as DayDate,
datepart(week, booking_date) as weekly_date,
datepart(month, booking_date) as monthly_date,
sum(sales) as Revenue
from Bookings group by 
cast(booking_date as Date) ,
datepart(week, booking_date) ,
datepart(month, booking_date) 
order by dayDate, Weekly_date, monthly_date

--9. Find flights that have no bookings using a LEFT JOIN.
select flight_id, flight_Name from flights f left join bookings b on f.flight_ID = b.flight_ID where b.flight_ID is null

--10. How would you find duplicate records in a table using SQL?
select ID, count(*) as Num_count from employees group by ID having count(*)>1

--11. Write a SQL query to remove duplicate records while retaining only one record.
with cte as (
select *, row_number() over (partition by ID order by ID) as rnk from employees
)
delete from cte where rnk >1

--12. How would you remove duplicate records while retaining the latest record based on a timestamp or date column?
with cte as (
select *, row_number() over (partition by ID order by order_date desc) as rnk from employees
)
delete from cte where rnk >1

--13. What is the difference between ROW_NUMBER(), RANK(), and DENSE_RANK()? Explain with a real-world example.
row_number =  simple gives rank in order without skipping anything.
Eg. find the best of 3 marks of the student, top 3 records only
rank = It skipps the number which have same values 
eg. top 3 employees having highest salary incuding ties, Ranking with gaps specifically required
dense_rank = It does not skip the rank however it gives the same rank to the ID which have same value
eg. 2nd highest salary, top 3 distinct employees having highest salary

--14. How would you use window functions to find the top 3 employees by salary in each department?
with cte as(
select *, row_number() over (partition by department order by salary desc) as rnk from employees
)
select * from cte where rnk <=3

--15. What are the different types of joins in SQL, and when would you use each one?
There are mainly 4 types of joins:-
Inner 
left 
right
full join 

there are two more joins which we sometimes use:- 
self
cross

16. Explain the difference between INNER JOIN, LEFT JOIN, RIGHT JOIN, FULL OUTER JOIN, and CROSS JOIN with examples.
-- theory
17. What is the difference between WHERE and HAVING? When would you use each?
-- where is use to filter the records with out agg. function, it can be use before group by
-- Having is to filter the records with agg. function. it is use after the group by 

18. What is a CTE, and how is it different from a subquery?
-- CTE stands for common table expression, it used with the "with" key word 
-- when a query is present inside another query that is called subquery

19. What are temporary tables and views, and when would you use them?
-- Temp. tables are the tables which store in temp db database. It is classified into two type, local and global. 
-- local we can create with # and global we can create with ##.
-- Temporary tables are automatically dropped when their applicable session/scope ends
-- views are the block of code which is created once and can be accessible from any session. If we want to show only perticular 
--portion of data that time we can use view.

20. Compare CTEs, subqueries, temporary tables, and views. What are the advantages and use cases of each?
-- Answered

21. What is the difference between clustered and nonclustered indexes?
{# A clustered index determines the physical order of data rows in a table, so a table can have only one clustered index. A nonclustered index is a separate data structure that stores the indexed columns along with a row locator to find the actual data, so a table can have multiple nonclustered indexes. #}

{# In SQL Server, a primary key creates a unique index, which is clustered by default if no clustered index already exists. Indexes are mainly used to improve query performance, especially for filtering, joining, sorting, and searching data. #}

22. Given a large dataset and a slow-running SQL query, how would you identify the bottleneck and optimize the query?
-- First, I would analyze the actual execution plan to identify the bottleneck, such as table scans, expensive joins, missing indexes, or incorrect row estimates. Then I would check the query's CPU time, logical reads, and execution time using tools such as STATISTICS IO and STATISTICS TIME. Next, I would review the indexes used by the query and optimize the query itself by removing unnecessary joins, avoiding SELECT *, and making sure predicates are SARGable. I would also check whether statistics are up to date and investigate blocking, CPU, memory, or I/O issues if necessary. After making changes, I would compare the new execution plan and performance metrics with the original query to confirm that the optimization actually improved performance.

23. What factors should you consider when deciding which columns to index?
-- First, I would understand the workload and identify the columns frequently used in WHERE, JOIN, ORDER BY, and GROUP BY conditions. Then I would consider the selectivity of those columns, query frequency, table size, and the existing indexes. I would also consider the impact on INSERT, UPDATE, and DELETE operations because indexes have a maintenance cost. Finally, I would validate the decision using the execution plan and query performance rather than creating indexes blindly.

24. What is normalization and denormalization? What are the advantages and disadvantages of each?
-- Normalization is the process of organizing data into multiple related tables to reduce data redundancy and improve data consistency. It helps prevent insert, update, and delete anomalies. However, normalization can result in more tables and joins, which can make queries more complex. Denormalization is the intentional introduction of redundancy, such as combining tables or duplicating frequently accessed data, mainly to improve read performance and reduce joins. The disadvantage is increased storage, redundancy, and the risk of data inconsistency. OLTP systems generally favor normalization, while reporting and analytical workloads may use denormalization when performance justifies it.

25. What is a fact table and what is a dimension table? Explain with an example.
-- A fact table stores measurable business events, such as sales amount, quantity, profit, or revenue. It usually contains foreign keys that connect to dimension tables. A dimension table contains descriptive attributes that provide context to the facts, such as customer name, product category, location, or date information. For example, in a sales data warehouse, the Sales table would be the fact table containing Quantity and SalesAmount, while Customer, Product, and Date would be dimension tables.

26. What are Slowly Changing Dimensions (SCD)? Explain SCD Type 1 and Type 2 with examples.
-- SCD 1
merge into employee_new as t 
using  employees as s 
on t.iD = s.ID

when matched then 
update set t.employeeName = s.employeeName, t.empID = s.empID

when not matched by target then 
insert(emmployeeName, ID, empID)
values(s.employeeName, s.ID, s.empID)

-- SCD2
MERGE INTO employee_new AS t
USING employees AS s
ON t.ID = s.ID

WHEN MATCHED AND
(
    t.employeeName <> s.employeeName
    OR t.deptID <> s.deptID
)
THEN
    UPDATE SET
        t.end_date = CAST(GETDATE() AS DATE),
        t.isActive = 0;

INSERT INTO employee_new
(
    ID,
    employeeName,
    deptID,
    start_date,
    end_date,
    isActive
)
SELECT
    s.ID,
    s.employeeName,
    s.deptID,
    CAST(GETDATE() AS DATE),
    NULL,
    1
FROM employees AS s
LEFT JOIN employee_new AS t
    ON s.ID = t.ID
    AND t.isActive = 1
WHERE t.ID IS NULL;


27. How would you design a data model for flights, airports, passengers, bookings, cancellations, and revenue?
                         ┌──────────────────┐
                         │   DimPassenger   │
                         │------------------│
                         │ PassengerKey PK  │
                         │ PassengerID      │
                         │ Name             │
                         │ Gender           │
                         │ Country          │
                         └────────┬─────────┘
                                  │
                                  │
┌──────────────────┐              │              ┌──────────────────┐
│    DimDate       │              │              │    DimFlight     │
│------------------│              │              │------------------│
│ DateKey PK       │              │              │ FlightKey PK     │
│ Date             │              │              │ FlightID         │
│ Month            │              │              │ FlightNumber     │
│ Quarter          │              │              │ Airline          │
│ Year             │              │              │ Aircraft         │
└────────┬─────────┘              │              └────────┬─────────┘
         │                        │                       │
         │                        │                       │
         └──────────────┐    ┌────┴────┐    ┌────────────┘
                        │    │         │    │
                        ▼    ▼         ▼    ▼
                   ┌──────────────────────────┐
                   │       FactBooking        │
                   │--------------------------│
                   │ BookingKey PK            │
                   │ DateKey FK               │
                   │ PassengerKey FK          │
                   │ FlightKey FK             │
                   │ DepartureAirportKey FK   │
                   │ ArrivalAirportKey FK     │
                   │ BookingStatusKey FK      │
                   │ TicketPrice              │
                   │ RefundAmount             │
                   │ NetRevenue               │
                   │ IsCancelled              │
                   └────────────┬─────────────┘
                                │
                    ┌───────────┴───────────┐
                    ▼                       ▼
          ┌──────────────────┐    ┌──────────────────┐
          │   DimAirport     │    │ DimBookingStatus │
          │------------------│    │------------------│
          │ AirportKey PK    │    │ StatusKey PK     │
          │ AirportID        │    │ Status           │
          │ AirportCode      │    │                  │
          │ AirportName      │    │                  │
          │ City             │    │                  │
          │ Country          │    │                  │
          └──────────────────┘    └──────────────────┘