# SQL Interview Prep & Data Engineering Practice Tracker

A structured, 4-day SQL practice checklist covering core querying, window functions, data engineering patterns, and performance optimization.

---

## Core Warm-up Queries

* \[x\] **1** Remove duplicate values from the employee table.
* \[x\] **2** Find duplicate values in the employee table.
* \[x\] **3** Find the highest-earning employee based on each position.
* \[x\] **4** Get the top 3 highest-earning employees.
* \[x\] **5** Get the top 3 lowest-earning employees.
* \[x\] **6** Find the top 3 highest-paid employees in each department.
* \[x\] **7** Find employees who joined in the last 6 months from today.
* \[x\] **8** Calculate the running total of salaries ordered by employee ID.
* \[x\] **9** Find departments with more than 5 employees.
* \[x\] **10** Remove duplicate records from a table without using `DISTINCT`.
* \[x\] **11** Find employees whose salary is higher than the average salary of their department.
* \[x\] **12** Find the numbers that are not present in a column (missing sequence).
* \[x\] **13** Create pairs of `A - B` with talking time, without any duplicates.
* \[x\] **14** Split a single record containing 3 comma-separated values into 3 separate rows (`CROSS APPLY STRING_SPLIT`).

---

## Day 1: Joins, Duplicates, Top-N & Ranking

* \[x\] **15** **\[NTT-1\]** TableA and TableB each have 7 rows. Build data so that `INNER=7`, `LEFT=9`, `RIGHT=10`, `FULL=12`, and `CROSS=49`. Explain why.
* \[x\] **16** **\[PWC-4\]** List every join type and when to use it. Add semi join and anti join.
* \[x\] **17** **\[NTT-2\]** Get the first 3 characters of a string (`LEFT` or `SUBSTRING`). Also get the last 3.
* \[x\] **18** **\[NTT-3\] ★** Validate a PAN number: 5 uppercase letters, 4 digits, 1 uppercase letter, length 10.
* \[x\] **19** **\[SQL-1\]** Remove duplicate values from the employee table.
* \[x\] **20** **\[SQL-2\]** Find duplicate values in the employee table.
* \[x\] **21** **\[ACC-1\]** Detect duplicate records based on multiple columns.
* \[x\] **22** **\[AS-1\] ★** Remove duplicates while retaining one row per employee.
* \[x\] **23** **\[SQL-10\]** Remove duplicate records without using `DISTINCT`.
* \[x\] **24** **\[PWC-1\]** Find and remove duplicates efficiently on a very large table. Compare the `ROW_NUMBER` CTE delete with a self-join delete.
* \[x\] **25** **\[ARP-C Align/Mastercard\]** Remove duplicate records from a dataset.
* \[x\] **26** **\[SQL-3\]** Highest earning employee for each position.
* \[x\] **27** **\[ARP-C HTC\]** Highest salary in each department.
* \[x\] **28** **\[SQL-4\]** Top 3 highest earning employees.
* \[x\] **29** **\[SQL-5\]** Top 3 lowest earning employees.
* \[x\] **30** **\[NTT-4\]** Top 3 employees by salary with no duplicate ranking positions (`ROW_NUMBER`).
* \[x\] **\[SQL-6\]** Top 3 highest-paid employees in each department.
* \[x\] **\[AS-3\] ★** Top 2 or top 3 salaries department-wise, with ties handled (`DENSE_RANK`).
* \[x\] **\[AS-9\]** Second-highest distinct salary. Return `NULL` if it does not exist.
* \[x\] **\[LTM-6\]** 2nd highest salary in every department.
* \[x\] **\[LTM-5\]** 3rd highest-paid employee per department.
* \[x\] **\[PWC-2\]** `ROW_NUMBER` vs `RANK` vs `DENSE_RANK` with a worked example.
* \[x\] **\[SQL-11\]** Employees whose salary is above their department average.
* \[x\] **\[LTM-7\]** *R:* Same question, solved with a window `AVG` instead of a join or subquery.
* \[x\] **\[LTM-8\]** Employees earning more than the average salary of the IT department.
* \[x\] **\[AS-10\]** Department with the maximum average salary. Return all departments if there is a tie.
* \[x\] **\[LTM-3 + NAG-8\]** Location-wise average salary, and the location with the maximum average.
* \[x\] **\[SQL-9\]** Departments with more than 5 employees (`HAVING`).
* \[x\] **\[LTM-2\]** Department-wise employee count, including departments with 0 employees.

---

## Day 2: NULLs, Windows, Running Totals, Dates & Finance Scenarios

* \[ \] **\[AS-6\]** Customers with no orders, three ways: `NOT EXISTS`, `LEFT JOIN` with `IS NULL`, and `NOT IN`. Explain the `NULL` trap in `NOT IN`.
* \[ \] **\[LTM-1\]** Salary band with `CASE`: 80K and above is High, 60-80K is Medium, else Low.
* \[ \] **\[LTM-4\]** Handle `NULL` salary and `NULL` location (`COALESCE`, `NULLS LAST`, excluding `NULL`s from averages).
* \[ \] **\[ARP-C HTC\]** How do window functions treat `NULL`s in `ORDER BY`, `LAG` defaults, and aggregates?
* \[ \] **\[AS-5\]** Employee to manager hierarchy using a self join.
* \[ \] **\[LTM-9\]** Compare manager salary with employee salary. List employees who earn more than their manager.
* \[ \] **\[AS-8\]** Department percentage contribution to total revenue.
* \[ \] **\[DEL-3\] ★** Total revenue per customer from `Orders` and `Order_Items`.
* \[ \] **\[DEL-4\] ★** Customers who spent the most in the last month.
* \[ \] **\[DEL-1\] ★** Customers with no transactions in the last 90 days.
* \[ \] **\[SQL-7\]** Employees who joined in the last 6 months from today.
* \[ \] **\[AS-7\]** Running total of sales by date.
* \[ \] **\[SQL-8\]** Running total of salaries ordered by employee ID.
* \[ \] **\[DEL-2\] ★** Running account balance per customer (credits and debits).
* \[ \] **\[WIP-2\]** Daily average transaction amount per customer.
* \[ \] **\[WIP-1\] ★** Accounts with transactions above a threshold within any 24-hour period.
* \[ \] **\[AS-11\]** Days between each user's first and last post, including users with one post.
* \[ \] **\[AS-12\]** Latest row per customer by `updated_at`, with `record_id` as tie-breaker.
* \[ \] **\[AS-2\]** Latest record per employee or customer. *R:* Solve it with `FIRST_VALUE`, not `ROW_NUMBER`.
* \[ \] **\[DEL-5\]** Age bracket question: bucket users into 0-18, 19-30, 31-45, and 46+ and count them.
* \[ \] **\[DEL-6\]** Convert 3 rows into one column (`STRING_AGG`, `LISTAGG`, or `GROUP_CONCAT`).
* \[ \] **\[ARP-C Align/Mastercard\]** Find the most frequently occurring word in a text column.
* \[ \] **\[AMX-1\]** Window function drill: 3-row moving average, running max, and `LAG`/`LEAD` in one query.
* \[ \] **\[NAG-1\]** From a student table, take the best 3 marks per student and average them.
* \[ \] **\[ARP-C Paytm\] ★** Monthly airline booking revenue, same-month-last-year revenue, and growth %.
* \[ \] **`NEW` ★** Month-over-month revenue growth with `LAG`. Handle the first month and zero denominators.
* \[ \] **\[AS-14\]** Remove reverse-direction duplicate flight routes.
* \[ \] **\[AS-15\]** Rank teams by NRR using competition ranking (`RANK`), with ties sorted alphabetically.
* \[ \] **\[AS-4\] ★** Employees present 3 or more consecutive days.
* \[ \] **\[AMX-3\] ★** Numbers appearing three times consecutively.
* \[ \] **\[ARP-C Axis\]** `GROUP BY` vs `PARTITION BY`. Show one query that uses both.

---

## Day 3: Advanced Patterns, SCD, MERGE & Data Engineering SQL

* \[ \] **\[AS-13\] ★** Campaign last-touch attribution: the most recent touch strictly before purchase, then revenue per campaign.
* \[ \] **\[AMX-2\]** Recursive CTE: print an org chart with level and full path.
* \[ \] **`NEW`** Recursive CTE: generate numbers 1 to 100 and a date series.
* \[ \] **`NEW`** Fill missing dates with a date spine and show 0 for days with no sales.
* \[ \] **`NEW` ★** Gaps and islands: longest login streak per user.
* \[ \] **\[AS-4\] ★** *R:* Consecutive days using the date minus `ROW_NUMBER` trick.
* \[ \] **\[AMX-3\]** *R:* Consecutive numbers using `LAG` and `LEAD` instead of the row-number trick.
* \[ \] **`NEW`** Sessionization: start a new session after 30 minutes of inactivity.
* \[ \] **`NEW`** Day-1 and day-7 retention by signup cohort.
* \[ \] **`NEW`** Each user's first and last purchase, and days to the second purchase.
* \[ \] **`NEW`** Funnel: view to cart to purchase conversion per product.
* \[ \] **`NEW`** Median salary per department (no `MEDIAN` function available).
* \[ \] **`NEW`** Quartiles with `NTILE` and `PERCENT_RANK`. Find employees in the top 10%.
* \[ \] **`NEW`** Pivot monthly sales into columns with conditional aggregation.
* \[ \] **`NEW`** Unpivot columns into rows.
* \[ \] **`NEW`** Customers who ordered in 3 consecutive months.
* \[ \] **`NEW`** Customers who bought all products (relational division).
* \[ \] **`NEW`** Pairs of employees in the same department with the same salary (self join, no mirror pairs).
* \[ \] **`NEW`** Merge overlapping booking intervals.
* \[ \] **`NEW`** Maximum concurrent users from login and logout events.
* \[ \] **\[AS-14\]** *R:* Reverse flights solved with `LEAST` and `GREATEST`, then with `NOT EXISTS`.
* \[ \] **\[ARP-C Axis, DB\] ★** Upsert logic with `MERGE`: insert new rows, update changed rows, optional delete.
* \[ \] **\[ARP-C Axis, DB\] ★** Implement SCD Type 2 with `MERGE`. Also write an SCD Type 1 version.
* \[ \] **`NEW`** Point-in-time query: the customer's city as of a given date from an SCD2 table.
* \[ \] **\[LTM, WIP\]** Duplicates plus late-arriving, out-of-order records: keep the latest by event time and not by arrival time.
* \[ \] **\[ARP-C Axis\]** Incremental load with no watermark column: detect new, changed, and deleted rows with hash compare and `EXCEPT`.
* \[ \] **`NEW`** Split a delimited string into rows and extract the domain from an email.
* \[ \] **\[ARP-C Thoughtfocus, DB\]** View vs temp view vs materialized view vs complex view. When would you use each?
* \[ \] **\[DB\]** Remove duplicates from a Delta table in place (`MERGE` or `DELETE` with `ROW_NUMBER`).
* \[ \] **`NEW`** Data quality profile: orphan foreign keys, `NULL` percentage per column, and duplicate keys in one script.

---

## Day 4: Timed Repeats, Scenarios, Optimization & Mock

* \[ \] **\[PWC-3\] ★** Optimize a slow SQL query: execution plan, indexes, partition pruning, avoiding `SELECT *` and non-sargable filters.
* \[ \] **\[DB\] ★** Find and optimize an expensive query in Databricks (query profile, shuffle, skew).
* \[ \] **\[NAG-6\]** Broadcast join hint and skew join in Spark SQL. When does each help?
* \[ \] **\[AS-15\]** *R (timed, 8 min):* NRR ranking. Then produce `DENSE_RANK` and compare.
* \[ \] **\[AS-3, SQL-6\]** *R (timed):* Top N per department with ties.
* \[ \] **`NEW`** Running total that resets every month.
* \[ \] **\[AS-13\]** *R:* First-touch and linear attribution variants.
* \[ \] **\[AS-9\]** *R:* Second-highest salary without window functions and without `LIMIT`.
* \[ \] **\[SQL-10\]** *R (timed):* Delete duplicates keeping the latest row.
* \[ \] **\[WIP-1\]** *R:* 24-hour threshold using a range window, then a self join. Compare performance.
* \[ \] **\[ARP-C Paytm\]** *R:* YoY growth when the prior year is missing for some months.
* \[ \] **\[DEL-1\]** *R:* Inactive customers plus customers who came back after inactivity.
* \[ \] **`NEW`** Customers whose order amount increased in 3 consecutive orders.
* \[ \] **`NEW`** 7-day rolling average revenue that counts only full windows.
* \[ \] **`NEW`** Top 3 products per category by revenue, with market share percent.
* \[ \] **`NEW`** Employees who earn more than every employee in another named department.
* \[ \] **`NEW`** Write a reusable query for the Nth highest salary with N as a parameter.
* \[ \] **`NEW`** Delete old duplicates from a 100-million-row table safely, in batches.
* \[ \] **`NEW`** Customer lifetime value with a churn flag (no order in 60 days).
* \[ \] **\[DEL, WIP\]** Duplicate transactions from a source glitch: same account, amount, and within 5 minutes.
* \[ \] **\[DEL\]** Reconcile source vs target tables: row counts, missing rows, and mismatched balances (`EXCEPT` or `FULL OUTER JOIN`).
* \[ \] **`NEW`** Find the first date each account's balance went negative.
* \[ \] **\[DEL-2\]** *R:* Running balance with an overdraft alert flag.
* \[ \] **`NEW`** Percentage of orders delivered late per region, ranked.
* \[ \] **\[ARP-C Axis, AMX-1\]** *R:* `WHERE` vs `HAVING` vs `QUALIFY`, and `GROUP BY` vs `PARTITION BY`.
* \[ \] **`NEW`** CTE vs subquery vs temp table. When does each win?
* \[ \] **`NEW`** `UNION` vs `UNION ALL`, and `EXISTS` vs `IN`. Show the `NULL` traps.
* \[ \] **`NEW`** Clustered vs non-clustered index, and partitioning vs bucketing.
* \[ \] **\[NTT-1\]** *R:* Join row counts again, now with duplicate keys and `NULL` keys on both sides.
* \[ \] **FINAL MOCK (45 minutes, no notes):** \[AS-13\] attribution, then \[AS-4\] consecutive days, then SCD2 with `MERGE`.
