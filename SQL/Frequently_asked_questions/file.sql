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