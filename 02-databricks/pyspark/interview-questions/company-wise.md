---

## Day 1: Spark architecture, core concepts and partitioning

- [ ]  ★★ [DB · DE · ARP] Explain Spark architecture: driver, executors, cluster manager, DAG, stages and tasks. What happens step by step when you submit a job?
- [ ]  ★ [DB · ARP] What is lazy evaluation? When is a transformation actually executed?
- [ ]  ★ [DB] Transformations vs actions. Give five examples of each.
- [ ]  ★★ [DB · ARP · Coforge] Narrow vs wide transformations. Which ones cause a shuffle?
- [ ]  ★ [ARP-Axis · ARP] Job vs stage vs task. How does Spark decide stage boundaries?
- [ ]  ★ [AMX] SparkContext vs SparkSession. Why was SparkSession introduced?
- [ ]  [DEL] Difference between MapReduce and Spark programming.
- [ ]  [DEL] Difference between head(), take(), first(), limit() and collect().
- [ ]  NEW RDD vs DataFrame vs Dataset. Why does PySpark have no typed Dataset API?
- [ ]  NEW What is the Catalyst optimizer? Explain logical, optimized and physical plans using explain(True).
- [ ]  NEW What is Tungsten, and what is whole-stage code generation?
- [ ]  [DEL] Read modes (PERMISSIVE, DROPMALFORMED, FAILFAST) and write modes (append, overwrite, ignore, errorifexists).
- [ ]  ★★ [DEL · ACC · EY] What is checkpointing in Spark? Checkpoint vs cache, and when would you use each?
- [ ]  [DEL] What is a serializer in Spark? Java vs Kryo.
- [ ]  ★★ [NAG] reduceByKey vs groupByKey. Which is more performant and why?
- [ ]  ★★ [DB · LTM · AMX · ARP] repartition() vs coalesce(). Use cases, and why coalesce avoids a full shuffle.
- [ ]  ★★ [DB · ARP · LTM] What is partitioning in Spark? How are partitions decided on a file read and after a shuffle (spark.sql.shuffle.partitions)?
- [ ]  ★ [ARP] partitionBy vs bucketBy while writing. When does each help?
- [ ]  ★★ [DB · NAG · ACC] What causes a shuffle, and why is it expensive?
- [ ]  ★★ [DB · LTM · EY · ARP] cache() vs persist(). Default storage levels, and when you should not cache.
- [ ]  [ARP] Spark storage levels: MEMORY_ONLY, MEMORY_AND_DISK, DISK_ONLY, serialized levels. How do you choose?
- [ ]  ★ [AMX] Spark memory management: heap, unified memory (execution vs storage), off-heap and garbage collection.
- [ ]  NEW Broadcast variables vs accumulators. What are they and when do you use them?
- [ ]  NEW How does Spark achieve fault tolerance? Lineage, recomputation and task retry.
- [ ]  NEW Client vs cluster deploy mode. Where does the driver run and why does it matter?
- [ ]  NEW spark-submit and cluster config: executor memory, cores, instances and dynamic allocation.
- [ ]  ★ [ARP · PWC] Parquet vs CSV vs JSON vs Avro vs ORC. Why is Parquet the default for analytics?
- [ ]  [ARP] Parquet internals: dictionary encoding, run-length encoding, row groups and column pruning.
- [ ]  [DB] What is Databricks Runtime (DBR) and why does the runtime version matter? All-purpose vs job cluster.
- [ ]  NEW How do you read the Spark UI? Which tabs do you check first (Jobs, Stages, SQL, Storage, Executors)?

---

## Day 2: DataFrame API and coding questions

- [ ]  ★ [ACC · ARP] Schema inference vs a predefined schema (StructType) in PySpark. Which is better in production and why?
- [ ]  [ARP] Read JSON using an explicit schema.
- [ ]  [ARP] Read CSV using an explicit schema, header option, delimiter and multiLine.
- [ ]  ★ [PWC · LTM] Write a PySpark script to read a very large CSV file and process it efficiently.
- [ ]  ★★ [NAG · DEL · LTM · PWC · ARP] Handle nulls in PySpark: filter, fillna, dropna, replace and coalesce. Handle them efficiently on a wide DataFrame.
- [ ]  [DEL] Drop only the columns that contain null values (any null vs all null).
- [ ]  ★★ [DEL · ARP · DE] Convert an array column into separate columns. Then explode vs explode_outer vs posexplode.
- [ ]  ★★ [HM · ARP · Tiger] Given nested JSON with OrderID, CustomerData and a list of orders, convert it into a flat DataFrame.
- [ ]  ★ [ARP] Flatten a nested struct into columns. Write a generic recursive function for any depth.
- [ ]  ★ [ARP · Tiger] Flatten nested arrays of structs: customer → orders → items.
- [ ]  ★★ [ARP · AMX · DB] Remove duplicates and keep the latest record using row_number() over a window.
- [ ]  ★ [DEL] Find customers who spent more than ₹1000 at store S1 in the last month, using Customer, Store and Sales DataFrames.
- [ ]  [DEL] Join two DataFrames with different schemas using generated row numbers.
- [ ]  ★ [LTM · NAG] Broadcast join plus conditional aggregation: find the location with the maximum average salary.
- [ ]  [NAG] From a student table, take the best 3 marks per student and average them.
- [ ]  [LTM] Salary band using when/otherwise: 80K and above High, 60K to 80K Medium, else Low.
- [ ]  ★ [LTM] 2nd and 3rd highest-paid employee per department using window functions.
- [ ]  [LTM] Employees earning more than their department average. Window avg vs join. Which is cheaper?
- [ ]  ★★ [AMX · LTM · DB] Window functions in PySpark: rank, dense_rank, lag, lead and running sum. Write them without an IDE.
- [ ]  [ARP · AMX] Employees present 3 or more consecutive days, and numbers appearing 3 times in a row, in PySpark.
- [ ]  ★ [ARP · DE] Group-level aggregations with agg(): multiple metrics, aliases, groupBy vs window aggregates.
- [ ]  [DE · DEL] collect_list vs collect_set. Convert 3 rows into one comma-separated value (concat_ws).
- [ ]  [DE] withColumn vs select vs selectExpr. Why is chaining many withColumn calls slow?
- [ ]  [ARP] Find the most frequently occurring word in a text column.
- [ ]  [ARP] Monthly revenue, same month last year and growth percent in PySpark.
- [ ]  [ARP] Remove reverse-direction duplicate flight routes using least() and greatest().
- [ ]  NEW Pivot and unpivot in PySpark (pivot and stack).
- [ ]  NEW All join types in PySpark, including left_semi and left_anti. How do you avoid duplicate column names after a join?
- [ ]  ★ [ARP · DB] Write a DataFrame to a managed Delta table vs an external Delta path. What is different?
- [ ]  NEW How do you unit test a PySpark transformation? Create a small DataFrame and compare the result.

---

## Day 3: Performance tuning and troubleshooting

- [ ]  ★★ [DB · DEL · AMX · EY · LTM] How would you troubleshoot a slow Spark job? Give a step-by-step approach.
- [ ]  ★ [DEL] A monthly load that takes 2 hours suddenly takes 8 hours. How do you find the bottleneck?
- [ ]  ★★ [NAG · DB · ACC] Shuffle: what is it, why does it happen and what are the techniques to reduce it?
- [ ]  ★★ [DB · NAG · AMX · ARP · LTM · EY] Broadcast join: when to use it, what is the threshold, and when should you avoid it?
- [ ]  ★ [AMX · ARP] Broadcast join vs sort-merge join vs shuffle hash join. How does Spark choose?
- [ ]  [EY] What is the impact of broadcast hints on worker memory?
- [ ]  ★★ [DB · LTM · AMX · ARP · EY] What is data skew? How do you detect it and fix it?
- [ ]  ★★ [AMX · ARP] Salting: explain step by step and write the PySpark code for a skewed join.
- [ ]  ★ [EY · LTM] Skew join optimization in Spark 3.x. How do you handle it manually if AQE is disabled?
- [ ]  ★★ [NAG · LTM · ARP] AQE: coalescing partitions, switching join strategy, skew join. Show it with a real example.
- [ ]  [NAG] Predicate pushdown and column pruning. Show it with explain().
- [ ]  [ARP] Photon vs AQE. How are they different?
- [ ]  [AMX] Bloom filters in Spark: what problem do they solve?
- [ ]  ★★ [EY · LTM · ARP] Small file problem. How do auto compaction and OPTIMIZE solve it?
- [ ]  ★ [ACC · AMX] A Databricks job is running out of memory. Driver OOM vs executor OOM: how do you troubleshoot each?
- [ ]  ★ [EY · DE] How do you use UDFs efficiently? Why are vectorized (Pandas) UDFs preferred?
- [ ]  [DE] UDF vs Pandas UDF vs built-in functions. What does Apache Arrow do here?
- [ ]  ★★ [HM · ARP · PWC · LTM] Partitioning vs Z-Ordering vs Liquid Clustering. When do you choose which?
- [ ]  [LTM · PWC] Partitioning on salary or location: good or bad? What goes wrong with a high-cardinality partition column?
- [ ]  [EY] Data skipping in Delta Lake. How is it different from a traditional index?
- [ ]  NEW Dynamic partition pruning: what is it and when does it kick in?
- [ ]  NEW Spill to disk and GC pauses. Which settings do you tune (executor memory, memoryOverhead, cores per executor)?
- [ ]  NEW Cluster sizing: 1 TB arrives daily. How do you pick the number of executors, cores and memory?
- [ ]  ★ [AMX · ACC] Cost optimization on Spark clusters: job clusters, autoscaling, spot instances, right-sizing.
- [ ]  NEW Read a query plan: spot Exchange, SortMergeJoin and BroadcastHashJoin. How do you find skewed tasks in the Spark UI?
- [ ]  NEW Control the number of output files with repartition, coalesce and repartitionByRange before a write.
- [ ]  NEW Why is collect() or toPandas() on a big DataFrame dangerous? What do you do instead?
- [ ]  NEW Speculative execution and straggler tasks. When does speculation help or hurt?
- [ ]  ★ [DB] How would you identify and optimize an expensive query in Databricks (query profile, shuffle, skew)?
- [ ]  NEW R: same skewed join, solved three ways: AQE, salting and broadcasting the small side. Compare them.

---

## Day 4: Delta Lake, incremental loads, SCD, streaming and medallion

- [ ]  ★★ [DB · PWC · ARP] How does Delta Lake provide ACID transactions? Explain the _delta_log.
- [ ]  [ARP] Delta tables vs Parquet files. What do you gain and what does it cost?
- [ ]  ★★ [DB · ARP] Time travel and RESTORE. Recover 1,000 records after 200 were deleted. Restore a table to version 0.
- [ ]  ★★ [DB · ARP] VACUUM: retention period, risks, and what breaks time travel.
- [ ]  ★ [DB] OPTIMIZE and Z-ORDER. When do you run them and on which columns?
- [ ]  ★★ [NAG · HM · ARP · LTM · DB] MERGE / upsert with Delta. Write it with the DeltaTable Python API.
- [ ]  ★ [NAG] Upsert daily data using plain Spark (no Delta): find the key, split new vs updated, join, union.
- [ ]  [EY] Row-level deletes in Delta without rewriting a whole partition (deletion vectors).
- [ ]  ★★ [HM · DB · ARP] Schema enforcement vs schema evolution. Write the PySpark code (mergeSchema, autoMerge).
- [ ]  ★ [WIP · ARP · EY] A source changes a column datatype and the pipeline fails. How do you prevent and handle schema drift?
- [ ]  ★★ [DB · ACC · HM · PWC · ARP] Incremental loading strategies: watermark column, Auto Loader, CDF, MERGE.
- [ ]  ★ [ARP] How do you load incrementally when there is no watermark column?
- [ ]  ★★ [ACC · HM · DEL] Process incremental data without creating duplicates. How do you make the load idempotent?
- [ ]  ★★ [NAG · DB · ARP · EY] Implement SCD Type 2 using Spark and Delta MERGE. Write the code.
- [ ]  ★ [DB · DEL] SCD Type 1, 2 and 3 with use cases. How do you implement Type 1 in Databricks?
- [ ]  ★ [DEL · DE] How do you implement CDC in a large-scale pipeline? Explain Delta Change Data Feed.
- [ ]  ★ [DE · DB concepts page] Auto Loader vs COPY INTO vs MERGE INTO vs Auto CDC. Which one for which case?
- [ ]  ★ [ARP · DB] Managed vs external tables. A file exists but the external table returns no data: how do you troubleshoot?
- [ ]  ★ [HM] You have 50 tables and 3 contain corrupted data. How do you fix and rerun only those 3 across Bronze, Silver and Gold?
- [ ]  ★ [HM] Handle bad records and data quality issues: badRecordsPath, quarantine tables, expectations.
- [ ]  ★★ [HM · DB · DE] Design a scalable Bronze → Silver → Gold pipeline. What goes in each layer?
- [ ]  ★ [ARP · DE] Lakeflow Declarative Pipelines: expectations, streaming tables and materialized views.
- [ ]  ★★ [EY · ARP] Checkpointing in Structured Streaming. What happens if the checkpoint directory is deleted?
- [ ]  ★ [WIP] Late-arriving and out-of-order events: watermarking and windowed aggregation.
- [ ]  ★ [ARP · AMX] Kafka to Structured Streaming pipeline that enriches events and handles 20 million events a day with a 2-minute dashboard refresh.
- [ ]  [EY] How do you implement SCD in a streaming pipeline? (foreachBatch with MERGE)
- [ ]  NEW Structured Streaming triggers (availableNow, processingTime) and output modes (append, update, complete).
- [ ]  NEW Stateful streaming: dropDuplicates with a watermark, and a stream-stream join.
- [ ]  NEW Exactly-once semantics: how do checkpoints and idempotent Delta writes make it work?
- [ ]  ★ [ARP · AMX] Read from SQL Server, SAP HANA, MySQL or Snowflake with JDBC. How do partitionColumn and numPartitions make the read parallel?

---

## Day 5: Scenarios, production, Python, AI data engineering and mock

- [ ]  ★★ [DEL · WIP] A source glitch sends duplicate transactions. How do you stop them reaching downstream systems?
- [ ]  ★ [WIP] A trade-processing pipeline produces duplicates. How do you find and remove them?
- [ ]  ★ [WIP] Design a pipeline for millions of financial transactions with high accuracy and low latency.
- [ ]  [DEL] A regulatory report shows inconsistent customer balances. How do you investigate?
- [ ]  ★ [ACC] The pipeline succeeds but the data is wrong. How do you debug it?
- [ ]  [WIP] A downstream risk report is receiving stale data. How do you investigate?
- [ ]  [WIP] A critical load fails just before market opening. How do you recover quickly and safely?
- [ ]  ★ [DB · ARP · PWC] Failures, retries, monitoring and alerting for a production Databricks pipeline.
- [ ]  ★ [DB · ARP] CI/CD for Databricks: Asset Bundles, environments, and testing PySpark code with pytest.
- [ ]  ★ [ACC · PWC] Structure a reusable, config-driven Python ETL framework (modules, logging, error handling).
- [ ]  [ACC] Parallel processing in Python for ETL: ThreadPoolExecutor, multiprocessing, concurrent.futures.
- [ ]  [AMX] Multiprocessing vs multithreading and the GIL. What are decorators and where do you use them?
- [ ]  [DB · ARP] Pass parameters between notebooks and jobs: widgets, dbutils, secrets.
- [ ]  ★★ [HM · EY · ACC] Mask PII for specific users (column masks, row filters, dynamic masking).
- [ ]  ★ [ARP · DB · DE] Unity Catalog: grants a service principal needs, volumes, storage credentials and external locations.
- [ ]  ★ [DEL · WIP] Secure sensitive data in a lake, and build an audit and lineage framework.
- [ ]  ★★ [DEL · PWC · HM] Describe your project architecture and data volume. Which Spark challenges did you face and how did you fix them?
- [ ]  [PWC] Tell me about a production failure and how you fixed it. What if the pipeline fails just before a client demo?
- [ ]  [AMX] Draw an end-to-end flow: Azure, Databricks, Airflow, Snowflake and Spark.
- [ ]  ★ [ARP] Real-time analytics platform with fresh dashboards and multi-year history (Lambda vs Kappa).
- [ ]  [WIP] Historical archive strategy that keeps queries fast, and a dataset shared by apps with different refresh rates.
- [ ]  ★ [PY · DEL · DSA] Python: are two strings anagrams, reverse a string without slicing, first non-repeating character.
- [ ]  ★ [DEL · DSA · PY] Python: Two Sum with a hashmap, and find duplicates in a list.
- [ ]  [PY] Python: flatten a nested list and build a basic LRU cache.
- [ ]  [ARP] Python: call by value vs call by reference, a function with a missing argument, and the mutable default trap.
- [ ]  NEW (AI DE) Use a Pandas UDF or mapInPandas for batch inference, such as generating embeddings from Spark.
- [ ]  NEW (AI DE) Pipeline that chunks documents, creates embeddings and loads a vector index incrementally using Delta CDF.
- [ ]  NEW (AI DE) Feature engineering in PySpark for ML. What is point-in-time correctness and data leakage?
- [ ]  NEW (AI DE) Call a rate-limited external LLM API from Spark: batching, retries, mapPartitions and idempotency.
- [ ]  FINAL MOCK (45 minutes, no notes): read nested JSON → flatten → keep the latest record per key → MERGE into Delta → explain every optimization you applied.

---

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

```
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

---
