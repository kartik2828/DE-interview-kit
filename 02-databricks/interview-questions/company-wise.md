- [x]  1. What is Databricks, and how is it different from a traditional data warehouse?
- [x]  2.Explain the Databricks Lakehouse architecture.
- [x]  3.What are the key components of Databricks?
- [x]  4.What is the difference between a Databricks workspace, cluster, and SQL warehouse?
- [x]  5.What are notebooks in Databricks, and how are they used in data engineering?
- [x]  6.What is Databricks Runtime (DBR), and why is the runtime version important?
- [x]  7.What is the difference between all-purpose clusters and job clusters?
- [x]  8.What are cluster policies, and why are they useful?
Apache Spark & Performance
- [x]  9.Explain Spark's architecture: driver, executors, tasks, and stages.
- [x]  10.What is lazy evaluation in Spark?
- [x]  11.What is the difference between transformations and actions?
- [x]  12.What is the difference between narrow and wide transformations?
- [x]  13.What causes a shuffle in Spark, and why can it be expensive?
- [x]  14.What is partitioning in Spark?
- [x]  15.What is the difference between repartition() and coalesce()?
- [ ]  16.How would you troubleshoot a slow Spark job?
- [ ]  17.What is data skew, and how can you handle it?
- [ ]  18.When would you use broadcast joins?
- [ ]  19.What is caching/persisting in Spark, and when should you use it?
Delta Lake
- [ ]  20.What is Delta Lake, and why is it important in Databricks?
- [ ]  How does Delta Lake provide ACID transactions?
- [ ]  What is the Delta transaction log (_delta_log)?
- [ ]  What is the difference between a managed Delta table and an external Delta table?
- [ ]  What is Delta Lake time travel? Give a practical use case.
- [ ]  What is the difference between RESTORE and time travel?
- [ ]  What is OPTIMIZE in Delta Lake?
Databricks Data Engineer Interview — Page 2
- [ ]  What is Z-ORDER, and when should it be used?
- [ ]  What is VACUUM, and what risks should you consider before running it?
- [ ]  What is schema enforcement vs schema evolution in Delta Lake?
- [ ]  How do MERGE, INSERT, UPDATE, and DELETE work with Delta tables?
- [ ]  How would you implement an incremental load using Delta Lake?
Databricks SQL & Data Modeling
- [ ]  What is the difference between a view, temporary view, and materialized view in Databricks?
- [ ]  How do you implement SCD Type 1 in Databricks?
- [ ]  How do you implement SCD Type 2 using Delta Lake?
- [ ]  How would you remove duplicate records from a Delta table?
- [ ]  How do window functions help in data engineering use cases?
- [ ]  How would you identify and optimize an expensive SQL query in Databricks?
Unity Catalog & Governance
- [ ]  What is Unity Catalog, and why is it used?
- [ ]  Explain the Unity Catalog hierarchy: metastore, catalog, schema, and table.
- [ ]  What is the difference between managed and external tables under Unity Catalog?
- [ ]  How does Unity Catalog handle access control and permissions?
- [ ]  What is data lineage in Unity Catalog?
- [ ]  What are external locations and storage credentials?
- [ ]  How would you securely connect Databricks to cloud storage?
Jobs, Workflows & Production
- [ ]  What are Databricks Workflows/Jobs, and how do you schedule a production pipeline?
- [ ]  How do you pass parameters between Databricks jobs and notebooks?
- [ ]  How do you handle failures and retries in Databricks workflows?
- [ ]  What is job cluster reuse, and how can you reduce compute cost?
- [ ]  How would you monitor a production Databricks pipeline?
- [ ]  How do you implement CI/CD for Databricks notebooks and jobs?
- [ ]  How would you migrate a legacy ETL pipeline such as Talend/ADF to Databricks?
- [ ]  Design an end-to-end Databricks pipeline for ingesting files, transforming data, and loading curated
Delta tables.
- [ ]  What is the difference between narrow and wide transformations in Spark?
- [ ]  Explain how partitioning works in PySpark and why it matters.
- [ ]  How do you handle null values in a DataFrame efficiently?
- [ ]  What are window functions in PySpark? Give a use case.
- [ ]  How does caching/persisting work in Spark and when should you use it?
- [ ]  Explain the difference between repartition() and coalesce() with use cases.
