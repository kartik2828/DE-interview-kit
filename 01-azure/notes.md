# Azure Data Engineering Syllabus


| # | Section | Topics |
|---|---|---|
| 1 | **ADF: Architecture, Activities and Orchestration** | • Pipeline, Activity, Dataset, Linked Service<br>• Integration Runtime: Azure IR, Self-hosted IR, Azure-SSIS IR<br>• Copy Activity, Lookup, Get Metadata<br>• ForEach, Until, If Condition, Switch<br>• Schedule, Event and Tumbling Window Triggers<br>• Sequential vs Parallel Execution, Batch Count<br>• REST API Pagination and Authentication<br>• Incremental Loading, Watermark, Metadata-Driven Framework<br>• Error Handling, Monitoring, Alerts, CI/CD |
| 2 | **ADLS Gen2 and Azure Security** | • Storage Account, Container, Directory, Hierarchical Namespace<br>• RBAC vs ACL<br>• Managed Identity, Service Principal, SAS, Access Keys<br>• Azure Key Vault<br>• Private Endpoints, Firewalls, Networking<br>• Lifecycle Management, Soft Delete, Redundancy<br>• Storage Tiers and Cost Optimization |
| 3 | **Databricks Compute and Workflows** | • Control Plane vs Compute Plane<br>• All-Purpose, Job and Serverless Compute<br>• Photon Execution Engine<br>• Databricks Runtime<br>• Autoscaling, Cluster Policies, Instance Pools<br>• Notebooks, Widgets, dbutils, Secrets<br>• Lakeflow Jobs, Task Dependencies, Retry, Repair Runs<br>• Databricks SQL and SQL Warehouses<br>• Git Integration, Databricks Asset Bundles |
| 4 | **Spark Architecture and Performance** | • Driver, Executor, Cluster Manager<br>• DAG, Job, Stage, Task<br>• Lazy Evaluation<br>• Narrow vs Wide Transformations<br>• Transformations vs Actions<br>• Catalyst Optimizer, Tungsten<br>• Adaptive Query Execution (AQE)<br>• Shuffle, Shuffle Partitions<br>• Data Skew, Salting, Skew Join Optimization<br>• Broadcast Join, Sort Merge Join, Shuffle Hash Join<br>• Repartition vs Coalesce<br>• Cache vs Persist vs Checkpoint<br>• Partition Pruning, Predicate Pushdown, Data Skipping<br>• Spark UI, EXPLAIN, Execution Plans<br>• Memory Management, Spill to Disk, Serialization |
| 5 | **PySpark** | • DataFrame Creation and Schema Definition<br>• select, selectExpr, withColumn, filter<br>• groupBy, agg, pivot, explode<br>• dropDuplicates, distinct, unionByName<br>• Window Functions: row_number, rank, dense_rank, lag, lead<br>• Inner, Left, Right, Full, Cross, Left Semi, Left Anti Joins<br>• UDF vs Pandas UDF vs Built-in Functions<br>• Null Handling, Casting, String and Date Functions<br>• Array, Map, Struct and JSON Functions<br>• Reading and Writing CSV, JSON, Parquet, Delta<br>• Structured Streaming, foreachBatch, Checkpointing |
| 6 | **Databricks Ingestion and Table Creation** | • spark.read, spark.readStream<br>• read_files(), COPY INTO, Auto Loader (cloudFiles)<br>• CREATE TABLE, CTAS (CREATE TABLE AS SELECT)<br>• INSERT INTO, INSERT OVERWRITE<br>• MERGE INTO, UPDATE, DELETE<br>• Schema Inference, Schema Evolution<br>• mergeSchema, overwriteSchema<br>• rescuedDataColumn, badRecordsPath<br>• Auto Loader Checkpoints<br>• File Discovery and Notifications<br>• Duplicate File Processing<br>• COPY INTO with `force=true` |
| 7 | **Delta Lake** | • Delta Transaction Log<br>• ACID Transactions<br>• Optimistic Concurrency Control<br>• Delta MERGE (with Insert, Update and Delete)<br>• SCD Type 1 and SCD Type 2<br>• CDC vs Delta Change Data Feed<br>• Time Travel, RESTORE, DESCRIBE HISTORY<br>• OPTIMIZE, Z-ORDER, Liquid Clustering<br>• VACUUM<br>• Auto Compaction, Optimized Writes<br>• Schema Enforcement vs Schema Evolution<br>• Deletion Vectors<br>• Delta Table Constraints<br>• Managed vs External Delta Tables<br>• Concurrent Writes and Isolation Levels |
| 8 | **Incremental Loading and CDC** | • Full Load vs Incremental Load<br>• Watermark-Based Loading<br>• Timestamp-Based Loading<br>• ID-Based Loading<br>• Hash-Based Change Detection<br>• File-Based Incremental Loading<br>• Auto Loader, Lakeflow Connect<br>• Delta CDF<br>• SQL Server CDC and Change Tracking<br>• Delta MERGE<br>• SCD Type 1 and Type 2<br>• Audit Tables, Idempotency<br>• Late-Arriving Records<br>• Backfill and Reprocessing<br>• Hard Deletes vs Soft Deletes |
| 9 | **Unity Catalog** | • Metastore, Catalog, Schema, Table<br>• Managed vs External Tables<br>• Storage Credential, External Location<br>• Azure Access Connector<br>• Managed vs External Volumes<br>• Grants and Permissions<br>• Row Filters, Column Masks, Dynamic Views<br>• Data Lineage, Audit Logs<br>• Workspace Bindings, Delta Sharing |
| 10 | **Lakeflow and Declarative Pipelines** | • Lakeflow Jobs, Lakeflow Connect<br>• Lakeflow Spark Declarative Pipelines<br>• Streaming Tables, Materialized Views<br>• Expectations: Warn, Drop, Fail<br>• AUTO CDC, AUTO CDC FROM SNAPSHOT<br>• Pipeline Refresh and Monitoring<br>• Bronze, Silver, Gold Architecture |
| 11 | **Microsoft Fabric** | • OneLake, Lakehouse, Warehouse<br>• Data Factory Pipelines, Dataflow Gen2<br>• Notebooks, Spark Runtime<br>• SQL Analytics Endpoint<br>• Semantic Models, Direct Lake<br>• Shortcuts, Mirroring<br>• Eventstream, Eventhouse, KQL Database<br>• Real-Time Intelligence, Activator<br>• Capacity, Monitoring, Security<br>• Git Integration, Deployment Pipelines |
| 12 | **SQL Server and Data Warehousing** | • All SQL Joins<br>• CTE, Recursive CTE, Subqueries<br>• Window Functions<br>• Aggregations, GROUP BY, HAVING<br>• CASE, EXISTS, IN, UNION<br>• Stored Procedures, Views, Temporary Tables<br>• MERGE, Transactions, Isolation Levels<br>• Indexes, Execution Plans, Query Optimization<br>• SQL Server CDC and Change Tracking<br>• Fact Tables, Dimension Tables<br>• Star Schema, Snowflake Schema<br>• Surrogate Keys<br>• SCD Type 0, 1, 2, 3 |
| 13 | **Production and Architecture** | • ETL vs ELT<br>• Batch vs Streaming<br>• Medallion Architecture<br>• Data Quality and Quarantine<br>• Pipeline Failure Recovery<br>• Retry, Alerts, Logging<br>• Data Reconciliation<br>• CI/CD, Azure DevOps<br>• Unit and Integration Testing<br>• Disaster Recovery, RPO, RTO<br>• Performance and Cost Optimization |

---

## Important Key Comparisons (Section 6)

| Comparison |
|---|
| CTAS vs COPY INTO |
| COPY INTO vs Auto Loader |
| `read_files()` vs Auto Loader |
| `spark.read` vs `spark.readStream` |
| `mergeSchema` vs `overwriteSchema` |
| File Incremental Loading vs Row-Level Incremental Loading |

---

## Concept vs Primary Purpose

| Concept | Primary Purpose |
|---|---|
| **Salting** | Mitigate data skew |
| **AQE** | Adapt Spark execution plans at runtime |
| **Photon** | Accelerate supported Databricks workloads |
| **IR** | Provide ADF activity execution and connectivity infrastructure |
| **CTAS** | Create and populate a table from a query |
| **COPY INTO** | Load files into a Delta table |
| **Auto Loader** | Incrementally discover and ingest files |
| **Delta MERGE** | Apply matched and unmatched row-level changes |
| **SCD Type 2** | Preserve historical versions of dimension records |
| **Delta CDF** | Track row-level changes in a Delta table |

---
---
