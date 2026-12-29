## Day 1: Spark architecture, core concepts and partitioning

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

## Day 2: DataFrame API and coding questions

31. ★ ACC · ARP — Schema inference vs a predefined schema (StructType) in PySpark. Which is better in production and why?
32. ARP — Read JSON using an explicit schema.
33. ARP — Read CSV using an explicit schema, header option, delimiter and multiLine.
34. ★ PWC · LTM — Write a PySpark script to read a very large CSV file and process it efficiently.
35. ★★ NAG · DEL · LTM · PWC · ARP — Handle nulls in PySpark: filter, fillna, dropna, replace and coalesce. Handle them efficiently on a wide DataFrame.
36. DEL — Drop only the columns that contain null values (any null vs all null).
37. ★★ DEL · ARP · DE — Convert an array column into separate columns. Then explode vs explode_outer vs posexplode.
38. ★★ HM · ARP · Tiger — Given nested JSON with OrderID, CustomerData and a list of orders, convert it into a flat DataFrame.
39. ★ ARP — Flatten a nested struct into columns. Write a generic recursive function for any depth.
40. ★ ARP · Tiger — Flatten nested arrays of structs: customer → orders → items.
41. ★★ ARP · AMX · DB — Remove duplicates and keep the latest record using row_number() over a window.
42. ★ DEL — Find customers who spent more than ₹1000 at store S1 in the last month, using Customer, Store and Sales DataFrames.
43. DEL — Join two DataFrames with different schemas using generated row numbers.
44. ★ LTM · NAG — Broadcast join plus conditional aggregation: find the location with the maximum average salary.
45. NAG — From a student table, take the best 3 marks per student and average them.
46. LTM — Salary band using when/otherwise: 80K and above High, 60K to 80K Medium, else Low.
47. ★ LTM — 2nd and 3rd highest-paid employee per department using window functions.
48. LTM — Employees earning more than their department average. Window avg vs join. Which is cheaper?
49. ★★ AMX · LTM · DB — Window functions in PySpark: rank, dense_rank, lag, lead and running sum. Write them without an IDE.
50. ARP · AMX — Employees present 3 or more consecutive days, and numbers appearing 3 times in a row, in PySpark.
51. ★ ARP · DE — Group-level aggregations with agg(): multiple metrics, aliases, groupBy vs window aggregates.
52. DE · DEL — collect_list vs collect_set. Convert 3 rows into one comma-separated value (concat_ws).
53. DE — withColumn vs select vs selectExpr. Why is chaining many withColumn calls slow?
54. ARP — Find the most frequently occurring word in a text column.
55. ARP — Monthly revenue, same month last year and growth percent in PySpark.
56. ARP — Remove reverse-direction duplicate flight routes using least() and greatest().
57. NEW — Pivot and unpivot in PySpark (pivot and stack).
58. NEW — All join types in PySpark, including left_semi and left_anti. How do you avoid duplicate column names after a join?
59. ★ ARP · DB — Write a DataFrame to a managed Delta table vs an external Delta path. What is different?
60. NEW — How do you unit test a PySpark transformation? Create a small DataFrame and compare the result.

## Day 3: Performance tuning and troubleshooting

61. ★★ DB · DEL · AMX · EY · LTM — How would you troubleshoot a slow Spark job? Give a step-by-step approach.
62. ★ DEL — A monthly load that takes 2 hours suddenly takes 8 hours. How do you find the bottleneck?
63. ★★ NAG · DB · ACC — Shuffle: what is it, why does it happen and what are the techniques to reduce it?
64. ★★ DB · NAG · AMX · ARP · LTM · EY — Broadcast join: when to use it, what is the threshold, and when should you avoid it?
65. ★ AMX · ARP — Broadcast join vs sort-merge join vs shuffle hash join. How does Spark choose?
66. EY — What is the impact of broadcast hints on worker memory?
67. ★★ DB · LTM · AMX · ARP · EY — What is data skew? How do you detect it and fix it?
68. ★★ AMX · ARP — Salting: explain step by step and write the PySpark code for a skewed join.
69. ★ EY · LTM — Skew join optimization in Spark 3.x. How do you handle it manually if AQE is disabled?
70. ★★ NAG · LTM · ARP — AQE: coalescing partitions, switching join strategy, skew join. Show it with a real example.
71. NAG — Predicate pushdown and column pruning. Show it with explain().
72. ARP — Photon vs AQE. How are they different?
73. AMX — Bloom filters in Spark: what problem do they solve?
74. ★★ EY · LTM · ARP — Small file problem. How do auto compaction and OPTIMIZE solve it?
75. ★ ACC · AMX — A Databricks job is running out of memory. Driver OOM vs executor OOM: how do you troubleshoot each?
76. ★ EY · DE — How do you use UDFs efficiently? Why are vectorized (Pandas) UDFs preferred?
77. DE — UDF vs Pandas UDF vs built-in functions. What does Apache Arrow do here?
78. ★★ HM · ARP · PWC · LTM — Partitioning vs Z-Ordering vs Liquid Clustering. When do you choose which?
79. LTM · PWC — Partitioning on salary or location: good or bad? What goes wrong with a high-cardinality partition column?
80. EY — Data skipping in Delta Lake. How is it different from a traditional index?
81. NEW — Dynamic partition pruning: what is it and when does it kick in?
82. NEW — Spill to disk and GC pauses. Which settings do you tune (executor memory, memoryOverhead, cores per executor)?
83. NEW — Cluster sizing: 1 TB arrives daily. How do you pick the number of executors, cores and memory?
84. ★ AMX · ACC — Cost optimization on Spark clusters: job clusters, autoscaling, spot instances, right-sizing.
85. NEW — Read a query plan: spot Exchange, SortMergeJoin and BroadcastHashJoin. How do you find skewed tasks in the Spark UI?
86. NEW — Control the number of output files with repartition, coalesce and repartitionByRange before a write.
87. NEW — Why is collect() or toPandas() on a big DataFrame dangerous? What do you do instead?
88. NEW — Speculative execution and straggler tasks. When does speculation help or hurt?
89. ★ DB — How would you identify and optimize an expensive query in Databricks (query profile, shuffle, skew)?
90. NEW — R: same skewed join, solved three ways: AQE, salting and broadcasting the small side. Compare them.

## Day 4: Delta Lake, incremental loads, SCD, streaming and medallion

91. ★★ DB · PWC · ARP — How does Delta Lake provide ACID transactions? Explain the _delta_log.
92. ARP — Delta tables vs Parquet files. What do you gain and what does it cost?
93. ★★ DB · ARP — Time travel and RESTORE. Recover 1,000 records after 200 were deleted. Restore a table to version 0.
94. ★★ DB · ARP — VACUUM: retention period, risks, and what breaks time travel.
95. ★ DB — OPTIMIZE and Z-ORDER. When do you run them and on which columns?
96. ★★ NAG · HM · ARP · LTM · DB — MERGE / upsert with Delta. Write it with the DeltaTable Python API.
97. ★ NAG — Upsert daily data using plain Spark (no Delta): find the key, split new vs updated, join, union.
98. EY — Row-level deletes in Delta without rewriting a whole partition (deletion vectors).
99. ★★ HM · DB · ARP — Schema enforcement vs schema evolution. Write the PySpark code (mergeSchema, autoMerge).
100. ★ WIP · ARP · EY — A source changes a column datatype and the pipeline fails. How do you prevent and handle schema drift?
101. ★★ DB · ACC · HM · PWC · ARP — Incremental loading strategies: watermark column, Auto Loader, CDF, MERGE.
102. ★ ARP — How do you load incrementally when there is no watermark column?
103. ★★ ACC · HM · DEL — Process incremental data without creating duplicates. How do you make the load idempotent?
104. ★★ NAG · DB · ARP · EY — Implement SCD Type 2 using Spark and Delta MERGE. Write the code.
105. ★ DB · DEL — SCD Type 1, 2 and 3 with use cases. How do you implement Type 1 in Databricks?
106. ★ DEL · DE — How do you implement CDC in a large-scale pipeline? Explain Delta Change Data Feed.
107. ★ DE · DB concepts page — Auto Loader vs COPY INTO vs MERGE INTO vs Auto CDC. Which one for which case?
108. ★ ARP · DB — Managed vs external tables. A file exists but the external table returns no data: how do you troubleshoot?
109. ★ HM — You have 50 tables and 3 contain corrupted data. How do you fix and rerun only those 3 across Bronze, Silver and Gold?
110. ★ HM — Handle bad records and data quality issues: badRecordsPath, quarantine tables, expectations.
111. ★★ HM · DB · DE — Design a scalable Bronze → Silver → Gold pipeline. What goes in each layer?
112. ★ ARP · DE — Lakeflow Declarative Pipelines: expectations, streaming tables and materialized views.
113. ★★ EY · ARP — Checkpointing in Structured Streaming. What happens if the checkpoint directory is deleted?
114. ★ WIP — Late-arriving and out-of-order events: watermarking and windowed aggregation.
115. ★ ARP · AMX — Kafka to Structured Streaming pipeline that enriches events and handles 20 million events a day with a 2-minute dashboard refresh.
116. EY — How do you implement SCD in a streaming pipeline? (foreachBatch with MERGE)
117. NEW — Structured Streaming triggers (availableNow, processingTime) and output modes (append, update, complete).
118. NEW — Stateful streaming: dropDuplicates with a watermark, and a stream-stream join.
119. NEW — Exactly-once semantics: how do checkpoints and idempotent Delta writes make it work?
120. ★ ARP · AMX — Read from SQL Server, SAP HANA, MySQL or Snowflake with JDBC. How do partitionColumn and numPartitions make the read parallel?

## Day 5: Scenarios, production, Python, AI data engineering and mock

121. ★★ DEL · WIP — A source glitch sends duplicate transactions. How do you stop them reaching downstream systems?
122. ★ WIP — A trade-processing pipeline produces duplicates. How do you find and remove them?
123. ★ WIP — Design a pipeline for millions of financial transactions with high accuracy and low latency.
124. DEL — A regulatory report shows inconsistent customer balances. How do you investigate?
125. ★ ACC — The pipeline succeeds but the data is wrong. How do you debug it?
126. WIP — A downstream risk report is receiving stale data. How do you investigate?
127. WIP — A critical load fails just before market opening. How do you recover quickly and safely?
128. ★ DB · ARP · PWC — Failures, retries, monitoring and alerting for a production Databricks pipeline.
129. ★ DB · ARP — CI/CD for Databricks: Asset Bundles, environments, and testing PySpark code with pytest.
130. ★ ACC · PWC — Structure a reusable, config-driven Python ETL framework (modules, logging, error handling).
131. ACC — Parallel processing in Python for ETL: ThreadPoolExecutor, multiprocessing, concurrent.futures.
132. AMX — Multiprocessing vs multithreading and the GIL. What are decorators and where do you use them?
133. DB · ARP — Pass parameters between notebooks and jobs: widgets, dbutils, secrets.
134. ★★ HM · EY · ACC — Mask PII for specific users (column masks, row filters, dynamic masking).
135. ★ ARP · DB · DE — Unity Catalog: grants a service principal needs, volumes, storage credentials and external locations.
136. ★ DEL · WIP — Secure sensitive data in a lake, and build an audit and lineage framework.
137. ★★ DEL · PWC · HM — Describe your project architecture and data volume. Which Spark challenges did you face and how did you fix them?
138. PWC — Tell me about a production failure and how you fixed it. What if the pipeline fails just before a client demo?
139. AMX — Draw an end-to-end flow: Azure, Databricks, Airflow, Snowflake and Spark.
140. ★ ARP — Real-time analytics platform with fresh dashboards and multi-year history (Lambda vs Kappa).
141. WIP — Historical archive strategy that keeps queries fast, and a dataset shared by apps with different refresh rates.
142. ★ PY · DEL · DSA — Python: are two strings anagrams, reverse a string without slicing, first non-repeating character.
143. ★ DEL · DSA · PY — Python: Two Sum with a hashmap, and find duplicates in a list.
144. PY — Python: flatten a nested list and build a basic LRU cache.
145. ARP — Python: call by value vs call by reference, a function with a missing argument, and the mutable default trap.
146. NEW (AI DE) — Use a Pandas UDF or mapInPandas for batch inference, such as generating embeddings from Spark.
147. NEW (AI DE) — Pipeline that chunks documents, creates embeddings and loads a vector index incrementally using Delta CDF.
148. NEW (AI DE) — Feature engineering in PySpark for ML. What is point-in-time correctness and data leakage?
149. NEW (AI DE) — Call a rate-limited external LLM API from Spark: batching, retries, mapPartitions and idempotency.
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
