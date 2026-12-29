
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

-- need to write 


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