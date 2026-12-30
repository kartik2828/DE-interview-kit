# SQL Interview Prep & Data Engineering Practice Tracker

A structured, 4-day SQL practice checklist covering core querying, window functions, data engineering patterns, and performance optimization.

---

## Core Warm-up Queries

* [x] **1** Remove duplicate values from the employee table.
* [x] **2** Find duplicate values in the employee table.
* [x] **3** Find the highest-earning employee based on each position.
* [x] **4** Get the top 3 highest-earning employees.
* [x] **5** Get the top 3 lowest-earning employees.
* [x] **6** Find the top 3 highest-paid employees in each department.
* [x] **7** Find employees who joined in the last 6 months from today.
* [x] **8** Calculate the running total of salaries ordered by employee ID.
* [x] **9** Find departments with more than 5 employees.
* [x] **10** Remove duplicate records from a table without using `DISTINCT`.
* [x] **11** Find employees whose salary is higher than the average salary of their department.
* [x] **12** Find the numbers that are not present in a column (missing sequence).
* [x] **13** Create pairs of `A - B` with talking time, without any duplicates.
* [x] **14** Split a single record containing 3 comma-separated values into 3 separate rows (`CROSS APPLY STRING_SPLIT`).

---

## Day 1: Joins, Duplicates, Top-N & Ranking

* [x] **15** **[NTT-1]** TableA and TableB each have 7 rows. Build data so that `INNER=7`, `LEFT=9`, `RIGHT=10`, `FULL=12`, and `CROSS=49`. Explain why.
* [x] **16** **[PWC-4]** List every join type and when to use it. Add semi join and anti join.
* [x] **17** **[NTT-2]** Get the first 3 characters of a string (`LEFT` or `SUBSTRING`). Also get the last 3.
* [x] **18** **[NTT-3] ★** Validate a PAN number: 5 uppercase letters, 4 digits, 1 uppercase letter, length 10.
* [x] **19** **[SQL-1]** Remove duplicate values from the employee table.
* [x] **20** **[SQL-2]** Find duplicate values in the employee table.
* [x] **21** **[ACC-1]** Detect duplicate records based on multiple columns.
* [x] **22** **[AS-1] ★** Remove duplicates while retaining one row per employee.
* [x] **23** **[SQL-10]** Remove duplicate records without using `DISTINCT`.
* [x] **24** **[PWC-1]** Find and remove duplicates efficiently on a very large table. Compare the `ROW_NUMBER` CTE delete with a self-join delete.
* [x] **25** **[ARP-C Align/Mastercard]** Remove duplicate records from a dataset.
* [x] **26** **[SQL-3]** Highest earning employee for each position.
* [x] **27** **[ARP-C HTC]** Highest salary in each department.
* [x] **28** **[SQL-4]** Top 3 highest earning employees.
* [x] **29** **[SQL-5]** Top 3 lowest earning employees.
* [x] **30** **[NTT-4]** Top 3 employees by salary with no duplicate ranking positions (`ROW_NUMBER`).
* [x] **31** **[SQL-6]** Top 3 highest-paid employees in each department.
* [x] **32** **[AS-3] ★** Top 2 or top 3 salaries department-wise, with ties handled (`DENSE_RANK`).
* [x] **33** **[AS-9]** Second-highest distinct salary. Return `NULL` if it does not exist.
* [x] **34** **[LTM-6]** 2nd highest salary in every department.
* [x] **35** **[LTM-5]** 3rd highest-paid employee per department.
* [x] **36** **[PWC-2]** `ROW_NUMBER` vs `RANK` vs `DENSE_RANK` with a worked example.
* [x] **37** **[SQL-11]** Employees whose salary is above their department average.
* [x] **38** **[LTM-7]** *R:* Same question, solved with a window `AVG` instead of a join or subquery.
* [x] **39** **[LTM-8]** Employees earning more than the average salary of the IT department.
* [x] **40** **[AS-10]** Department with the maximum average salary. Return all departments if there is a tie.
* [x] **41** **[LTM-3 + NAG-8]** Location-wise average salary, and the location with the maximum average.
* [x] **42** **[SQL-9]** Departments with more than 5 employees (`HAVING`).
* [x] **43** **[LTM-2]** Department-wise employee count, including departments with 0 employees.

---

## Day 2: NULLs, Windows, Running Totals, Dates & Finance Scenarios

* [ ] **44** **[AS-6]** Customers with no orders, three ways: `NOT EXISTS`, `LEFT JOIN` with `IS NULL`, and `NOT IN`. Explain the `NULL` trap in `NOT IN`.
* [ ] **45** **[LTM-1]** Salary band with `CASE`: 80K and above is High, 60-80K is Medium, else Low.
* [ ] **46** **[LTM-4]** Handle `NULL` salary and `NULL` location (`COALESCE`, `NULLS LAST`, excluding `NULL`s from averages).
* [ ] **47** **[ARP-C HTC]** How do window functions treat `NULL`s in `ORDER BY`, `LAG` defaults, and aggregates?
* [ ] **48** **[AS-5]** Employee to manager hierarchy using a self join.
* [ ] **49** **[LTM-9]** Compare manager salary with employee salary. List employees who earn more than their manager.
* [ ] **50** **[AS-8]** Department percentage contribution to total revenue.
* [ ] **51** **[DEL-3] ★** Total revenue per customer from `Orders` and `Order_Items`.
* [ ] **52** **[DEL-4] ★** Customers who spent the most in the last month.
* [ ] **53** **[DEL-1] ★** Customers with no transactions in the last 90 days.
* [ ] **54** **[SQL-7]** Employees who joined in the last 6 months from today.
* [ ] **55** **[AS-7]** Running total of sales by date.
* [ ] **56** **[SQL-8]** Running total of salaries ordered by employee ID.
* [ ] **57** **[DEL-2] ★** Running account balance per customer (credits and debits).
* [ ] **58** **[WIP-2]** Daily average transaction amount per customer.
* [ ] **59** **[WIP-1] ★** Accounts with transactions above a threshold within any 24-hour period.
* [ ] **60** **[AS-11]** Days between each user's first and last post, including users with one post.
* [ ] **61** **[AS-12]** Latest row per customer by `updated_at`, with `record_id` as tie-breaker.
* [ ] **62** **[AS-2]** Latest record per employee or customer. *R:* Solve it with `FIRST_VALUE`, not `ROW_NUMBER`.
* [ ] **63** **[DEL-5]** Age bracket question: bucket users into 0-18, 19-30, 31-45, and 46+ and count them.
* [ ] **64** **[DEL-6]** Convert 3 rows into one column (`STRING_AGG`, `LISTAGG`, or `GROUP_CONCAT`).
* [ ] **65** **[ARP-C Align/Mastercard]** Find the most frequently occurring word in a text column.
* [ ] **66** **[AMX-1]** Window function drill: 3-row moving average, running max, and `LAG`/`LEAD` in one query.
* [ ] **67** **[NAG-1]** From a student table, take the best 3 marks per student and average them.
* [ ] **68** **[ARP-C Paytm] ★** Monthly airline booking revenue, same-month-last-year revenue, and growth %.
* [ ] **69** **`NEW` ★** Month-over-month revenue growth with `LAG`. Handle the first month and zero denominators.
* [ ] **70** **[AS-14]** Remove reverse-direction duplicate flight routes.
* [ ] **71** **[AS-15]** Rank teams by NRR using competition ranking (`RANK`), with ties sorted alphabetically.
* [ ] **72** **[AS-4] ★** Employees present 3 or more consecutive days.
* [ ] **73** **[AMX-3] ★** Numbers appearing three times consecutively.
* [ ] **74** **[ARP-C Axis]** `GROUP BY` vs `PARTITION BY`. Show one query that uses both.

---

## Day 3: Advanced Patterns, SCD, MERGE & Data Engineering SQL

* [ ] **75** **[AS-13] ★** Campaign last-touch attribution: the most recent touch strictly before purchase, then revenue per campaign.
* [ ] **76** **[AMX-2]** Recursive CTE: print an org chart with level and full path.
* [ ] **77** **`NEW`** Recursive CTE: generate numbers 1 to 100 and a date series.
* [ ] **78** **`NEW`** Fill missing dates with a date spine and show 0 for days with no sales.
* [ ] **79** **`NEW` ★** Gaps and islands: longest login streak per user.
* [ ] **80** **[AS-4] ★** *R:* Consecutive days using the date minus `ROW_NUMBER` trick.
* [ ] **81** **[AMX-3]** *R:* Consecutive numbers using `LAG` and `LEAD` instead of the row-number trick.
* [ ] **82** **`NEW`** Sessionization: start a new session after 30 minutes of inactivity.
* [ ] **83** **`NEW`** Day-1 and day-7 retention by signup cohort.
* [ ] **84** **`NEW`** Each user's first and last purchase, and days to the second purchase.
* [ ] **85** **`NEW`** Funnel: view to cart to purchase conversion per product.
* [ ] **86** **`NEW`** Median salary per department (no `MEDIAN` function available).
* [ ] **87** **`NEW`** Quartiles with `NTILE` and `PERCENT_RANK`. Find employees in the top 10%.
* [ ] **88** **`NEW`** Pivot monthly sales into columns with conditional aggregation.
* [ ] **89** **`NEW`** Unpivot columns into rows.
* [ ] **90** **`NEW`** Customers who ordered in 3 consecutive months.
* [ ] **91** **`NEW`** Customers who bought all products (relational division).
* [ ] **92** **`NEW`** Pairs of employees in the same department with the same salary (self join, no mirror pairs).
* [ ] **93** **`NEW`** Merge overlapping booking intervals.
* [ ] **94** **`NEW`** Maximum concurrent users from login and logout events.
* [ ] **95** **[AS-14]** *R:* Reverse flights solved with `LEAST` and `GREATEST`, then with `NOT EXISTS`.
* [ ] **96** **[ARP-C Axis, DB] ★** Upsert logic with `MERGE`: insert new rows, update changed rows, optional delete.
* [ ] **97** **[ARP-C Axis, DB] ★** Implement SCD Type 2 with `MERGE`. Also write an SCD Type 1 version.
* [ ] **98** **`NEW`** Point-in-time query: the customer's city as of a given date from an SCD2 table.
* [ ] **99** **[LTM, WIP]** Duplicates plus late-arriving, out-of-order records: keep the latest by event time and not by arrival time.
* [ ] **100** **[ARP-C Axis]** Incremental load with no watermark column: detect new, changed, and deleted rows with hash compare and `EXCEPT`.
* [ ] **101** **`NEW`** Split a delimited string into rows and extract the domain from an email.
* [ ] **102** **[ARP-C Thoughtfocus, DB]** View vs temp view vs materialized view vs complex view. When would you use each?
* [ ] **103** **[DB]** Remove duplicates from a Delta table in place (`MERGE` or `DELETE` with `ROW_NUMBER`).
* [ ] **104** **`NEW`** Data quality profile: orphan foreign keys, `NULL` percentage per column, and duplicate keys in one script.

---

## Day 4: Timed Repeats, Scenarios, Optimization & Mock

* [ ] **105** **[PWC-3] ★** Optimize a slow SQL query: execution plan, indexes, partition pruning, avoiding `SELECT *` and non-sargable filters.
* [ ] **106** **[DB] ★** Find and optimize an expensive query in Databricks (query profile, shuffle, skew).
* [ ] **107** **[NAG-6]** Broadcast join hint and skew join in Spark SQL. When does each help?
* [ ] **108** **[AS-15]** *R (timed, 8 min):* NRR ranking. Then produce `DENSE_RANK` and compare.
* [ ] **109** **[AS-3, SQL-6]** *R (timed):* Top N per department with ties.
* [ ] **110** **`NEW`** Running total that resets every month.
* [ ] **111** **[AS-13]** *R:* First-touch and linear attribution variants.
* [ ] **112** **[AS-9]** *R:* Second-highest salary without window functions and without `LIMIT`.
* [ ] **113** **[SQL-10]** *R (timed):* Delete duplicates keeping the latest row.
* [ ] **114** **[WIP-1]** *R:* 24-hour threshold using a range window, then a self join. Compare performance.
* [ ] **115** **[ARP-C Paytm]** *R:* YoY growth when the prior year is missing for some months.
* [ ] **116** **[DEL-1]** *R:* Inactive customers plus customers who came back after inactivity.
* [ ] **117** **`NEW`** Customers whose order amount increased in 3 consecutive orders.
* [ ] **118** **`NEW`** 7-day rolling average revenue that counts only full windows.
* [ ] **119** **`NEW`** Top 3 products per category by revenue, with market share percent.
* [ ] **120** **`NEW`** Employees who earn more than every employee in another named department.
* [ ] **121** **`NEW`** Write a reusable query for the Nth highest salary with N as a parameter.
* [ ] **122** **`NEW`** Delete old duplicates from a 100-million-row table safely, in batches.
* [ ] **123** **`NEW`** Customer lifetime value with a churn flag (no order in 60 days).
* [ ] **124** **[DEL, WIP]** Duplicate transactions from a source glitch: same account, amount, and within 5 minutes.
* [ ] **125** **[DEL]** Reconcile source vs target tables: row counts, missing rows, and mismatched balances (`EXCEPT` or `FULL OUTER JOIN`).
* [ ] **126** **`NEW`** Find the first date each account's balance went negative.
* [ ] **127** **[DEL-2]** *R:* Running balance with an overdraft alert flag.
* [ ] **128** **`NEW`** Percentage of orders delivered late per region, ranked.
* [ ] **129** **[ARP-C Axis, AMX-1]** *R:* `WHERE` vs `HAVING` vs `QUALIFY`, and `GROUP BY` vs `PARTITION BY`.
* [ ] **130** **`NEW`** CTE vs subquery vs temp table. When does each win?
* [ ] **131** **`NEW`** `UNION` vs `UNION ALL`, and `EXISTS` vs `IN`. Show the `NULL` traps.
* [ ] **132** **`NEW`** Clustered vs non-clustered index, and partitioning vs bucketing.
* [ ] **133** **[NTT-1]** *R:* Join row counts again, now with duplicate keys and `NULL` keys on both sides.
* [ ] **134** **FINAL MOCK (45 minutes, no notes):** [AS-13] attribution, then [AS-4] consecutive days, then SCD2 with `MERGE`.
