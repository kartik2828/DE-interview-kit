# PySpark interview questions — company-wise

All 150 questions, split into **Part 1 — Theory** (1–102: explain, compare, design, troubleshoot) and **Part 2 — Coding** (103–150: write code, implement, solve). ★ = frequently asked; company tags show where the question was asked.

## Part 1 — Theory questions

### Spark architecture, core concepts and partitioning

1. ★★ DB · DE · ARP — Explain Spark architecture: driver, executors, cluster manager, DAG, stages and tasks. What happens step by step when you submit a job?
2. ★ DB · ARP — What is lazy evaluation? When is a transformation actually executed?
3. ★ DB — Transformations vs actions. Give five examples of each.
4. ★★ DB · ARP · Coforge — Narrow vs wide transformations. Which ones cause a shuffle?
5. ★ ARP-Axis · ARP — Job vs stage vs task. How does Spark decide stage boundaries?
6. ★ AMX — SparkContext vs SparkSession. Why was SparkSession introduced?
7. DEL — Difference between MapReduce and Spark programming.
8. DEL — Difference between head(), take(), first(), limit() and collect().
9. NEW — RDD vs DataFrame vs Dataset. Why does PySpark have no typed Dataset API?
10. NEW — What is the Catalyst optimizer? Explain logical, optimized and physical plans using explain(True).
11. NEW — What is Tungsten, and what is whole-stage code generation?
12. DEL — Read modes (PERMISSIVE, DROPMALFORMED, FAILFAST) and write modes (append, overwrite, ignore, errorifexists).
13. ★★ DEL · ACC · EY — What is checkpointing in Spark? Checkpoint vs cache, and when would you use each?
14. DEL — What is a serializer in Spark? Java vs Kryo.
15. ★★ NAG — reduceByKey vs groupByKey. Which is more performant and why?
16. ★★ DB · LTM · AMX · ARP — repartition() vs coalesce(). Use cases, and why coalesce avoids a full shuffle.
17. ★★ DB · ARP · LTM — What is partitioning in Spark? How are partitions decided on a file read and after a shuffle (spark.sql.shuffle.partitions)?
18. ★ ARP — partitionBy vs bucketBy while writing. When does each help?
19. ★★ DB · NAG · ACC — What causes a shuffle, and why is it expensive?
20. ★★ DB · LTM · EY · ARP — cache() vs persist(). Default storage levels, and when you should not cache.
21. ARP — Spark storage levels: MEMORY_ONLY, MEMORY_AND_DISK, DISK_ONLY, serialized levels. How do you choose?
22. ★ AMX — Spark memory management: heap, unified memory (execution vs storage), off-heap and garbage collection.
23. NEW — Broadcast variables vs accumulators. What are they and when do you use them?
24. NEW — How does Spark achieve fault tolerance? Lineage, recomputation and task retry.
25. NEW — Client vs cluster deploy mode. Where does the driver run and why does it matter?
26. NEW — spark-submit and cluster config: executor memory, cores, instances and dynamic allocation.
27. ★ ARP · PWC — Parquet vs CSV vs JSON vs Avro vs ORC. Why is Parquet the default for analytics?
28. ARP — Parquet internals: dictionary encoding, run-length encoding, row groups and column pruning.
29. DB — What is Databricks Runtime (DBR) and why does the runtime version matter? All-purpose vs job cluster.
30. NEW — How do you read the Spark UI? Which tabs do you check first (Jobs, Stages, SQL, Storage, Executors)?

### Theory: DataFrame API concepts

31. ★ ACC · ARP — Schema inference vs a predefined schema (StructType) in PySpark. Which is better in production and why?
32. DE — withColumn vs select vs selectExpr. Why is chaining many withColumn calls slow?
33. NEW — All join types in PySpark, including left_semi and left_anti. How do you avoid duplicate column names after a join?

### Theory: Performance tuning and troubleshooting

34. ★★ DB · DEL · AMX · EY · LTM — How would you troubleshoot a slow Spark job? Give a step-by-step approach.
35. ★ DEL — A monthly load that takes 2 hours suddenly takes 8 hours. How do you find the bottleneck?
36. ★★ NAG · DB · ACC — Shuffle: what is it, why does it happen and what are the techniques to reduce it?
37. ★★ DB · NAG · AMX · ARP · LTM · EY — Broadcast join: when to use it, what is the threshold, and when should you avoid it?
38. ★ AMX · ARP — Broadcast join vs sort-merge join vs shuffle hash join. How does Spark choose?
39. EY — What is the impact of broadcast hints on worker memory?
40. ★★ DB · LTM · AMX · ARP · EY — What is data skew? How do you detect it and fix it?
41. ★ EY · LTM — Skew join optimization in Spark 3.x. How do you handle it manually if AQE is disabled?
42. ★★ NAG · LTM · ARP — AQE: coalescing partitions, switching join strategy, skew join. Show it with a real example.
43. NAG — Predicate pushdown and column pruning. Show it with explain().
44. ARP — Photon vs AQE. How are they different?
45. AMX — Bloom filters in Spark: what problem do they solve?
46. ★★ EY · LTM · ARP — Small file problem. How do auto compaction and OPTIMIZE solve it?
47. ★ ACC · AMX — A Databricks job is running out of memory. Driver OOM vs executor OOM: how do you troubleshoot each?
48. ★ EY · DE — How do you use UDFs efficiently? Why are vectorized (Pandas) UDFs preferred?
49. DE — UDF vs Pandas UDF vs built-in functions. What does Apache Arrow do here?
50. ★★ HM · ARP · PWC · LTM — Partitioning vs Z-Ordering vs Liquid Clustering. When do you choose which?
51. LTM · PWC — Partitioning on salary or location: good or bad? What goes wrong with a high-cardinality partition column?
52. EY — Data skipping in Delta Lake. How is it different from a traditional index?
53. NEW — Dynamic partition pruning: what is it and when does it kick in?
54. NEW — Spill to disk and GC pauses. Which settings do you tune (executor memory, memoryOverhead, cores per executor)?
55. NEW — Cluster sizing: 1 TB arrives daily. How do you pick the number of executors, cores and memory?
56. ★ AMX · ACC — Cost optimization on Spark clusters: job clusters, autoscaling, spot instances, right-sizing.
57. NEW — Read a query plan: spot Exchange, SortMergeJoin and BroadcastHashJoin. How do you find skewed tasks in the Spark UI?
58. NEW — Why is collect() or toPandas() on a big DataFrame dangerous? What do you do instead?
59. NEW — Speculative execution and straggler tasks. When does speculation help or hurt?
60. ★ DB — How would you identify and optimize an expensive query in Databricks (query profile, shuffle, skew)?

### Theory: Delta Lake, incremental loads, SCD, streaming and medallion

61. ★★ DB · PWC · ARP — How does Delta Lake provide ACID transactions? Explain the _delta_log.
62. ARP — Delta tables vs Parquet files. What do you gain and what does it cost?
63. ★★ DB · ARP — VACUUM: retention period, risks, and what breaks time travel.
64. ★ DB — OPTIMIZE and Z-ORDER. When do you run them and on which columns?
65. EY — Row-level deletes in Delta without rewriting a whole partition (deletion vectors).
66. ★ WIP · ARP · EY — A source changes a column datatype and the pipeline fails. How do you prevent and handle schema drift?
67. ★★ DB · ACC · HM · PWC · ARP — Incremental loading strategies: watermark column, Auto Loader, CDF, MERGE.
68. ★ ARP — How do you load incrementally when there is no watermark column?
69. ★★ ACC · HM · DEL — Process incremental data without creating duplicates. How do you make the load idempotent?
70. ★ DB · DEL — SCD Type 1, 2 and 3 with use cases. How do you implement Type 1 in Databricks?
71. ★ DEL · DE — How do you implement CDC in a large-scale pipeline? Explain Delta Change Data Feed.
72. ★ DE · DB concepts page — Auto Loader vs COPY INTO vs MERGE INTO vs Auto CDC. Which one for which case?
73. ★ ARP · DB — Managed vs external tables. A file exists but the external table returns no data: how do you troubleshoot?
74. ★ HM — You have 50 tables and 3 contain corrupted data. How do you fix and rerun only those 3 across Bronze, Silver and Gold?
75. ★ HM — Handle bad records and data quality issues: badRecordsPath, quarantine tables, expectations.
76. ★★ HM · DB · DE — Design a scalable Bronze → Silver → Gold pipeline. What goes in each layer?
77. ★ ARP · DE — Lakeflow Declarative Pipelines: expectations, streaming tables and materialized views.
78. ★★ EY · ARP — Checkpointing in Structured Streaming. What happens if the checkpoint directory is deleted?
79. ★ WIP — Late-arriving and out-of-order events: watermarking and windowed aggregation.
80. ★ ARP · AMX — Kafka to Structured Streaming pipeline that enriches events and handles 20 million events a day with a 2-minute dashboard refresh.
81. NEW — Structured Streaming triggers (availableNow, processingTime) and output modes (append, update, complete).
82. NEW — Stateful streaming: dropDuplicates with a watermark, and a stream-stream join.
83. NEW — Exactly-once semantics: how do checkpoints and idempotent Delta writes make it work?

### Theory: Scenarios, production, Python concepts and design

84. ★★ DEL · WIP — A source glitch sends duplicate transactions. How do you stop them reaching downstream systems?
85. ★ WIP — A trade-processing pipeline produces duplicates. How do you find and remove them?
86. ★ WIP — Design a pipeline for millions of financial transactions with high accuracy and low latency.
87. DEL — A regulatory report shows inconsistent customer balances. How do you investigate?
88. ★ ACC — The pipeline succeeds but the data is wrong. How do you debug it?
89. WIP — A downstream risk report is receiving stale data. How do you investigate?
90. WIP — A critical load fails just before market opening. How do you recover quickly and safely?
91. ★ DB · ARP · PWC — Failures, retries, monitoring and alerting for a production Databricks pipeline.
92. ★ DB · ARP — CI/CD for Databricks: Asset Bundles, environments, and testing PySpark code with pytest.
93. AMX — Multiprocessing vs multithreading and the GIL. What are decorators and where do you use them?
94. ★ ARP · DB · DE — Unity Catalog: grants a service principal needs, volumes, storage credentials and external locations.
95. ★ DEL · WIP — Secure sensitive data in a lake, and build an audit and lineage framework.
96. ★★ DEL · PWC · HM — Describe your project architecture and data volume. Which Spark challenges did you face and how did you fix them?
97. PWC — Tell me about a production failure and how you fixed it. What if the pipeline fails just before a client demo?
98. AMX — Draw an end-to-end flow: Azure, Databricks, Airflow, Snowflake and Spark.
99. ★ ARP — Real-time analytics platform with fresh dashboards and multi-year history (Lambda vs Kappa).
100. WIP — Historical archive strategy that keeps queries fast, and a dataset shared by apps with different refresh rates.
101. ARP — Python: call by value vs call by reference, a function with a missing argument, and the mutable default trap.
102. NEW (AI DE) — Feature engineering in PySpark for ML. What is point-in-time correctness and data leakage?

## Part 2 — Coding questions

### Coding: DataFrame API and core PySpark

103. ARP — Read JSON using an explicit schema.
104. ARP — Read CSV using an explicit schema, header option, delimiter and multiLine.
105. ★ PWC · LTM — Write a PySpark script to read a very large CSV file and process it efficiently.
106. ★★ NAG · DEL · LTM · PWC · ARP — Handle nulls in PySpark: filter, fillna, dropna, replace and coalesce. Handle them efficiently on a wide DataFrame.
107. DEL — Drop only the columns that contain null values (any null vs all null).
108. ★★ DEL · ARP · DE — Convert an array column into separate columns. Then explode vs explode_outer vs posexplode.
109. ★★ HM · ARP · Tiger — Given nested JSON with OrderID, CustomerData and a list of orders, convert it into a flat DataFrame.
110. ★ ARP — Flatten a nested struct into columns. Write a generic recursive function for any depth.
111. ★ ARP · Tiger — Flatten nested arrays of structs: customer → orders → items.
112. ★★ ARP · AMX · DB — Remove duplicates and keep the latest record using row_number() over a window.
113. ★ DEL — Find customers who spent more than ₹1000 at store S1 in the last month, using Customer, Store and Sales DataFrames.
114. DEL — Join two DataFrames with different schemas using generated row numbers.
115. ★ LTM · NAG — Broadcast join plus conditional aggregation: find the location with the maximum average salary.
116. NAG — From a student table, take the best 3 marks per student and average them.
117. LTM — Salary band using when/otherwise: 80K and above High, 60K to 80K Medium, else Low.
118. ★ LTM — 2nd and 3rd highest-paid employee per department using window functions.
119. LTM — Employees earning more than their department average. Window avg vs join. Which is cheaper?
120. ★★ AMX · LTM · DB — Window functions in PySpark: rank, dense_rank, lag, lead and running sum. Write them without an IDE.
121. ARP · AMX — Employees present 3 or more consecutive days, and numbers appearing 3 times in a row, in PySpark.
122. ★ ARP · DE — Group-level aggregations with agg(): multiple metrics, aliases, groupBy vs window aggregates.
123. DE · DEL — collect_list vs collect_set. Convert 3 rows into one comma-separated value (concat_ws).
124. ARP — Find the most frequently occurring word in a text column.
125. ARP — Monthly revenue, same month last year and growth percent in PySpark.
126. ARP — Remove reverse-direction duplicate flight routes using least() and greatest().
127. NEW — Pivot and unpivot in PySpark (pivot and stack).
128. ★ ARP · DB — Write a DataFrame to a managed Delta table vs an external Delta path. What is different?
129. NEW — How do you unit test a PySpark transformation? Create a small DataFrame and compare the result.

### Coding: Performance tuning

130. ★★ AMX · ARP — Salting: explain step by step and write the PySpark code for a skewed join.
131. NEW — Control the number of output files with repartition, coalesce and repartitionByRange before a write.
132. NEW — R: same skewed join, solved three ways: AQE, salting and broadcasting the small side. Compare them.

### Coding: Delta Lake, MERGE, SCD and streaming

133. ★★ DB · ARP — Time travel and RESTORE. Recover 1,000 records after 200 were deleted. Restore a table to version 0.
134. ★★ NAG · HM · ARP · LTM · DB — MERGE / upsert with Delta. Write it with the DeltaTable Python API.
135. ★ NAG — Upsert daily data using plain Spark (no Delta): find the key, split new vs updated, join, union.
136. ★★ HM · DB · ARP — Schema enforcement vs schema evolution. Write the PySpark code (mergeSchema, autoMerge).
137. ★★ NAG · DB · ARP · EY — Implement SCD Type 2 using Spark and Delta MERGE. Write the code.
138. EY — How do you implement SCD in a streaming pipeline? (foreachBatch with MERGE)
139. ★ ARP · AMX — Read from SQL Server, SAP HANA, MySQL or Snowflake with JDBC. How do you partitionColumn and numPartitions make the read parallel?

### Coding: Python, ETL frameworks and AI data engineering

140. ★ ACC · PWC — Structure a reusable, config-driven Python ETL framework (modules, logging, error handling).
141. ACC — Parallel processing in Python for ETL: ThreadPoolExecutor, multiprocessing, concurrent.futures.
142. DB · ARP — Pass parameters between notebooks and jobs: widgets, dbutils, secrets.
143. ★★ HM · EY · ACC — Mask PII for specific users (column masks, row filters, dynamic masking).
144. ★ PY · DEL · DSA — Python: are two strings anagrams, reverse a string without slicing, first non-repeating character.
145. ★ DEL · DSA · PY — Python: Two Sum with a hashmap, and find duplicates in a list.
146. PY — Python: flatten a nested list and build a basic LRU cache.
147. NEW (AI DE) — Use a Pandas UDF or mapInPandas for batch inference, such as generating embeddings from Spark.
148. NEW (AI DE) — Pipeline that chunks documents, creates embeddings and loads a vector index incrementally using Delta CDF.
149. NEW (AI DE) — Call a rate-limited external LLM API from Spark: batching, retries, mapPartitions and idempotency.

### Coding: Final mock

150. FINAL MOCK (45 minutes, no notes) — read nested JSON → flatten → keep the latest record per key → MERGE into Delta → explain every optimization you applied.

## Mind map: PySpark topics and sub-topics (last-minute recall)

| # | Topic | Sub-topics | Memory hook |
| --- | --- | --- | --- |
| 1 | Spark architecture | Driver, executor, cluster manager, DAG, job, stage, task, deploy modes, fault tolerance (lineage) | Driver plans, executors work |
| 2 | Execution model | Lazy evaluation, transformations vs actions, narrow vs wide, Catalyst, Tungsten, explain() | Nothing runs until an action |
| 3 | Partitioning and shuffle | repartition vs coalesce, shuffle partitions, partitionBy, bucketBy, shuffle causes and fixes | Shuffle is the cost, so reduce it |
| 4 | Joins | Broadcast, sort-merge, shuffle hash, hints, semi and anti joins, duplicate columns | Small side? Broadcast it |
| 5 | Skew and AQE | Skew detection, salting, skew join, AQE coalesce and join switch, Photon | One slow task means skew |
| 6 | Memory and caching | cache vs persist, storage levels, unified memory, spill, GC, OOM, broadcast variables, accumulators | Cache only what you reuse |
| 7 | DataFrame API | select, withColumn, selectExpr, groupBy, agg, pivot, unpivot, when/otherwise | Think column expressions |
| 8 | Window functions | row_number, rank, dense_rank, lag, lead, running sum, moving average, top N per group, dedupe latest | partitionBy + orderBy + function |
| 9 | Complex data | Nested JSON, struct, array, map, explode, explode_outer, posexplode, flatten recursion | Struct uses dot, array uses explode |
| 10 | Data quality | Nulls (fillna, dropna, coalesce), duplicates, bad records, badRecordsPath, expectations, quarantine | Silver layer cleans |
| 11 | UDFs | Python UDF, Pandas UDF, mapInPandas, Arrow, built-in first | Built-in beats UDF |
| 12 | File formats and IO | Parquet, CSV, JSON, Avro, ORC, read and write modes, schema inference vs explicit, JDBC parallel read | Parquet = columnar |
| 13 | Delta Lake | Transaction log, ACID, time travel, RESTORE, VACUUM, OPTIMIZE, Z-ORDER, Liquid Clustering, deletion vectors, managed vs external | Log gives ACID |
| 14 | Incremental and SCD | Watermark, Auto Loader, COPY INTO, MERGE, CDF, CDC, SCD 1/2/3, idempotency, no-watermark loads | Insert, update, expire |
| 15 | Structured Streaming | Triggers, output modes, checkpointing, watermark, late data, stateful ops, foreachBatch, exactly-once | Checkpoint = memory of the stream |
| 16 | Pipeline design | Bronze, Silver, Gold, schema drift, rerun failed tables, Lakeflow Declarative Pipelines, Lambda vs Kappa | Raw, clean, business |
| 17 | Governance and security | Unity Catalog hierarchy, grants, volumes, storage credential, external location, PII masking, lineage | Catalog, schema, table |
| 18 | Production and ops | Jobs and workflows, retries, monitoring, CI/CD, Asset Bundles, cost control, cluster sizing, Spark UI | Observe, retry, cut cost |
| 19 | Python for DE | Anagram, Two Sum, flatten list, LRU, decorators, GIL, parallelism, call by reference, reusable ETL framework | Dict and set solve most |
| 20 | AI data engineering | Embeddings pipeline, vector index, mapInPandas inference, rate-limited APIs, feature engineering, point-in-time correctness | Spark feeds the model |

### 5-minute recall before the interview

```text
SPARK
├── Architecture   → Driver, Executor, DAG, Job > Stage > Task
├── Execution      → Lazy, Transformations vs Actions, Narrow vs Wide
├── Performance    → Shuffle, Broadcast, Skew + Salting, AQE, Cache, Small files
├── DataFrame      → Nulls, Dedupe, Window, Explode, Flatten, Joins
├── Delta          → Log, ACID, Time Travel, VACUUM, OPTIMIZE, Z-ORDER, MERGE
├── Pipelines      → Incremental, SCD 2, CDC, Bronze/Silver/Gold, Schema drift
├── Streaming      → Checkpoint, Watermark, Late data, foreachBatch
└── Production     → Retries, Monitoring, CI/CD, Unity Catalog, Cost, PII
```

> Tip: If your Markdown viewer still hides numbers or indents weirdly, paste into a fenced `markdown` block or use `1\)` in raw editors, though standard `1. ` renders cleanly in almost all `.md` viewers once `[ ]` is removed.
