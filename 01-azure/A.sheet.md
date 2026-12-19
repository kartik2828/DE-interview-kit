# Data Engineering Interview Question Bank

A structured, GitHub-ready checklist covering Databricks, Company-Wise Questions, SQL, PySpark, Azure Data Factory, and key OneNote topics.

---

## Progress Summary

| Section | Completed | Pending | Total |
| :--- | :---: | :---: | :---: |
| **1. Databricks** | 5 | 36 | 41 |
| **2. Company-Wise Questions** | 0 | 49 | 49 |
| **3. SQL** | 7 | 8 | 15 |
| **4. PySpark / Spark Coding** | 0 | 13 | 13 |
| **5. Azure Data Factory & Data Engineering** | 0 | 10 | 10 |
| **6. Important Topics Captured in OneNote** | 0 | 17 | 17 |
| **Total** | **12** | **133** | **145** |

---

## 1. Databricks

* \[x\] **1.** \~\~What is a Unity Catalog Volume? Why use a Volume when ADLS is already available?\~\~
* \[x\] **2.** \~\~What is a Storage Credential? How is it used to access ADLS securely?\~\~
* \[x\] **3.** \~\~What is a Databricks Asset Bundle? How would you deploy code across environments?\~\~
* \[x\] **4.** \~\~What is Photon, and how is it different from Adaptive Query Execution (AQE)?\~\~
* \[x\] **5.** \~\~What is the difference between a job cluster and an all-purpose cluster?\~\~
* \[ \] **6.** How do you change or enforce a cluster policy?
* \[ \] **7.** How can you enforce auto-termination by default for newly created clusters at workspace level?
* \[ \] **8.** How would you troubleshoot a failed production job running on a job cluster when logs are unavailable?
* \[ \] **9.** How do you optimize Databricks cluster cost?
* \[ \] **10.** Which Databricks resources can be managed through Terraform or infrastructure as code?
* \[ \] **11.** How do you connect to external APIs from Databricks?
* \[ \] **12.** What grants does a service principal need to query a Unity Catalog table?
* \[ \] **13.** What is the Databricks control plane? What belongs to the data/compute plane?
* \[ \] **14.** What is Lakeflow Declarative Pipelines?
* \[ \] **15.** What is the difference between Delta tables and Parquet files?
* \[ \] **16.** What is the Delta transaction log, and what information does it maintain?
* \[ \] **17.** What is Delta `MERGE`? How is it used for upserts?
* \[ \] **18.** Explain Delta Lake time travel. How can you restore a table to an earlier version?
* \[ \] **19.** How would you recover 1,000 records after 200 records were deleted from a Delta table?
* \[ \] **20.** What is `VACUUM` in Delta Lake? Explain retention and recovery considerations.
* \[ \] **21.** How do you handle small-file problems in Delta Lake?
* \[ \] **22.** What is the difference between partitioning and Z-Ordering?
* \[ \] **23.** What is Liquid Clustering, and how does it differ from partitioning and Z-Ordering?
* \[ \] **24.** Why does Databricks still support Z-Ordering when Liquid Clustering is available?
* \[ \] **25.** How do schema enforcement and schema evolution differ?
* \[ \] **26.** How would you handle a sudden schema change in an incoming data source?
* \[ \] **27.** What is the difference between managed and external tables?
* \[ \] **28.** If a file is created successfully but an external table returns no data, how would you troubleshoot it?
* \[ \] **29.** If you can read one table but lack access to another table in a join, what happens? What role does Unity Catalog play?
* \[ \] **30.** Explain broadcast joins and the broadcast threshold. When would you avoid broadcasting?
* \[ \] **31.** What are Spark storage levels, and when would you use caching or persistence?
* \[ \] **32.** Explain lazy evaluation in Spark. When is a transformation actually executed?
* \[ \] **33.** What is the difference between narrow and wide transformations?
* \[ \] **34.** Explain `repartition` versus `coalesce`.
* \[ \] **35.** What is data skew, and how would you use salting to address it?
* \[ \] **36.** What Spark and Databricks optimization techniques have you used?
* \[ \] **37.** How do you integrate Databricks with DevOps and CI/CD?
* \[ \] **38.** How would you design an end-to-end Azure Databricks platform?
* \[ \] **39.** How would you ingest data from SQL Server, SAP HANA, and MySQL into a Bronze layer?
* \[ \] **40.** How would you implement incremental ingestion and maintain historical changes using SCD Type 2?
* \[ \] **41.** How would you design a real-time event analytics platform with fresh dashboards and multi-year analytical history?

---

## 2. Company-Wise Questions

* \[ \] **1. \[Cirrus Labs\]** What is a Volume in Unity Catalog? Why use it when ADLS is available?
* \[ \] **2. \[Cirrus Labs\]** What is a Storage Credential?
* \[ \] **3. \[Cirrus Labs\]** What is a Databricks Asset Bundle, and how would you deploy code?
* \[ \] **4. \[Cirrus Labs\]** What is Photon, and how does it differ from AQE?
* \[ \] **5. \[Cirrus Labs\]** Job cluster versus all-purpose cluster?
* \[ \] **6. \[Cirrus Labs\]** How would you enforce default cluster auto-termination at workspace level?
* \[ \] **7. \[Cirrus Labs\]** What grants are required for a service principal to query a table?
* \[ \] **8. \[Cirrus Labs\]** How would you troubleshoot a production job failure when logs are unavailable?
* \[ \] **9. \[Cirrus Labs\]** How would you set up an end-to-end Azure Databricks platform?
* \[ \] **10. \[Cirrus Labs\]** What Databricks resources can be managed using Terraform?
* \[ \] **11. \[Cirrus Labs\]** How do you connect to APIs from Databricks?
* \[ \] **12. \[HTC\]** Write a query to find the highest salary in each department.
* \[ \] **13. \[HTC\]** How do window functions handle `NULL` values?
* \[ \] **14. \[HTC\]** What is in the Databricks control plane?
* \[ \] **15. \[HTC\]** What is Lakeflow Declarative Pipelines?
* \[ \] **16. \[Paytm\]** Design a real-time Kafka-based customer-location pipeline that enriches coordinates with city/state and exports results to a third-party tool.
* \[ \] **17. \[Paytm\]** How would you maintain customer-location history using SCD Type 2?
* \[ \] **18. \[Paytm\]** Design a streaming architecture for 20 million events per day, a two-minute dashboard refresh, and a 99% SLA.
* \[ \] **19. \[Paytm\]** Find monthly airline booking revenue, same-month-last-year revenue, and growth percentage.
* \[ \] **20. \[Tiger Analytics\]** Flatten nested customer, order, and item arrays in PySpark.
* \[ \] **21. \[Publicis Sapient\]** Explain Delta Lake `VACUUM` in depth.
* \[ \] **22. \[Publicis Sapient\]** What is Delta `MERGE`?
* \[ \] **23. \[Publicis Sapient\]** What is dictionary encoding?
* \[ \] **24. \[Publicis Sapient\]** Write Python code with two parameters; what happens if only one argument is passed?
* \[ \] **25. \[ai\]** For a write-heavy table, would you choose a normalized or denormalized schema, and why?
* \[ \] **26. \[ai\]** For a read-heavy table, would you choose a normalized or denormalized schema, and why?
* \[ \] **27. \[ai\]** Explain call by value and call by reference.
* \[ \] **28. \[Digibytes\]** A pipeline-created file exists and appears correct, but the external table returns no data. How would you troubleshoot?
* \[ \] **29. \[Digibytes\]** How would you connect Databricks to SQL Server, SAP HANA, and MySQL and ingest their data into Bronze?
* \[ \] **30. \[Digibytes\]** How would you restore a Delta table to version 0?
* \[ \] **31. \[Digibytes\]** Explain time travel in Delta Lake.
* \[ \] **32. \[Digibytes\]** If you have access to one table but not another, what happens when you try to join them? What role does Unity Catalog play?
* \[ \] **33. \[Align Technology / Mastercard\]** Remove duplicate records from a dataset.
* \[ \] **34. \[Align Technology / Mastercard\]** Find the most frequently occurring word.
* \[ \] **35. \[Axis Max Life\]** How would you implement incremental loading when no watermark column is available?
* \[ \] **36. \[Axis Max Life\]** Explain the difference between `GROUP BY` and `PARTITION BY`.
* \[ \] **37. \[Axis Max Life\]** Explain the difference between a stage, task, and job.
* \[ \] **38. \[Axis Max Life\]** What is SCD Type 2?
* \[ \] **39. \[Axis Max Life\]** What is upsert logic?
* \[ \] **40. \[Thoughtfocus\]** What is a materialized view?
* \[ \] **41. \[Thoughtfocus\]** What is a semantic model?
* \[ \] **42. \[Thoughtfocus\]** How does a complex view differ from a materialized view?
* \[ \] **43. \[Coforge / Encore\]** What authentication methods are available in Azure Data Factory?
* \[ \] **44. \[Coforge / Encore\]** How would you limit a REST API pipeline to 100 hits per day?
* \[ \] **45. \[Coforge / Encore\]** How would you ingest from four Oracle servers with different credentials using one parameterized Linked Service?
* \[ \] **46. \[Coforge / Encore\]** When would you use a broadcast join, and what is the size threshold?
* \[ \] **47. \[Coforge / Encore\]** Explain narrow and wide transformations.
* \[ \] **48. \[Coforge / Encore\]** What is the ADF retry policy?
* \[ \] **49. \[Coforge / Encore\]** What is the Databricks control plane?

---

## 3. SQL

* \[x\] **1.** \~\~Remove duplicate records while retaining one row per employee.\~\~
* \[x\] **2.** \~\~Find the latest record for each employee or customer.\~\~
* \[x\] **3.** \~\~Find the top two or top three salaries department-wise.\~\~
* \[x\] **4.** \~\~Find employees present for three or more consecutive days.\~\~
* \[x\] **5.** \~\~Build an employee-manager hierarchy using a self-join.\~\~
* \[x\] **6.** \~\~Find customers who have no orders.\~\~
* \[x\] **7.** \~\~Calculate a running total of sales by date.\~\~
* \[ \] **8.** Calculate each department’s percentage contribution to total revenue.
* \[ \] **9.** Find the second-highest salary.
* \[ \] **10.** Find the department with the maximum average salary.
* \[ \] **11.** Calculate the number of days between each user’s first and last post.
* \[ \] **12.** For each customer, select the latest row using an update timestamp.
* \[ \] **13.** For each campaign, attribute a purchase to the most recent campaign touchpoint before purchase, then calculate campaign revenue.
* \[ \] **14.** Given flight source and destination pairs, remove reverse-direction duplicates.
* \[ \] **15.** Rank teams by NRR, displaying the top team first, second team next, and remaining teams in descending NRR order.

---

## 4. PySpark / Spark Coding

* \[ \] **1.** Flatten a nested JSON struct into columns.
* \[ \] **2.** Explode an array into separate rows.
* \[ \] **3.** Flatten nested arrays of structs such as `customer -> orders -> items`.
* \[ \] **4.** Read JSON using an explicit schema.
* \[ \] **5.** Read CSV using an explicit schema and header option.
* \[ \] **6.** Write a DataFrame to a managed Delta table.
* \[ \] **7.** Write a DataFrame to an external Delta path.
* \[ \] **8.** Handle `NULL` values using `fillna` or other appropriate transformations.
* \[ \] **9.** Remove duplicates and retain the latest record using a window function.
* \[ \] **10.** Apply window functions to rank rows within each department.
* \[ \] **11.** Perform group-level aggregations.
* \[ \] **12.** Read a CSV, deduplicate it, and incrementally load it into a Delta table.
* \[ \] **13.** Create a reusable Python function and explain behavior when a required argument is missing.

---

## 5. Azure Data Factory & Data Engineering

* \[ \] **1.** How would you parameterize a reusable pipeline to ingest data from 50+ source systems into ADLS?
* \[ \] **2.** How do you choose between Azure Integration Runtime and Self-hosted Integration Runtime?
* \[ \] **3.** How would you implement API throttling or a daily request limit?
* \[ \] **4.** How would you securely parameterize server names, usernames, and passwords using Key Vault?
* \[ \] **5.** How would you implement retry logic and failure handling in ADF?
* \[ \] **6.** How would you implement incremental loading when a source has no watermark column?
* \[ \] **7.** Explain the difference between `GROUP BY` and `PARTITION BY`.
* \[ \] **8.** Explain the difference between a stage, task, and job.
* \[ \] **9.** What is Lambda Architecture?
* \[ \] **10.** How would you handle schema changes arriving unexpectedly?

---

## 6. Important Topics Captured in OneNote (No complete question recorded)

* \[ \] **1.** Databricks salting and optimization techniques
* \[ \] **2.** Databricks AI capabilities: Genie, Codex, AI/BI, and foundation models
* \[ \] **3.** Semantic models and AI-generated summaries
* \[ \] **4.** Rebate Hub reporting and analytics
* \[ \] **5.** Parquet compression: dictionary encoding and run-length encoding
* \[ \] **6.** Delta Lake transaction logs and transformation logs
* \[ \] **7.** Delta Lake small-file optimization
* \[ \] **8.** Partitioning, Z-Ordering, and Liquid Clustering
* \[ \] **9.** Unity Catalog permissions, table access, and governance
* \[ \] **10.** Databricks integration with DevOps and CI/CD
* \[ \] **11.** Spark storage levels and caching
* \[ \] **12.** ADF authentication methods and retry policies
* \[ \] **13.** Streaming ingestion with Kafka and checkpointing
* \[ \] **14.** Real-time data architecture and historical data management
* \[ \] **15.** Schema normalization versus denormalization
* \[ \] **16.** Python parameter passing: call by value and call by reference
* \[ \] **17.** Materialized views, complex views, and semantic models

---

> **Note:** Company names and questions are included where identifiable in the supplied ZIP and OneNote content. Some OneNote entries were topic fragments, so they are listed as topics rather than converted into assumed interview questions.
