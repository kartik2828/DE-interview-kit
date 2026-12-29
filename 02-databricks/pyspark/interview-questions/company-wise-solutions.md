# PySpark interview SOLUTIONS — company-wise

Companion notes to `company-wise.md` — every one of the 150 questions restated in full, followed by a complete, interview-ready answer written the way you should actually speak it. ★ = frequently asked; the company tags show where that question was asked.

How to use these notes: read the question, deliver the answer out loud in your own words, then check yourself against the text. Each answer follows the pattern interviewers want to hear — a crisp definition first, then the details, then an example or a trade-off. The **Hook** line at the end of each answer is the one sentence to remember if your mind goes blank.

The diagrams are ASCII art you can redraw on a whiteboard — offering to draw the architecture or the SCD2 pattern during an interview is a strong signal.

## Part 1 — Theory solutions

### Spark architecture, core concepts and partitioning (Q1–30)

#### Q1 · Spark architecture (★★ DB · DE · ARP)

**Q.** Explain Spark architecture: driver, executors, cluster manager, DAG, stages and tasks. What happens step by step when you submit a job?

**A.** Spark follows a master–worker architecture. The **driver** is the process that runs your program; it creates the **SparkSession**, the single entry point to a Spark application, and it does all the “brain” work — it turns your transformations into a logical plan, has Catalyst optimize it, and converts the result into a **DAG** — a directed acyclic graph of operations. The **cluster manager** — YARN, Kubernetes, standalone or the Databricks manager — is the resource broker between the driver and the machines. The **executors** are JVM worker processes launched on the cluster: each runs tasks in parallel, stores cached blocks locally, and reports progress back to the driver.

```text
            YOUR CODE → SparkSession
                     │  (lazy logical plan)
              ┌──────▼───────┐        tasks         ┌─────────────┐
              │    DRIVER    │ ────────────────────►│  EXECUTOR 1 │
              │ DAGScheduler │                      ├─────────────┤
              │ TaskScheduler│ ────────────────────►│  EXECUTOR 2 │
              └──────▲───────┘                      ├─────────────┤
                     │ containers                   │  EXECUTOR n │
              ┌──────┴───────┐                      └─────────────┘
              │   CLUSTER    │   YARN / Kubernetes / standalone / Databricks
              │   MANAGER    │
              └──────────────┘
```

When you submit a job, the sequence is this. First, your transformations only build the logical plan — nothing executes, because Spark is lazy. When the first **action** fires (a count, a write, a collect), Catalyst optimizes the whole plan and produces a physical plan. The **DAGScheduler** then splits the DAG into **stages** at every shuffle boundary, and each stage into **tasks** — one task per partition, all running the same code. The TaskScheduler ships those tasks to the executors, which run them in parallel and return results to the driver. If a task fails, Spark retries it and recomputes the lost partition from lineage.

**Hook.** The driver plans, the executors work; an action starts everything.

#### Q2 · Lazy evaluation (★ DB · ARP)

**Q.** What is lazy evaluation? When is a transformation actually executed?

**A.** Lazy evaluation means transformations do not compute anything at the moment you write them. Each transformation — a filter, a select, a join — is only recorded in a logical plan; Spark builds the recipe but does not start cooking. The transformation is actually executed when an **action** is called: `count()`, `collect()`, `show()`, a write, or `foreach`. At that point Catalyst takes the complete recorded plan, optimizes it as a whole, and only then does execution begin.

The laziness is deliberate, not an inefficiency. Because Spark sees the entire pipeline before running anything, it can push filters down into the file format, prune columns you never select, skip whole files using statistics, and merge operations that you wrote separately. The example I give in interviews: read a wide Parquet table of 200 columns and select two of them — thanks to lazy evaluation, Spark never even reads the other 198, because the projection is folded into the scan.

**Hook.** Nothing runs until an action.

#### Q3 · Transformations vs actions (★ DB)

**Q.** Transformations vs actions. Give five examples of each.

**A.** A transformation takes a DataFrame and produces a new DataFrame — it is lazy, only recording a step in the logical plan. An action triggers actual execution and either returns a result to the driver or writes to storage; every action creates a job.

Five transformations: `filter`, `select`, `withColumn`, `join`, `distinct`. Worth adding that `groupBy` itself is also still a transformation — it returns a grouped object, and nothing has executed yet.

Five actions: `count`, `collect`, `first` (or `take`), `show`, and any write such as `write.save` — a write is an action because it must physically execute to produce files.

The classic interviewer probe here is “is groupBy an action?” — the answer is no. And a good closing point: because actions are the only triggers, the number of actions in your code equals the number of jobs — which is the first thing I count when a notebook runs slower than expected.

**Hook.** Transformations describe, actions execute — one action, one job.

#### Q4 · Narrow vs wide transformations (★★ DB · ARP · Coforge)

**Q.** Narrow vs wide transformations. Which ones cause a shuffle?

**A.** A **narrow** transformation is one where each output partition depends on at most one input partition, so Spark can compute it inside a single executor without moving data — `map`, `filter`, `select`, `withColumn`, `coalesce` are all narrow. A **wide** transformation is one where an output partition needs rows from many input partitions; to group rows by key, Spark must **shuffle** — physically moving data between executors over the network and writing it to disk on the way.

The wide ones that cause a shuffle: aggregations after `groupBy`, joins (unless the small side is broadcast), `orderBy`/`sort`, `distinct`, and an explicit `repartition`.

The distinction matters because the shuffle is the most expensive operation in Spark: it defines stage boundaries in the DAG, serializes and spills data, and usually dominates runtime. So my working rule, which I state in every interview: apply filters and column selections *before* wide transformations so less data participates in the shuffle, and broadcast small tables so the shuffle never happens at all.

**Hook.** Narrow = no data movement; wide = shuffle = expensive.

#### Q5 · Job vs stage vs task (★ ARP-Axis · ARP)

**Q.** Job vs stage vs task. How does Spark decide stage boundaries?

**A.** The hierarchy is action → job → stage → task. A **job** is created every time you call an action — three actions in your code means three jobs. A **stage** is the largest set of work that can be pipelined together. Spark decides stage boundaries from the shape of the DAG: it inserts a break exactly where a wide transformation creates a **shuffle dependency** — that is, where a child partition would need data from multiple parent partitions. All the narrow transformations between two shuffles are chained into one stage and compiled into a single pipelined function (whole-stage codegen). A **task** is the unit of parallelism: one task processes one partition within a stage, so a stage over 200 shuffle partitions becomes 200 tasks spread across the cluster’s cores.

```text
ACTION → JOB
 JOB    → stages   (split at every wide transformation / shuffle)
 stage  → tasks    (1 task per partition, all running the same code)
```

Example I narrate in interviews: `df.filter(...).groupBy("city").count().show()` — the filter is narrow and stays inside stage 1 (read + filter); the groupBy shuffle creates stage 2 (aggregate + count); and the `show()` action is what launched the job in the first place.

**Hook.** Action makes a job; shuffles make stages; partitions make tasks.

#### Q6 · SparkContext vs SparkSession (★ AMX)

**Q.** SparkContext vs SparkSession. Why was SparkSession introduced?

**A.** SparkContext is the original entry point from the early Spark era — it connected to the cluster and created RDDs, but everything else lived in separate contexts: SQLContext for DataFrames and SQL, HiveContext for Hive integration, StreamingContext for streaming. Before Spark 2.0 you created and managed all of these yourself, and creating multiple SparkContexts in one application caused real problems.

SparkSession, introduced in Spark 2.0, unified all of them into a single object: one entry point that internally wraps a SparkContext plus the SQL, Hive and streaming capabilities. You create it with the builder pattern — `SparkSession.builder.appName("...").getOrCreate()` — which also makes it safe to call repeatedly: you get the existing session back instead of accidentally creating a new one. In a Databricks notebook, a session named `spark` is pre-created for you, so you never build one manually.

The interview-ready closing line: SparkSession is the modern, single, user-friendly gateway; SparkContext is the low-level engine running inside it.

**Hook.** One session replaced four contexts.

#### Q7 · MapReduce vs Spark (DEL)

**Q.** Difference between MapReduce and Spark programming.

**A.** MapReduce processes data in a rigid two-phase cycle — a map phase, then a shuffle, then a reduce phase — and writes intermediate results **to disk** between the phases. Anything more complex than one map-reduce step means chaining full MapReduce jobs, each re-reading its input from disk, which makes multi-step and iterative workloads very slow. Programs are also verbose: lots of boilerplate Java, though Hive and Pig made it more approachable, and there is no general in-memory reuse of data across jobs.

Spark fixes all three pain points. It expresses a whole pipeline as **one DAG of transformations**, so multiple steps are optimized and executed together rather than chained job by job. Intermediate results live **in memory** — executors cache them — and the same data can be reused across steps, which is what makes Spark 10–100× faster, especially for iterative work like machine learning. And the programming model is far more productive: SQL, DataFrames and high-level functions in Python, Scala and Java instead of hand-written mapper and reducer classes.

I close this answer with the practical view: nobody writes raw MapReduce for new pipelines anymore — Spark replaced it the same way declarative tools are now replacing hand-written Spark code.

**Hook.** MapReduce writes every step to disk; Spark keeps the whole DAG in memory.

#### Q8 · head() vs take() vs first() vs limit() vs collect() (DEL)

**Q.** Difference between head(), take(), first(), limit() and collect().

**A.** All of these bring data toward the driver, but they differ in *how much*. `first()` returns exactly one Row — the first one — when all you need is a sample. `take(n)` and `head(n)` are the same operation: they fetch n rows to the driver as a list, and Spark internally limits how much it scans to find them. `limit(n)` is different in kind: it returns a **new lazy DataFrame** containing n rows — it collects nothing by itself, stays distributed, and is cheap; you still need an action on it to move rows to the driver. `collect()` is the dangerous one: it pulls the **entire** result set — every partition — into driver memory.

The point to make unprompted: on real data, `collect()` (and `toPandas()`) are the classic causes of driver OOMs. I only call them after an aggregation or on top of a limit. If I need to inspect a large DataFrame, `show(n)` or `display()` samples it; if I need the full result, I write it to storage instead of collecting it.

**Hook.** limit is lazy and safe; collect is eager and can kill the driver.

#### Q9 · RDD vs DataFrame vs Dataset (NEW)

**Q.** RDD vs DataFrame vs Dataset. Why does PySpark have no typed Dataset API?

**A.** An **RDD** is the original low-level abstraction: a distributed collection of objects with no schema. You get full control and can do anything with lambdas, but there is no optimizer — Spark cannot look inside your lambdas — so the burden of optimizing is entirely yours. A **DataFrame** is a distributed collection of rows with a known schema; that schema is what lets Catalyst optimize the whole plan and Tungsten generate compact, cache-aware code. In PySpark, DataFrames are also dramatically faster than RDDs because with RDDs every row gets serialized back and forth between the JVM and Python. A **Dataset** combines the DataFrame model with compile-time types — Catalyst plus type safety and lambda access to typed objects — but it exists only on the JVM.

PySpark has no typed Dataset API for a reason worth stating in the interview: Python is dynamically typed, so there are no compile-time types to enforce, and enforcing row-level type checks between the JVM and Python would add serialization overhead that destroys the benefit. That is exactly why the guidance is: always use DataFrames in PySpark, and drop to RDDs only for what DataFrames cannot express.

**Hook.** Schema = Catalyst; typed = JVM only.

#### Q10 · Catalyst optimizer (NEW)

**Q.** What is the Catalyst optimizer? Explain logical, optimized and physical plans using explain(True).

**A.** Catalyst is Spark SQL’s query optimizer — the compiler that turns your DataFrame code into an efficient execution plan. It works in phases, which is exactly what `explain(True)` prints: the **parsed** plan (your code turned into a resolved logical plan), the **analyzed** plan (references validated against schemas), the **optimized** plan (rule-based rewrites — predicate pushdown, column pruning, filter reordering, collapsing projections), and the **physical** plan (the actual operators that will run, chosen from candidate strategies — for example deciding between a sort-merge join and a broadcast hash join).

Two habits to mention: I read plans **bottom-up**, because the physical plan at the bottom is what actually executes; and the operator names to quote are `Exchange` (that is a shuffle), `FileScan` with pushed-down filters (proof of pushdown), and the join operators. If asked for a concrete example of optimization: a filter written after a join gets reordered *before* the join by Catalyst, so the join shuffles far fewer rows — for free, because the plan is optimized as a whole.

**Hook.** Parsed → analyzed → optimized → physical; read the plan bottom-up.

#### Q11 · Tungsten and whole-stage codegen (NEW)

**Q.** What is Tungsten, and what is whole-stage code generation?

**A.** Tungsten is Spark’s execution engine layer, sitting *under* Catalyst. Catalyst decides what the plan should do; Tungsten decides how to physically do it as fast as possible. It works directly with binary data in memory — off-heap, cache-aware, without creating a Java object per row — which cuts memory use and garbage-collection pressure dramatically.

Whole-stage code generation is Tungsten’s flagship trick. In the classic operator model, each operator calls the next one for every row — filter calls projection calls aggregation, layers of virtual function calls per row. Codegen instead collapses an entire stage into **one generated Java function** that processes rows in a tight loop. In the query plan you see it as the long codegen bars covering many operators at once, and the effect is comparable to hand-written compiled code for your query — typically several times faster than the interpreted model.

If the interviewer pushes for proof it is active: operators inside a whole-stage codegen block carry a `*` marker with a stage id in the physical plan, and it is enabled by default in modern Spark.

**Hook.** Catalyst plans the query; Tungsten compiles the whole stage into one loop.

#### Q12 · Read and write modes (DEL)

**Q.** Read modes (PERMISSIVE, DROPMALFORMED, FAILFAST) and write modes (append, overwrite, ignore, errorifexists).

**A.** Read modes control what Spark does with records that don’t match the schema or are corrupt. **PERMISSIVE** is the default: bad records are still returned, the mismatched columns are null, and the raw line lands in a `_corrupt_record` column. **DROPMALFORMED** silently skips bad rows — I call out that it is dangerous in finance or reporting workloads because rows disappear without an error. **FAILFAST** throws an exception at the first bad record; that is my production preference, because a schema problem should stop the pipeline rather than quietly corrupt the output.

Write modes control what happens when the target already exists. **append** adds new files to the existing data; **overwrite** replaces the target (or just the matched partitions, with a predicate/replaceWhere overwrite); **ignore** quietly skips the write if the target exists — handy for idempotent one-off backfills; **errorifexists** is the default and fails loudly.

The point worth adding: for incremental pipelines I use append for facts and overwrite for full-refresh dimensions, and I never rely on `ignore` for correctness — idempotency should come from a MERGE by key, not from silently skipping a write.

**Hook.** Permissive keeps, dropmalformed hides, failfast shouts; appends for facts, overwrites for rebuilds.

#### Q13 · Checkpointing vs cache (★★ DEL · ACC · EY)

**Q.** What is checkpointing in Spark? Checkpoint vs cache, and when would you use each?

**A.** Caching and checkpointing both materialize intermediate data, but for completely different reasons. **cache()/persist()** keeps a DataFrame in memory (spilling to disk if needed) so that multiple actions reuse it without recomputation — the lineage is still remembered, so if a block is lost, Spark simply recomputes it. I cache when a cleaned, filtered result is read several times downstream.

**Checkpointing** writes the data to reliable storage — HDFS or S3 — and, crucially, **truncates the lineage**: the checkpointed DataFrame’s plan becomes just “read this checkpoint.” You use it when the lineage itself is the problem: very long chains of transformations (deep nesting, many unions), iterative algorithms like machine-learning training loops where the plan grows every iteration, or a plan so large that driver-side planning becomes slow or the recomputation cost is unacceptable.

I flag the naming trap in interviews: a *streaming* checkpoint (Q78) is a different concept — it stores a stream’s offsets and state, not lineage. When I say “checkpoint” in a batch context I mean `df.checkpoint()` / `spark.sparkContext.setCheckpointDir(...)`.

**Hook.** Cache = reuse without recomputing; checkpoint = cut the lineage.

#### Q14 · Serializers (DEL)

**Q.** What is a serializer in Spark? Java vs Kryo.

**A.** A serializer converts objects into bytes and back — Spark needs it whenever data leaves an executor: shuffles, caching (serialized levels), and broadcast variables all serialize data. The two JVM options: the **Java serializer**, which is the default and works with everything but is slow and produces large payloads, and **Kryo**, which is significantly faster and much more compact — you register your classes up front (`spark.kryo.classesToRegister`, `spark.serializer=org.apache.spark.serializer.KryoSerializer`) so it can use compact integer IDs instead of class names.

The honest PySpark nuance that impresses interviewers: in PySpark, JVM-side serialization matters mainly for shuffles between executors, but every row that crosses into Python gets **pickled** — which is exactly why Python UDFs are slow (Q48) and why Arrow-based Pandas UDFs exist.

**Hook.** Everything that moves gets serialized — Kryo on the JVM, pickle into Python.

#### Q15 · reduceByKey vs groupByKey (★★ NAG)

**Q.** reduceByKey vs groupByKey. Which is more performant and why?

**A.** Both operate on pair RDDs (key, value), but they differ in *when* the aggregation happens. **reduceByKey** performs a map-side combine: each partition first reduces its own values locally — summing, counting, whatever the function is — and only the partial results travel over the shuffle. If a million rows share the key “US”, each partition ships one small partial instead of a million rows. **groupByKey** skips that entirely: it ships *every value* over the network to wherever the key lands, materializes the whole list of values for a key in memory, and only then can you aggregate.

So reduceByKey is more performant because it moves dramatically less data over the shuffle and never has to hold all values for one key in memory — groupByKey can straight-up OOM on a skewed key.

The DataFrame-era closing, which shows you work at the right level of abstraction: on DataFrames, `groupBy(...).agg(...)` is already compiled into pre-shuffle partial aggregation by Catalyst, so the reduceByKey vs groupByKey trap mostly bites on raw RDDs — but the reasoning is identical and it explains why groupBy-based aggregations are safe.

**Hook.** reduceByKey combines before the shuffle; groupByKey ships everything first.

#### Q16 · repartition() vs coalesce() (★★ DB · LTM · AMX · ARP)

**Q.** repartition() vs coalesce(). Use cases, and why coalesce avoids a full shuffle.

**A.** Both change the number of partitions. **repartition(n)** performs a full shuffle: it redistributes the data across the cluster to reach exactly n evenly-sized partitions. Because it shuffles, you can both increase and decrease the count, and the result is balanced — I use it before a join or an aggregation when the incoming partitioning is uneven, or before a write to get evenly-sized files.

**coalesce(n)** avoids the shuffle entirely, and here is the mechanism to explain: it works *within* each executor. An executor holding, say, 8 partitions simply merges its own partitions into n local ones — data never leaves the machine, no network, no serialization round-trip. That is also why coalesce can only *reduce* partitions, never increase them, and why it can produce uneven sizes: it depends on how partitions happened to be distributed across executors.

The classic gotcha to volunteer: `coalesce(1)` squeezes the entire dataset through a single task — a common accidental bottleneck before writes. Cheapest safe pattern after a big filter: `coalesce` to a sensible number; use `repartitionByRange` when you need evenly-sized, sorted output files.

**Hook.** repartition shuffles and balances; coalesce merges locally, decrease only.

#### Q17 · How partitions are decided (★★ DB · ARP · LTM)

**Q.** What is partitioning in Spark? How are partitions decided on a file read and after a shuffle (spark.sql.shuffle.partitions)?

**A.** A partition is the unit of work and the unit of parallelism: one task processes one partition, so the number of partitions decides how much of the cluster your job actually uses. Too few partitions under-use the cluster; too many add scheduling and task overhead.

**On a file read**, Spark splits by *size* for splittable formats — Parquet and plain CSV/text are split into chunks of roughly 128 MB per partition (governed by `spark.sql.files.maxPartitionBytes`). Unsplittable files, like gzip-compressed ones, get exactly one partition per file no matter how large, which is why I avoid gzipped inputs for big data or repartition immediately after reading them. Many small files, conversely, produce many tiny partitions — the small-file problem (Q46).

**After a shuffle**, the partition count is controlled by `spark.sql.shuffle.partitions`, defaulting to 200: every groupBy, join, or window writes its output into exactly that many partitions regardless of data size. The tuning guidance I give: roughly 2–3× your total cores so tasks are neither too tiny nor too few, sized so each ends up in the 100–200 MB range — or leave it alone and let **AQE** coalesce small partitions adaptively at runtime (Q42).

**Hook.** Size splits reads; spark.sql.shuffle.partitions splits everything after a shuffle.

#### Q18 · partitionBy vs bucketBy (★ ARP)

**Q.** partitionBy vs bucketBy while writing. When does each help?

**A.** Both pre-organize data physically, but for different access patterns. **partitionBy(col)** writes data into a directory layout — `country=US/`, `country=IN/` — one folder per value. When a later query filters on that column, Spark prunes entire directories and never even lists the other files. It helps most with coarse, low-cardinality, frequently filtered columns like `date` or `region`; with high cardinality it explodes into thousands of tiny directories (Q51).

**bucketBy(n, col)** hash-distributes rows into a fixed number of *files* (buckets) per the key: every `customer_id` always lands in, say, bucket 7 of 32. This pre-sorts-by-key the data so that when two large tables are joined on that same bucketed key, Spark can skip the shuffle entirely — each bucket joins with its matching bucket. It helps most for repeated big joins on a stable key.

The one-line rule I give: **partition when you filter, bucket when you join**. And on Databricks today I add that Liquid Clustering (Q50) is increasingly replacing both.

**Hook.** partitionBy prunes folders; bucketBy pre-shuffles join keys.

#### Q19 · What causes a shuffle and why it is expensive (★★ DB · NAG · ACC)

**Q.** What causes a shuffle, and why is it expensive?

**A.** A shuffle happens whenever rows that must end up together start out in different partitions: groupBy aggregations, joins, orderBy, distinct, and explicit repartition. To regroup rows by key, Spark executes a full pipeline of expensive steps: every executor serializes its data, writes it to local disk in shuffle files sorted by target partition, then the consuming executors fetch their slices over the network — potentially from every other executor — and merge-sort them into memory.

Why it is expensive, in order: network transfer of (often) most of the dataset; disk I/O on both sides; serialization/deserialization; and memory pressure — shuffle data that doesn’t fit spills to disk again, and in bad cases causes GC storms or OOMs. Shuffles also define stage boundaries (Q5), so they break pipelining: the whole upstream stage must finish before the next one starts.

That is why nearly every performance answer loops back to shuffles — filter before grouping, broadcast instead of shuffle-joining, reduce shuffle partitions, salt skewed keys. If I can avoid or shrink a shuffle, everything else gets easier.

**Hook.** Shuffle = disk write + network fetch + sort; avoid it or shrink it.

#### Q20 · cache() vs persist() (★★ DB · LTM · EY · ARP)

**Q.** cache() vs persist(). Default storage levels, and when you should not cache.

**A.** cache() is simply persist() with a fixed default level: `MEMORY_AND_DISK` for DataFrames and Datasets, `MEMORY_ONLY` for RDDs. persist() lets you choose explicitly — `DISK_ONLY` for data far larger than memory, `MEMORY_ONLY_SER`/`MEMORY_AND_DISK_SER` for a more compact serialized form at the cost of deserializing on read, `OFF_HEAP` to keep data outside the JVM heap and reduce GC pressure. Note both are still lazy: nothing materializes until the first action runs, and unpersist() releases it.

When you *should not* cache — this part of the question is really what interviewers want: don’t cache one-time-use data (you pay materialization cost for zero reuse); don’t cache an unfiltered large table — filter and select first, cache only the working slice; and don’t cache data that constantly spills, because you’re trading recomputation for thrashing disk.

My rule in production: cache only what is read by at least two downstream actions, after narrowing it, and measure — caching isn’t free, it consumes the unified storage memory (Q22) that executions need.

**Hook.** cache = persist(MEMORY_AND_DISK) for DataFrames; cache only reused, narrowed data.

#### Q21 · Storage levels (ARP)

**Q.** Spark storage levels: MEMORY_ONLY, MEMORY_AND_DISK, DISK_ONLY, serialized levels. How do you choose?

**A.** A storage level answers two questions about a cached dataset: where does it live when memory runs out, and in what form. **MEMORY_ONLY** keeps data purely in RAM; if a partition doesn’t fit it is simply *not cached* and will be recomputed later — fine when recomputation is cheap. **MEMORY_AND_DISK** spills the overflow to local disk instead of giving up — a good safe default for reused DataFrames because you trade a little disk read for avoiding recomputation. **DISK_ONLY** puts everything on disk from the start — for datasets far bigger than memory that are still cheaper to read than to recompute. The **_SER** variants store data in serialized (binary) form — roughly 2–3× less memory at the cost of deserializing on each read.

How I choose, as a decision path I can say out loud: first ask *how much is it reused*; then compare *dataset size* to available memory; then ask whether *recomputation is expensive* (a big scan + shuffle says yes). Big but reused and memory doesn’t fit → MEMORY_AND_DISK; enormous → OFF_HEAP or DISK_ONLY; tight memory with frequent reads of a modest dataset → serialized levels.

**Hook.** Only-memory recomputes; memory-and-disk spills; disk-only for giants; _SER saves space.

#### Q22 · Memory management (★ AMX)

**Q.** Spark memory management: heap, unified memory (execution vs storage), off-heap and garbage collection.

**A.** Inside each executor’s JVM heap, memory is carved up like this:

```text
Executor heap
├── reserved (~300 MB)
├── user memory
└── unified pool (spark.memory.fraction ≈ 0.6)
    ├── execution  (shuffles, joins, sorts, aggs — can borrow)
    └── storage    (cached blocks — evictable under pressure)
+ memoryOverhead (off-heap + Python) outside the JVM heap
```

Roughly 300 MB is reserved, then `spark.memory.fraction` (default 0.6) of the rest forms the **unified pool**, and that pool is shared by two consumers: **execution memory**, used by shuffles, joins, sorts and aggregations, and **storage memory**, used by cached blocks. The word “unified” is the key point: execution can *evict* cached blocks when it needs space (and vice versa), so caching aggressively steals memory from the joins running in the same job. Cached blocks that get evicted fall back to disk or recomputation depending on the level (Q21).

Outside the heap: `memoryOverhead` covers off-heap usage including any Python worker processes — raising it is the standard first fix for PySpark OOMs where the JVM heap itself is fine. For GC problems, my checklist: prefer DataFrames over object RDDs (fewer objects), G1GC for large heaps, and fewer cores per executor so fewer tasks compete in one JVM.

**Hook.** One unified pool: execution borrows from storage; overhead lives outside the heap.

#### Q23 · Broadcast variables vs accumulators (NEW)

**Q.** Broadcast variables vs accumulators. What are they and when do you use them?

**A.** They solve opposite sharing problems. A **broadcast variable** is a read-only value — say a lookup dictionary of 50,000 zip codes — that the driver ships **once** to every executor, where it is cached locally. Every task on that executor reads the local copy; without broadcasting you would either re-serialize the object with every task closure (huge overhead) or ship it per row. I use it for join-size lookup maps in plain Python code, and it’s the same idea as a broadcast join, where the *table* is the broadcast.

An **accumulator** is a shared **write-only** counter: tasks on any executor can add to it (rows processed, bad records, nulls seen), but only the driver can read the final value after the task completes — Spark aggregates the partial updates when tasks finish. It’s for monitoring and diagnostics, not for logic.

Two caveats worth raising to show depth: in PySpark, accumulator updates can double-count if a task is retried, so treat them as approximate; and accumulators should never drive program logic — visibility rules make them unreliable for that by design.

**Hook.** Broadcast: one copy, read everywhere. Accumulator: write everywhere, read once at the driver.

#### Q24 · Fault tolerance (NEW)

**Q.** How does Spark achieve fault tolerance? Lineage, recomputation and task retry.

**A.** Spark’s fault tolerance is built on **lineage**: every partition knows the chain of transformations that produced it, recorded in the DAG. If an executor dies and its partitions are lost, Spark doesn’t need a backup copy of the data — it recomputes each lost partition from its parents by replaying the recorded lineage. To make that affordable, Spark keeps intermediate **shuffle files** on the surviving executors, so a lost downstream stage refetches shuffle output instead of re-running everything from the source; that’s why a lost partition often costs only one stage of recomputation, not the whole job.

At the task level, Spark retries failed tasks (up to `spark.task.maxFailures`, default 4), then retries the stage, and finally fails the job. Caching shortens recomputation (lost blocks recompute from cache or earlier), and checkpointing *truncates* an unmanageably long lineage (Q13).

The sentence that ties it together for an interviewer: Spark trades disk-mirroring for *recomputation* — the DAG is the backup plan — and in a streaming workload, exactly-once semantics come from replaying the same source ranges into an idempotent sink (Q83).

**Hook.** Lineage is the backup: lose a partition, replay its history.

#### Q25 · Client vs cluster deploy mode (NEW)

**Q.** Client vs cluster deploy mode. Where does the driver run and why does it matter?

**A.** Deploy mode is purely about **where the driver process lives**. In **client mode**, the driver runs on the machine where you submit from — your laptop, an Airflow worker, a notebook. Every executor communicates back to that machine. That is ideal for interactive work and debugging: logs and the Spark UI appear locally, and you can inspect results immediately. The catch is that the application’s lifetime is tied to that machine: close the laptop, kill the SSH session, or let the Airflow worker recycle, and the whole Spark job dies. It also means the driver competes for resources with whatever else runs there.

In **cluster mode**, the cluster manager launches the driver *on a cluster node*, so it survives the client disconnecting; logs go to the cluster (on YARN, via the nodemanager/history server), and the driver gets proper cluster resources. That is the production choice for anything scheduled or long-running.

My rule, stated simply: client mode for development and notebooks; cluster mode for every production job.

**Hook.** Client mode: driver next to you; cluster mode: driver on the cluster, survives your exit.

#### Q26 · spark-submit essentials (NEW)

**Q.** spark-submit and cluster config: executor memory, cores, instances and dynamic allocation.

**A.** `spark-submit` is how a packaged application reaches a cluster. The knobs to name fluently: `--master` selects the cluster manager (yarn, k8s, local, or spark:// for standalone) and `--deploy-mode` decides where the driver runs (Q25); then the resource shape — `--num-executors 10`, `--executor-cores 5`, `--executor-memory 8g`, `--driver-memory 4g`. A useful heuristic for sizing executors: keep them at 4–8 cores and 8–16 GB so the JVM stays GC-friendly — one fat 64-core executor is a classic anti-pattern because every task in that one JVM contends for the same heap.

**Dynamic allocation** (`spark.dynamicAllocation.enabled=true` with min/max bounds, and external shuffle service enabled) lets Spark *add and remove executors* as workload changes: busy stage → scale up; idle executors → scale down and stop paying for them. On Databricks this is largely managed for you through autoscaling clusters, and the equivalent best practice is job clusters with tight autoscaling bounds (Q29, Q56).

If asked how I validate a configuration: run, then read the Spark UI — if tasks average only a few seconds there are too many small partitions; if GC time exceeds ~10% of task time, memory is wrong.

**Hook.** Master + deploy mode + executors × cores × memory; let dynamic allocation trim the edges.

#### Q27 · Parquet vs CSV vs JSON vs Avro vs ORC (★ ARP · PWC)

**Q.** Parquet vs CSV vs JSON vs Avro vs ORC. Why is Parquet the default for analytics?

**A.** The split that matters first is **columnar vs row**. Parquet and ORC store data column by column; CSV, JSON and Avro store it row by row. Analytics queries typically touch a handful of columns out of dozens — columnar formats read only those columns, skipping the rest of every row, which alone is a massive win. On top of that, columns have similar values, so columnar formats compress dramatically better.

**Parquet** is the analytics default because it is columnar, compressed by default, splittable (so many partitions → parallelism), self-describing (schema embedded in the footer), and it records **min/max statistics per file and per column chunk**, which lets Spark skip entire files when a filter can’t match — predicate pushdown. **ORC** is very similar and excellent in the Hive ecosystem; Parquet has broader native support across engines, which is why it wins by default. **Avro** is row-oriented but built for *schema evolution* and messaging — its real home is pipeline transport, not analytics. **CSV and JSON** are text-based: human-readable and universal, but uncompressed, verbose, no types, no stats, and CSVs can’t even agree on delimiters and nulls.

The sentence I lead with: *columnar means I read only the columns I need, and statistics mean I skip the files I don’t need — that’s why Parquet is the default for analytics.*

**Hook.** Parquet: columnar + compressed + splittable + statistics.

#### Q28 · Parquet internals (ARP)

**Q.** Parquet internals: dictionary encoding, run-length encoding, row groups and column pruning.

**A.** A Parquet file is organized for columnar reads: rows are split into **row groups** (typically ~128 MB of rows), and inside each row group every column is stored as its own **column chunk**, further divided into pages. This layout is what makes pruning physical: a query touching 3 columns of 50 reads only 3 chunks per row group — the rest is never even loaded from disk.

Two encodings make those chunks small. **Dictionary encoding** replaces repeated values with small integers: if a column chunk holds “MUMBAI” 40,000 times, the dictionary stores the string once and each row gets an index like 7 — massively compressive for low-cardinality data. **Run-length encoding (RLE)** then compresses runs of identical values — including those dictionary indices — so a page full of 7s becomes “7 × 40,000”.

And this ties directly back to performance: every column chunk also records **min/max/null statistics**, which is what lets Spark skip entire row groups and files during predicate pushdown (Q27, Q43). Low-cardinality columns → tiny dictionaries → great compression; that is also why you Z-order or liquid-cluster: it co-locates similar values so the min/max ranges tighten and more files get skipped (Q64).

**Hook.** Row groups → column chunks → dictionary + RLE → min/max stats for skipping.

#### Q29 · Databricks Runtime; all-purpose vs job cluster (DB)

**Q.** What is Databricks Runtime (DBR) and why does the runtime version matter? All-purpose vs job cluster.

**A.** Databricks Runtime is a versioned bundle of everything a Spark environment needs — a specific Spark version, Delta Lake, ML and GPU libraries, RDBMS drivers — preinstalled, preconfigured and tested together. The version matters because each DBR pins behavior: Spark 3.5 features like AQE defaults, Arrow versions, Python versions and available APIs all come with the runtime. Upgrading DBR is effectively upgrading the whole engine stack at once, so I check the release notes for behavior changes (deprecated options, changed defaults) before bumping a production pipeline — a pipeline that “mysteriously” changed behavior is often a runtime bump underneath it.

The cluster types are an economic distinction. An **all-purpose Cluster** is shared, long-lived, built for interactive work — notebooks, exploration, multiple users — and billed at higher DBU rates. A **job cluster** is created fresh for one job run and terminated when it ends: isolated, reproducible (same runtime every run), and cheaper. So my standing rule, which interviewers expect to hear: every scheduled job runs on a job cluster; all-purpose clusters are for humans exploring — running scheduled loads on them wastes budget and couples unrelated work.

**Hook.** DBR = the whole engine, versioned; jobs on job clusters, humans on all-purpose.

#### Q30 · Reading the Spark UI (NEW)

**Q.** How do you read the Spark UI? Which tabs do you check first?

**A.** I follow a fixed path, because it turns a vague “it’s slow” into a specific cause. **Jobs first**: find the slowest job and confirm it corresponds to the action I expect — an unexpected extra job usually reveals a hidden collect() or count() in the code. **Then Stages**: open the dominant stage and compare task statistics — if the *max* task time is many times the *median*, one partition is huge: that’s skew (Q40); if *all* tasks are slow, the plan or partitioning is wrong, not the data. **Then SQL**: the query plan shows where rows and time concentrate — a giant Exchange means a huge shuffle; a SortMergeJoin where a broadcast should be means the small table was bigger than the threshold. **Executors**: check GC time and spill — heavy spill means memory settings or partitions are wrong. **Storage**: confirms what is actually cached and how big it is.

The summary I give in interviews: *find the slowest stage, then decide whether one task is slow — skew — or every task is slow — bad plan — and everything else is confirmation.*

**Hook.** Jobs → Stages → SQL → Executors; one slow task = skew, all slow = plan.

### Theory: DataFrame API concepts (Q31–33)

#### Q31 · Schema inference vs predefined schema (★ ACC · ARP)

**Q.** Schema inference vs a predefined schema. Which do you use in production and why?

**A.** With schema inference, Spark samples the file to guess each column’s type. It is convenient for exploration, but it has two production problems. First, it costs an extra pass over the data just to infer types. Second — and worse — it can guess *wrong*: a numeric column whose sample happens to look like integers gets typed as long, and later decimals fail or truncate silently; a column that is null in the first batch may come back as string. The inferred contract can even change between runs.

So in production I always define an explicit `StructType` and pass it to the reader. Three reasons I give in interviews: it **fails fast** — a mismatched file raises immediately instead of corrupting a downstream table; it gives **stable contracts** — the same code produces the same schema every run regardless of what the data happens to look like; and it skips the inference pass, so reads are cheaper. It is also the first line of defense against schema drift (Q66): the boundary layer enforces the contract so surprises stay upstream.

**Hook.** Inference guesses and costs a pass; explicit schema fails fast and never changes.

#### Q32 · withColumn vs select vs selectExpr (DE)

**Q.** withColumn vs select vs selectExpr — when do you use each?

**A.** `select` projects several expressions in one pass and can rename, drop and compute columns together — it is the natural choice when changing multiple columns at once. `selectExpr` is the same thing but takes SQL strings — `selectExpr("age * 2 as age2", "upper(name) as name")` — convenient when SQL syntax is more compact than the functions API. `withColumn` adds or replaces **one** column at a time and returns a new DataFrame; it reads best when a pipeline step is conceptually “add one derived column.”

The performance angle interviewers probe: chaining many `withColumn` calls — ten in a row is common in messy cleaning code — builds a very deep logical plan. Catalyst usually collapses it at optimization time, so it isn’t a runtime disaster, but the plan grows, analysis slows, and it allocates a new DataFrame object per call. The cleaner habit is a single `select` with all expressions at once, or grouping several derived columns into one `withColumns` call in newer PySpark.

**Hook.** select = many columns in one pass; withColumn = one column, readable; selectExpr = SQL strings.

#### Q33 · Join types, avoiding duplicate columns (NEW)

**Q.** Explain the join types in PySpark. How do left_semi and left_anti differ from inner? How do you avoid duplicate columns after a join?

**A.** The common ones: `inner` (rows matching both sides), `left`/`right` outer (keep one side fully, nulls for missing matches), and `full outer` (keep both). The two that separate candidates: **left_semi** returns only the *left rows that found a match* — but none of the right columns. It is a filter, not a merge — “keep orders whose customer exists.” **left_anti** is the mirror: left rows with *no* match — “find customers who never ordered,” or “rows not yet in the target,” which is exactly the insert-side of a hand-rolled upsert (Q135).

Duplicate columns arise when both sides share a column name and you don’t disambiguate. Two clean fixes: rename with `alias` **before** the join so names never collide, or afterwards drop one side’s copy with `df.drop(df["dup_col"])` using the specific DataFrame reference, not a string. I say out loud: never leave two same-named columns in a result — every downstream `col("id")` becomes ambiguous and breaks.

**Hook.** semi = keep matches (filter), anti = keep misses (filter); rename before the join.

### Theory: Performance tuning and troubleshooting (Q34–60)

#### Q34 · Troubleshooting a slow Spark job (★★ DB · DEL · AMX · EY · LTM)

**Q.** A Spark job is slow. Walk me through your troubleshooting process step by step.

**A.** I follow the same path every time, so nothing is wasted motion. **Step 1 — Spark UI, Jobs tab:** find the slowest job and confirm it maps to the action I expect; a job I don’t recognize usually means a hidden action in the code (a stray count, a collect in a loop). **Step 2 — Stages:** open the dominant stage and compare task times. Max far above median → one partition is huge → **data skew** (Q40); all tasks uniformly slow → the problem is the plan or partitioning, not the data. **Step 3 — SQL tab:** read the physical plan bottom-up (Q57): a huge Exchange means an oversized shuffle, a SortMergeJoin that should have been broadcast means the “small” table wasn’t small, a FileScan reading every column means column pruning never happened. **Step 4 — Executors:** check spill to disk and GC time — spill above zero on a big stage means memory is undersized or partitions are wrong.

**Step 5 — fix by cost order, cheapest first:** filter and select needed columns earlier; broadcast the small join side; salt or repartition around skew; tune shuffle partitions; cache data that is computed repeatedly. And I state the discipline: I change one thing at a time and re-measure, because tuning three knobs together teaches me nothing about which one mattered.

**Hook.** Find the slowest stage, decide skew vs plan, read the plan bottom-up, fix cheapest first.

#### Q35 · 2 hours became 8 (★ DEL)

**Q.** A job that normally finishes in 2 hours suddenly took 8. How do you investigate the regression?

**A.** Regression analysis, not general tuning — I diff a good run against the bad one. **Data first:** did volume explode — a new upstream client, a duplicate batch, a backfill re-processed? Did a new skewed key appear (one giant customer, one currency)? Did thousands of small files accumulate since yesterday? **Then code and config:** was anything deployed between the two runs — a new filter, a changed join, a runtime bump, a lowered broadcast threshold? **Then the cluster:** did autoscaling bounds shrink, did spot capacity disappear, did the job land on fewer executors than usual?

For evidence I open both runs in the Spark UI and compare stage-by-stage timings, plus the physical plans side by side: the stage where the time delta exploded is where the cause lives — everything after it just inherits the delay. That comparison pinpoints whether the regression is data-driven (skew, volume, small files), code-driven (a new shuffle), or resource-driven (smaller cluster), and each of those has a different fix.

**Hook.** Diff good run vs bad run — stage where the delta exploded is the cause.

#### Q36 · Reducing shuffle (★★ NAG · DB · ACC)

**Q.** How do you reduce shuffle in a Spark job? List the techniques you actually use.

**A.** My checklist, in the order I apply it. **Filter and select before wide operations:** a groupBy shuffles every row it is given — cutting columns and rows *before* it shrinks the shuffle directly. **Broadcast small join sides:** a broadcast join moves the small table once per executor instead of shuffling the big table at all (Q37). **Aggregate before joining:** pre-aggregate a fact to the join grain so the join handles thousands of rows instead of billions. **Bucketing for repeated joins:** pre-distribute both sides on the join key so repeated jobs skip the shuffle entirely (Q18). **AQE partition coalescing:** let Spark merge the many tiny post-shuffle partitions it would otherwise create (Q42). **Salting for skew:** when one key would flood one partition, spread it (Q130).

The framing I add: a shuffle is not evil — grouping *requires* regrouping — the goal is to shuffle the *minimum* data the semantics allow. Every one of these techniques either removes the need to move data, or moves less of it, or moves it more evenly.

**Hook.** Shrink what enters the shuffle, broadcast what avoids it, spread what skews it.

#### Q37 · Broadcast join threshold (★★ DB · NAG · AMX · ARP · LTM · EY)

**Q.** What is a broadcast join, what is the threshold, and when should you avoid one?

**A.** In a broadcast join, the driver collects the small table, ships one copy to every executor, and each executor joins its partition of the big table against the local copy — the big side never shuffles, and there is no sort at all. Spark does this automatically when one side’s estimated size is below `spark.sql.autoBroadcastJoinThreshold`, which defaults to **10 MB** (the hard cap for the broadcast side is 8 GB). You can force it with `F.broadcast(df)` or a broadcast hint when you know better than the statistics.

When to avoid it, which is the part interviewers want: when the “small” side isn’t actually small after filters and joins compound — every executor holds a full copy, so 50 executors × 500 MB is real heap pressure and can OOM; when several big broadcasts run concurrently in the same query; and when the broadcast build phase delays the join start for no benefit. I check the *estimated physical size*, not row count — a million-row narrow dimension can be 20 MB, a thousand-row wide one can be gigabytes.

**Hook.** Small table to every executor, big side never moves; default 10 MB, watch heap when forcing.

#### Q38 · How Spark picks a join strategy (★ AMX · ARP)

**Q.** How does Spark decide which physical join to run? Walk through the decision.

**A.** I draw this decision tree, because it forces me to say the whole logic out loud:

```text
equi-join?  (keys compared with =)
├── one side < 10 MB            → BroadcastHashJoin   (no shuffle, no sort)
├── one side fits per-partition  → ShuffledHashJoin    (shuffle, no sort — cheaper)
└── otherwise                   → SortMergeJoin       (shuffle both + sort both)
non-equi (>, <, arbitrary condition) → BroadcastNestedLoopJoin (last resort — O(n×m))
```

First question: is it an **equi-join** — is the condition `a.key = b.key`? Only equi-joins can hash or merge on keys. If one side is small — under the 10 MB threshold (Q37) — the answer is a **BroadcastHashJoin**: copy the small side everywhere and probe locally. If both sides are large but one is small enough *per partition* after shuffling, Spark can choose **ShuffledHashJoin**: shuffle both sides by key, build a hash table of the smaller side per partition, probe with the larger — it skips the expensive sort. Otherwise it falls back to **SortMergeJoin**: shuffle both sides, sort both sides by key, merge — the most robust choice because it spills gracefully when memory runs out.

Non-equi conditions can’t hash or merge on keys, so Spark is left with **BroadcastNestedLoopJoin** — comparing every row against every other row — which is why a stray non-equi join on big tables is a performance emergency. The modern wrinkle worth adding: **AQE** can change the decision at runtime, converting a planned sort-merge into a broadcast once it measures the true post-filter size (Q42).

**Hook.** Equi and small → broadcast; equi and large → hash or sort-merge; non-equi → nested loop, avoid.

#### Q39 · Broadcast hints and worker memory (EY)

**Q.** You used a broadcast hint on a join. How does it affect worker memory, and what goes wrong?

**A.** A broadcast hint tells Spark: ignore your size statistics, broadcast this side anyway. The cost model to explain: the driver collects the table and every **executor holds a complete copy** for the lifetime of the join. So the memory consumed is the table size × executor count — a 1 GB table on 40 executors is 40 GB of cluster memory spent on copies. What goes wrong follows directly: heap pressure on the executors, OOMs if several big broadcasts run in the same query or concurrently with caching (which shares the same unified pool, Q22); and the join stage doesn’t even start until the whole table has been collected and shipped, so a slow broadcast delays everything downstream.

The fix when it goes wrong: raise executor memory *only if* the broadcast is genuinely justified; otherwise remove the hint and let AQE decide at runtime with real sizes (Q42) — which is the modern answer, because AQE broadcasts exactly when the post-filter side is truly small and never guesses.

**Hook.** Broadcast = full copy per executor; size × executors of heap, plus a build delay.

#### Q40 · Data skew — detect and fix (★★ DB · LTM · AMX · ARP · EY)

**Q.** What is data skew? How do you detect it, and what are your options to fix it?

**A.** Data skew means the key distribution is lopsided: one key (one country, one merchant, one null) appears vastly more often than the rest, so after a shuffle one partition receives most of the data. Everything else finishes fast and the whole stage waits on that one straggler task — often while it spills to disk.

**Detection:** in the Spark UI stage detail, the *max* task time is many multiples of the median; the summary shows one partition holding far more shuffle-read bytes than the others; sometimes spill is concentrated on that single task. That pattern — one straggler, everyone else done — is the fingerprint of skew.

**Fixes, in the order I try them:** first, **AQE skew join handling** — Spark 3.x detects skewed partitions and splits them automatically, zero code (Q41). If I need control or AQE is off, **salting** — spread the hot key across N salted sub-keys so no single task owns it (Q130). If the skewed side’s partner table is small, **broadcast it** and the shuffle disappears. Otherwise: **isolate the hot keys** — join the top-N keys separately with a broadcast, and the long tail with a normal join; or raise `spark.sql.shuffle.partitions` for that one stage. A null-key skew has a special fix: filter or coalesce null keys *before* the shuffle so they don’t pile onto one partition (they all hash to the same place).

**Hook.** One straggler task = skew; split it, salt it, or remove the shuffle.

#### Q41 · Skew join in Spark 3.x without AQE (★ EY · LTM)

**Q.** How do you handle a skew join in Spark 3.x? What does AQE do, and what if you can’t use it?

**A.** The modern first answer is **AQE** — Adaptive Query Execution, on by default in Spark 3.x. Between stages it has the real row counts and partition sizes, so `spark.sql.adaptive.skewJoin.enabled` detects partitions whose shuffle-read size exceeds the median by a configured factor and **splits them automatically** into sub-partitions, joining each piece against the corresponding (duplicated) slice of the other side. Zero code, zero config in most cases — so the honest interview order is: try AQE first.

If AQE is disabled (legacy platform, a policy, or a case it doesn’t cover), the manual toolbox: **salting** — add a random salt column to the big table, replicate the small side across all salt values, join on key+salt so the hot key spreads over N tasks (full pattern in Q130); **broadcast** the opposite side if it genuinely fits in memory, which removes the shuffle causing the skew; or for a milder case, raise `spark.sql.shuffle.partitions` just for that stage so the hot key at least shares partitions with fewer other keys. And the targeted variant: pull the top few hot keys into a **separate join**, handle them with a broadcast, and let the long tail use the normal join.

**Hook.** AQE splits skewed partitions for free; without it — salt, broadcast, or isolate the hot keys.

#### Q42 · AQE (★★ NAG · LTM · ARP)

**Q.** What is Adaptive Query Execution? What are its three main capabilities?

**A.** AQE is Spark 3’s runtime re-optimizer. The key idea: a normal plan is fixed *before* execution using *estimated* statistics, but AQE re-plans **between stages**, when it finally has *actual* row counts and partition sizes from the shuffle it just ran. Estimates are often wildly wrong — filters that were supposed to keep 10% of rows sometimes keep 0.1% — so letting the plan adapt to reality is a large win.

Its three headline capabilities. **Partition coalescing:** instead of blindly producing 200 tiny shuffle partitions, AQE merges contiguous small ones into fewer, sensibly-sized partitions — eliminating task overhead on the reduce side. **Join strategy conversion:** a join planned as SortMergeJoin because the small side *looked* big is converted to a BroadcastHashJoin once AQE measures the post-filter side at, say, 5 MB — my go-to example to tell in interviews. **Skew handling:** oversized partitions are detected by comparing against the median and split automatically (Q41).

Worth adding: AQE also switches a hash join to sort-merge when memory turns out tighter than planned, and it trims unused shuffle partitions entirely. Enable with `spark.sql.adaptive.enabled=true` (default on since Spark 3.2).

**Hook.** Plan with estimates, re-plan with facts: coalesce, convert, split.

#### Q43 · Predicate pushdown and column pruning (NAG)

**Q.** What are predicate pushdown and column pruning? How can you prove they happened?

**A.** **Predicate pushdown** means Spark moves the filter condition as close to the data source as possible, so rows are eliminated *where they live* rather than shipped into the cluster first. With Parquet, the filter is evaluated against each file’s (and row group’s) min/max statistics — files that can’t match are never opened (data skipping); with JDBC, the WHERE clause is translated into SQL sent to the source database; with Delta, statistics in the transaction log let whole files be skipped. **Column pruning** is the partner optimization: because the plan knows which columns you actually select, the scan reads only those column chunks from columnar files — a 3-column query on a 60-column table reads roughly 5% of the bytes.

**Proof, which is what earns the marks:** run `df.explain()` and look at the physical plan — the Filter appears *below* the FileScan, and the scan lists `PushedFilters: [>= ts]` plus a `ReadSchema` containing only the selected columns. If the Filter sits *above* the scan, nothing was pushed (typical when the condition isn’t expressible in the source, like a Python UDF).

**Hook.** Filter where the data lives, read only the columns you named — check PushedFilters in explain().

#### Q44 · Photon vs AQE (ARP)

**Q.** Photon vs AQE — what’s the difference?

**A.** They operate at completely different layers, which is the crisp way to answer. **AQE** is an *optimizer*: it changes **which plan runs** — coalescing partitions, switching join strategies, splitting skewed ones — decisions made between stages using runtime statistics. **Photon** is an *engine*: it changes **how each operator runs** — a vectorized, C++ implementation of the scan, join, aggregation and shuffle operators that processes data in CPU-cache-friendly batches instead of JVM bytecode, dramatically faster on large scans, joins and aggregations.

So they stack rather than compete: AQE decides the plan, Photon executes it faster. On Databricks, both are typically on — AQE by default in Spark 3, Photon with a Photon-enabled runtime (and it matters most for SQL/DataFrame workloads; Python UDFs still drop into Python regardless). A good closing note: because Photon accelerates scan-heavy and join-heavy SQL, I think of AQE as “smarter” and Photon as “faster” — you want both.

**Hook.** AQE chooses the plan; Photon is the engine that runs it — stack them.

#### Q45 · Bloom filters (AMX)

**Q.** What is a bloom filter, and where does Spark use it?

**A.** A bloom filter is a probabilistic set-membership test: given a key, it answers “definitely not in the set” or “possibly in the set” — using a small fixed amount of memory and constant time. It can give false positives (says *maybe* when it isn’t there), but **never false negatives** (never says *no* when it is there). That asymmetry is what makes it safe for query optimization: anything it rejects can be skipped with total confidence, and the occasional false positive just means a file is read unnecessarily — not a wrong answer.

Where it helps: in joins and filters, Spark can test the join keys (or filter values) against a bloom filter built from the other side, and skip entire files or partitions whose keys cannot possibly match — file skipping without reading file footers. Databricks applies bloom-filter-style skipping in query planning for large tables with selective joins.

The memorable size comparison: hashing a million keys into a bloom filter takes on the order of a few megabytes, versus a full hash set that would take tens — and lookup stays O(1) regardless of set size.

**Hook.** “Definitely absent” in tiny memory; false positives OK, false negatives never.

#### Q46 · Small file problem (★★ EY · LTM · ARP)

**Q.** What is the small file problem, and how do you solve it?

**A.** It’s what happens when a table accumulates thousands of tiny files — a pipeline writing every 5 minutes, an over-partitioned layout, or years of accumulating appends. Each tiny file is cheap alone, but a query over the table must open, read a footer from, and schedule a task for *every* file — so you pay fixed per-file overhead (listing, metadata, file-open, task scheduling) thousands of times, while each task processes almost no data. The driver bogs down on metadata, executors spend more time scheduling than computing, and Parquet row-group compression stays poor because each file is too small to build good dictionaries (Q28).

**Solutions:** on Delta, **OPTIMIZE** compacts small files into ~1 GB targets — I schedule it after heavy ingestion windows; Databricks also offers **auto-compaction** right after a write, and **optimized writes** that compact within a shuffle at write time. Preventively: don’t over-partition (Q51), write larger batches less frequently where latency allows, and use Auto Loader which handles file compaction for streaming loads. Rule of thumb I quote: aim for files in the 128 MB–1 GB range.

**Hook.** Thousands of tiny files = per-file overhead × thousands; OPTIMIZE and coarser writes fix it.

#### Q47 · Driver OOM vs executor OOM (★ ACC · AMX)

**Q.** How do you distinguish a driver OOM from an executor OOM, and what causes each?

**A.** You distinguish them by *where* the error surfaces: a driver OOM kills the application itself with a `java.lang.OutOfMemoryError` on the driver, and the Spark UI dies with it; an executor OOM shows as failed tasks, lost executors, or container kills (YARN reports the exit), while the driver stays alive and the job eventually fails on task retries.

**Driver OOM causes:** anything that pulls distributed data into one process — `collect()` or `toPandas()` on a large DataFrame (Q58), building a giant broadcast table, `coalesce(1)`-style patterns that funnel through a single task, or an action on a huge result. Fixes: aggregate or limit before collecting, write to storage instead of collecting, raise driver memory, let the broadcast be smaller.

**Executor OOM causes:** shuffle or aggregation data exceeding execution memory (spill saves you until it doesn’t), one giant skewed partition, caching too much in the unified pool (Q22), or a UDF holding too much state. Fixes: salt or split the skew, broadcast joins to remove shuffles, raise executor memory and `memoryOverhead` (the PySpark one — Q54), cache less, fewer cores per executor so fewer tasks share a heap.

**Hook.** Driver OOM = data pulled to one place; executor OOM = one partition or one heap overwhelmed.

#### Q48 · UDF efficiency (★ EY · DE)

**Q.** Why are Python UDFs slow in PySpark? How do Pandas UDFs fix it?

**A.** A regular Python UDF is a black box to Catalyst. Spark cannot look inside the function, so it can’t optimize it, push it down, or codegen it. Worse is the mechanics: each row must be serialized (pickled) in the JVM, shipped to a Python worker process, executed row by row in Python, and the result pickled back — per **row**. That serialization round-trip dominates the runtime and often makes a UDF pipeline an order of magnitude slower than native expressions.

**Pandas UDFs** (vectorized UDFs, `@pandas_udf`) fix the transport: Apache Arrow batches many rows into a columnar block, ships the *batch* to Python once, and the function operates on a `pandas.Series` — vectorized NumPy/Pandas operations on whole columns at once. The per-row serialization cost essentially disappears. A scalar Pandas UDF typically runs 10–100× faster than the row-at-a-time equivalent.

The discipline I state: **built-ins first** — `F.when`, `F.substring`, regex functions all run inside the JVM, optimized by Catalyst; Pandas UDF second, for genuinely custom logic; row UDFs last resort. Mention `mapInPandas` and `applyInPandas` for the batch-level variants (Q149).

**Hook.** Row UDF = pickle per row; Pandas UDF = Arrow per batch; built-in = never leaves the JVM.

#### Q49 · UDF vs Pandas UDF vs built-ins (DE)

**Q.** UDF vs Pandas UDF vs built-in functions — compare them and state your preference order.

**A.** **Built-ins** are JVM-native expressions: Catalyst sees them, optimizes around them, codegen compiles them, and they participate in predicate pushdown and column pruning. They are always the fastest and the first choice — and between them, `F.when(...)` chains handle most “custom” logic people reach for.

A **Python UDF** is your own Python function applied row by row: total flexibility, but Catalyst is blind to it, and every row pays the pickle round-trip to a Python worker (Q48) — the slowest option by far.

A **Pandas UDF** is the middle path: the function still runs in Python, but Arrow ships whole column *batches*, and the function works on `pandas.Series` with vectorized operations. Near-JVM throughput for logic built-ins genuinely can’t express — a hashing scheme from a vendor library, a model call (Q147), a proprietary parser.

My stated preference order: built-in → SQL expression → Pandas UDF → row UDF, and I write that order into code review comments too.

**Hook.** Built-in beats Pandas UDF beats row UDF; Arrow is what makes the middle one viable.

#### Q50 · Partitioning vs Z-Order vs Liquid Clustering (★★ HM · ARP · PWC · LTM)

**Q.** Compare physical layout options: partitioning, Z-ORDER, and Liquid Clustering. How do you choose?

**A.** **Partitioning** (`PARTITIONED BY`) physically splits data into directories by a column — `date=2026-12-28/`. It gives the strongest pruning for a **single coarse filter column** with low cardinality — a date or a region. But it’s rigid: the layout is fixed at creation, high-cardinality columns explode into thousands of tiny directories (Q51), and rewriting data across partitions makes MERGE expensive.

**Z-ORDER** (`OPTIMIZE ... ZORDER BY`) co-locates rows with similar values across *multiple* columns within the files — a space-filling curve interleaves the sort keys, so a query filtering on `customer_id AND date` skips most files without either column needing to be the partition key. It’s applied at OPTIMIZE time, so it rewrites data on schedule and doesn’t change the directory layout.

**Liquid Clustering** is the modern Databricks answer: `CLUSTER BY` on chosen keys, and clustering happens **incrementally as data arrives** — no full rewrite, no rigid directory layout, keys can be changed later, and it self-tunes file sizes. You get multi-column data skipping with the write-time cost spread out.

**How I choose, as a rule I can say out loud:** one big, coarse, always-filtered column and very high volume → partition by it. Multiple or evolving filter columns, or a table that grows continuously → Liquid Clustering (or Z-ORDER on older DBR). And never partition on high-cardinality columns.

**Hook.** Partition = one coarse key, Z-order = many keys at optimize time, liquid = many keys incrementally.

#### Q51 · High-cardinality partition column (LTM · PWC)

**Q.** Why is partitioning by a high-cardinality column (like salary or exact location) a bad idea?

**A.** Partitioning creates one directory per distinct value of the column. That is perfect for `date` — a few thousand values over a decade, each directory big and uniformly filtered. It collapses for high-cardinality columns: partition a million-customer table by `salary` and you create tens of thousands of directories, each holding a handful of tiny files. Every one of the small-file problems follows (Q46): the listing cost alone — walking the directory tree and reading each file’s metadata — can exceed the actual data read; each tiny file becomes its own small task; Parquet compression suffers because files are too small for good row groups (Q28); and writes slow down because each row’s target directory must be resolved per value.

And the kicker: the pruning benefit is nearly zero, because queries rarely filter on exact salary values anyway. So you pay all the cost for none of the benefit. **The fix:** partition only on low-cardinality, frequently filtered columns (date, region); for high-cardinality filter columns use **Z-ORDER or Liquid Clustering** instead — they co-locate similar values *within* files rather than exploding the directory tree (Q50).

**Hook.** Partition by what has few values and is always filtered; everything else gets clustered, not partitioned.

#### Q52 · Data skipping vs a traditional index (EY)

**Q.** How does Delta Lake data skipping differ from a traditional database index?

**A.** A traditional index is an explicit data structure — a B-tree mapping every key value to its row location. It is precise (row-level), but it costs real storage, must be maintained on every write, and slows down inserts and updates. Delta Lake deliberately does not have anything like that. Instead, every data file’s statistics — **min, max and null counts per column** — are recorded in the transaction log when the file is written. At query time, Spark compares the WHERE predicates against those per-file statistics and **skips whole files** that cannot possibly contain matching rows.

So the trade-off: data skipping is *approximate* — a file whose min/max range overlaps the predicate still gets read even if no row matches — and it is *file-level*, not row-level. In exchange it is nearly free: no separate structure, no maintenance job, stats are captured automatically during the write, and clustering (Z-order/liquid) makes the ranges tight enough that skipping is very effective in practice.

**Hook.** No index to maintain — per-file min/max stats in the log; approximate but free.

#### Q53 · Dynamic partition pruning (NEW)

**Q.** What is dynamic partition pruning, and when does it kick in?

**A.** Classic partition pruning is static: a literal filter like `date = '2026-12-28'` lets the planner skip partitions at plan time. **Dynamic** partition pruning handles the case where the filter comes from *another table* through a join — a star-schema pattern: filter the fact table on the dimension’s attribute, with no literal date in sight.

Example: `sales JOIN store_dim ON sales.store_id = store.id WHERE store.region = 'West'`. The planner cannot know at plan time which `date` partitions of `sales` to read. With DPP, Spark takes the filter result from the dimension side (stores in the West), and at **runtime** derives the effective partition values for the fact table, pruning fact partitions that no surviving store could populate. The big fact scan shrinks from “all partitions” to “partitions that could contain West-region stores.”

The conditions to name, because interviewers test them: it kicks in on a partitioned fact table, joined by an equi-join to a dimension, with a selective filter on that dimension. Enabled by default in Spark 3 via `spark.sql.optimizer.dynamicPartitionPruning.enabled`.

**Hook.** The dimension’s filter prunes the fact’s partitions at runtime — star-schema joins stop scanning history.

#### Q54 · Spill and GC tuning (NEW)

**Q.** A job is spilling heavily and GC time is high. How do you tune it?

**A.** First, what’s happening. **Spill** means an operator — shuffle write, sort, aggregation, window — needs more execution memory than it has, so it writes data to local disk mid-operation and reads it back. Some spill is normal; heavy spill means memory and partition sizing are wrong, and the disk round-trips now dominate runtime. You see it in the Spark UI as “spill (memory/disk)” bytes on stages and tasks. **High GC time** means the JVM heap is churning — too many short-lived objects, a heap that’s too full, or too many tasks sharing one executor; beyond ~10% of task time it’s a real problem.

**Tuning sequence I give:** (1) raise executor memory — but note the sweet spot is moderate executors, 4–8 cores, 8–16 GB; one fat executor makes GC worse, not better; (2) raise `memoryOverhead` — roughly 10–20% of executor memory, more for Python-heavy jobs, since PySpark workers live outside the JVM heap (Q22); (3) fewer cores per executor — fewer concurrent tasks per heap means less pressure; (4) G1GC (`spark.executor.defaultJavaOptions=-XX:+UseG1GC`) for large heaps; (5) fix the partitioning itself — more, smaller shuffle partitions reduce per-task memory needs, and AQE coalescing balances them (Q42); (6) reduce what the operator holds: filter and aggregate before the shuffle, cache only what fits.

**Hook.** Spill = execution memory short; fix memory shape, partitions, and what enters the shuffle.

#### Q55 · Cluster sizing for 1 TB/day (NEW)

**Q.** How would you size a cluster to process 1 TB per day, and what partition count does that imply?

**A.** I work it backwards in two steps. **Step 1 — partitions.** Spark reads a splittable format at roughly 128–200 MB per partition (Q17). 1 TB ≈ 1,000,000 MB → about **5,000–8,000 partitions** post-read. That is the task parallelism ceiling for the first stage: a cluster needs roughly enough *cores* to chew through that many tasks inside the SLA, and the shuffle stages need `spark.sql.shuffle.partitions` in a similar ballpark (or AQE to coalesce them sensibly).

**Step 2 — executors.** Moderate executors, not fat ones: 4–8 cores × 8–16 GB each. Total cores needed = work ÷ time: if the whole pipeline must finish in 2 hours and each core processes ~15–20 MB/min through the transforms, that’s roughly 80–150 cores, i.e., 15–30 executors plus driver. I then **run, measure, right-size**: real stage timings beat any formula — the Spark UI tells me if tasks are too small (milliseconds each → too many partitions) or the window is missed.

And the Databricks-specific close: this would be a **job cluster** with tight autoscaling bounds (min low, max at the SLA-driven estimate), so idle minutes don’t burn budget (Q56).

**Hook.** 1 TB → 5–8K partitions → 80–150 cores for a 2-hour SLA → job cluster, measure, adjust.

#### Q56 · Cost optimization (★ AMX · ACC)

**Q.** How do you optimize Databricks costs without hurting performance?

**A.** The biggest lever is cluster *type*. Scheduled pipelines run on **job clusters**, not all-purpose clusters — job compute is billed at a lower DBU rate and terminates when the run ends, so you never pay for idle interactive capacity. On top of that: **autoscaling with tight bounds** — a low minimum so quiet periods cost little, a maximum set by the SLA math (Q55), so scaling never runs away; **spot capacity** for fault-tolerant Spark work (retries make spot interruptions survivable), with on-demand fallback for strict deadlines.

Second lever: **run less.** Cache what multiple actions reuse (Q20), keep incremental loads truly incremental instead of full re-scans (Q67), OPTIMIZE on a schedule rather than continuously, and let Photon shorten runtimes — a faster job is a cheaper job, even at a slightly higher DBU rate. Third lever: **right-size everything** — modest drivers for orchestration-heavy jobs, appropriate executor memory (an over-sized executor is pure waste), and pruning what enters shuffles so wall-clock time shrinks.

The monitoring habit that proves you take cost seriously: watch **DBU consumption per pipeline** in the system tables, tag resources so costs are attributable to teams, and review the top-3 spenders monthly.

**Hook.** Job clusters + tight autoscaling; do less work (cache, incremental, prune); measure DBUs monthly.

#### Q57 · Reading a query plan (NEW)

**Q.** How do you read a Spark query plan? Which operators tell you what?

**A.** I read `explain()` output **bottom-up**, because the bottom of the physical plan is what executes first — the scans — and problems found there multiply upward. The vocabulary I look for: `Exchange` is a **shuffle** — every Exchange is a stage boundary and a cost center, so I check how many rows and bytes it carries and whether it should exist at all. The **join operators** tell me the strategy: `BroadcastHashJoin` (small side copied — good), `SortMergeJoin` (both sides shuffled and sorted — check whether one side was actually broadcastable), `ShuffledHashJoin`, and the dreaded `BroadcastNestedLoopJoin` (a non-equi join — an emergency on big tables, Q38). `FileScan` shows the `PushedFilters` and `ReadSchema` — proof of predicate pushdown and column pruning (Q43). The long `*(N)` codegen bars mean whole-stage codegen is active (Q11).

For skew, the plan alone isn’t enough — I cross-check the stage detail in the Spark UI: max-vs-median task time and spilled bytes per task (Q40). A concrete narrative I keep ready: “the plan showed a SortMergeJoin with a 400M-row Exchange on one side; the UI showed one task reading 80% of the shuffle bytes — skew, fixed by salting.”

**Hook.** Bottom-up: Exchange = shuffle, join operator = strategy, FileScan = pruning proof.

#### Q58 · collect()/toPandas() danger (NEW)

**Q.** Why are collect() and toPandas() dangerous? What do you do instead?

**A.** Both move the **entire DataFrame** from the distributed executors into the **single, limited memory of the driver** — `collect()` as a list of Row objects, `toPandas()` additionally materializing a full pandas DataFrame (and by default, without Arrow, row by row). Two failure modes: a driver **OOM** if the data exceeds driver memory, and even when it fits, the transfer is serialized through one process — effectively single-threaded, often slower than just processing the data in Spark.

What I do instead: **aggregate before collecting** — a `groupBy` result of a few thousand rows is perfectly safe to collect; **`limit(n)`** or `take(n)` when I just need samples; **write to storage** and let a BI tool or downstream job consume the distributed copy; and `toPandas()` **only after** the data has been reduced — and with Arrow enabled (`spark.sql.execution.arrow.pyspark.enabled=true`) so the transfer is vectorized. In review I flag any bare `collect()` or `toPandas()` on a raw source table as a defect.

**Hook.** Collect pulls everything into one process — reduce first, or don’t collect.

#### Q59 · Speculative execution (NEW)

**Q.** What is speculative execution, and when does it help or hurt?

**A.** Speculative execution attacks **stragglers** — tasks that run far slower than their siblings without failing. When enabled (`spark.speculation=true`), Spark watches running tasks; once a task is an outlier (beyond a fraction of the median, configurable), it launches a **duplicate** of it on another executor. Whichever copy finishes first wins; the rest are cancelled. The classic causes it fixes are *machine* problems: a dying disk, a misbehaving node, a contended network — the duplicate lands on healthy hardware and finishes in normal time.

**When it hurts — the important part:** if slowness is caused by **data skew**, the straggler task is slow because it *owns a huge partition* (Q40). Speculation duplicates that exact huge task, doubling the work and memory on the very partition that’s already the bottleneck — it makes skew worse while masking the symptom. It’s off by default for exactly this reason.

My rule: enable it only for workloads with known node-flakiness and balanced partitions; if the UI shows skew-shaped stragglers, fix the skew instead (Q40, Q41).

**Hook.** Re-run stragglers on healthy nodes — great for bad machines, terrible for skew.

#### Q60 · Expensive query in Databricks (★ DB)

**Q.** A query on Databricks is expensive/slow. How do you analyze and fix it?

**A.** I start from the **query profile** (or the SQL tab in the Spark UI), which shows per-operator rows, time and bytes — then ask four questions in order. **What was scanned?** If scanned bytes are close to table size, pruning failed: check the WHERE clause hits a partition/pruning column, and whether the table needs Z-ORDER or Liquid Clustering on the actual filter columns (Q50). Is the layout riddled with small files that OPTIMIZE should compact (Q46)? **What moved?** Shuffle rows and bytes per Exchange — a big shuffle means either a join that should have been broadcast (check the plan, Q57), a wide operation applied before filtering, or skew concentrating rows in one partition. **What fit in memory?** Spill bytes per operator — heavy spill means the memory shape is wrong (Q54). **What ran repeatedly?** The same aggregate recomputed by every dashboard refresh is a materialized-view case — precompute it.

Then fixes in cost order: fix the layout (cluster/OPTIMIZE on filter columns) → prune and filter earlier → broadcast or rewrite the join → materialize repeated aggregations. I re-measure after each change — the profile before/after is the evidence.

**Hook.** Profile: scanned bytes, shuffle bytes, spill, repetition — fix layout first, then joins, then caching.

### Theory: Delta Lake, incremental loads, SCD, streaming and medallion (Q61–83)

#### Q61 · Delta ACID and the _delta_log (★★ DB · PWC · ARP)

**Q.** How does Delta Lake provide ACID guarantees on top of Parquet? Explain the _delta_log, commits and optimistic concurrency.

**A.** I draw this first, because the whole answer hangs off it:

```text
table/
├── _delta_log/
│   ├── 00000000000000000000.json   ← commit 0: add/remove file entries + stats
│   ├── 00000000000000000001.json   ← commit 1 ...
│   └── _last_checkpoint            ← parquet snapshots of the log
└── part-0000-….parquet             ← the actual data files (immutable)
```

A Delta table is Parquet data files plus a **transaction log** — the `_delta_log` directory. The key insight: **data files are never modified**. A write produces new Parquet files and then commits a JSON file to the log (version 0, 1, 2 …) listing exactly which files it **added** and which it logically **removed**, along with per-file statistics. That commit is the atomic unit: it either lands in the log (write visible) or it doesn’t (write never happened) — that is the **A** in ACID, implemented as a write-ahead log. A table read at any moment is just “all files still referenced by the current log version” — which is also how time travel works for free: version 5 is simply the log replayed up to commit 5.

For concurrent writers, Delta uses **optimistic concurrency**: writers don’t lock; they proceed and attempt to commit. If two commits conflict (both rewrote the same file set), the later one retries on the new snapshot; readers are never blocked — they read a consistent snapshot of the committed version. The `_last_checkpoint` mechanism periodically snapshots the log into Parquet so long histories don’t require replaying thousands of tiny JSON files.

**Hook.** Immutable data files + an atomic append-only log of adds/removes — the log *is* the table.

#### Q62 · Delta tables vs plain Parquet (ARP)

**Q.** What do Delta tables give you over plain Parquet? What do they cost?

**A.** Plain Parquet files give you fast columnar reads — but no coordination. Multiple writers can corrupt each other, concurrent readers see half-written states, there’s no way to update a row without rewriting files, and nothing records what the table looked like yesterday. Delta adds a transaction log on top of those same Parquet files (Q61), and that log unlocks: **ACID transactions** — safe concurrent writers and consistent reads; **time travel** — query or restore any historical version; **MERGE/UPDATE/DELETE** — row-level changes rewritten as file-level operations; **schema enforcement and evolution** — a mismatched write fails instead of corrupting, additive changes are a flag away (Q66); and **file-level statistics** in the log for data skipping (Q52), which plain Parquet directories lack entirely.

The costs are modest and manageable: transaction-log overhead on every write (small, but real at very high write frequencies), VACUUM hygiene so the log and retired files don’t accumulate forever (Q63), and a tiny latency on each commit. On Databricks the calculation is one-sided — Delta is the default, and I’d only reach for plain Parquet for a one-off export to an external system.

**Hook.** Same Parquet underneath; the log adds ACID, time travel, MERGE and enforcement for almost nothing.

#### Q63 · VACUUM (★★ DB · ARP)

**Q.** What does VACUUM do in Delta Lake? What are the risks and best practices?

**A.** Every Delta write leaves orphaned files behind: an UPDATE or MERGE writes new files and logically removes old ones, but the old Parquet files stay on storage — time travel needs them, and they keep the log valid for readers still on old snapshots. **VACUUM** physically deletes data files that are **no longer referenced by the current table version** *and* are **older than the retention period** — **7 days by default** (`delta.deletedFileRetentionDuration`).

**Risks and practices I state explicitly:** time travel **breaks past retention** — after a VACUUM, `VERSION AS OF` older than 7 days fails, because the files are gone; `VACUUM 0` (zero retention) deletes *everything* unreferenced immediately — an emergency-only move, never in a normal job, since it also breaks in-flight readers and any pending snapshot; and VACUUM always starts with **`DRY RUN`** in my workflow — it reports what would be deleted and how many bytes would be reclaimed, and I check that number before committing to the real run. Storage hygiene pattern: a scheduled monthly VACUUM with default retention, after verifying no downstream process reads very old versions.

**Hook.** VACUUM reclaims unreferenced files older than retention (7 days); DRY RUN first, never zero.

#### Q64 · OPTIMIZE and Z-ORDER (★ DB)

**Q.** What do OPTIMIZE and Z-ORDER do in Delta, and when do you run them?

**A.** **OPTIMIZE** is compaction: it takes a table fragmented into many small files (from frequent small appends or MERGE churn) and rewrites them into **~1 GB targets**, updating the log so readers see one consistent version. Without it, every query pays the small-file tax (Q46) — listing, opening and task-scheduling thousands of tiny files.

**Z-ORDER** runs *as part of* OPTIMIZE: `OPTIMIZE orders ZORDER BY (customer_id, order_date)`. Instead of just compacting in arrival order, it lays rows out along a **space-filling curve** across the listed columns, so rows with similar values on *all* of those columns land in the same files. That tightens each file’s min/max statistics, which multiplies data-skipping effectiveness (Q52) — a query filtering on `customer_id` and `order_date` together skips most files. Two or three most-filtered columns is the sweet spot; adding more dilutes the clustering.

**When I run them:** after heavy small-file ingestion windows (post-Auto-Loader bursts), after high-churn MERGE workloads, and on a schedule for big queried tables — but not constantly, because OPTIMIZE rewrites data and costs IO. On modern Databricks I’d consider **Liquid Clustering** instead (Q50), which achieves the same skipping incrementally at write time.

**Hook.** OPTIMIZE compacts to ~1 GB; ZORDER co-locates similar multi-column values so skipping bites.

#### Q65 · Deletion vectors (EY)

**Q.** What are deletion vectors, and why do they make MERGE/DELETE/UPDATE much cheaper?

**A.** The classic Delta cost problem: data files are immutable (Q61), so even deleting a single row meant **rewriting the whole Parquet file** it lived in — a 1-row delete on a 1 GB file cost 1 GB of read and write. **Deletion vectors** break that trade-off: instead of rewriting the file, the delete or update writes a small side file (a RoaringBitmap) that marks exactly which row positions are invalidated. The original data file stays untouched.

**Reads** apply the vector as a filter while scanning — rows flagged in the bitmap are skipped, so results are exactly correct, just with a tiny per-file overhead. **Compaction** (OPTIMIZE) eventually rewrites files fully and the vectors are cleared, so the side files don’t accumulate forever. The win is on **write cost**: MERGE and CDC-style workloads — update a few thousand rows in a billion-row table — become cheap, because unchanged files are not rewritten.

Status worth knowing: deletion vectors are **on by default in recent Databricks Runtimes**, which is why I call them “a big deal for CDC workloads” (Q71).

**Hook.** Delete marks a bitmap, not a file rewrite — reads skip flagged rows, OPTIMIZE clears the bitmap.

#### Q66 · Schema drift (★ WIP · ARP · EY)

**Q.** What is schema drift? How do you prevent it, and how do you handle it when it happens?

**A.** Schema drift is when the source’s schema changes without warning — a new column appears, a type changes, a column goes missing — and the pipeline either breaks or, worse, silently mishandles data. My defense has two layers. **Prevention at the boundary:** explicit schemas on every read (Q31) and Delta’s **schema enforcement** on every write — a DataFrame that doesn’t match the table’s schema *fails the write* rather than corrupting the table. That turns silent drift into a loud, immediate failure, which is exactly what you want: drift should be a deliberate decision, never an accident.

**Handling, deliberately, when a change is legitimate:** for **additive** changes — a new column arrives — `mergeSchema=true` lets the target evolve, keeping old rows null-padded for the new column. For anything else — type changes, renames, drops — I don’t auto-evolve: the event is quarantined or the job fails with a clear message, an owner reviews, and the table is altered explicitly with a data fix. I add an **alert on contract changes** — compare source schema against the expected schema each run and alert on any diff, so the team hears about drift before consumers do. The one-sentence principle: never let drift silently auto-evolve a production table.

**Hook.** Enforcement makes drift loud; mergeSchema for additions only; a human decides the rest.

#### Q67 · Incremental loading strategies (★★ DB · ACC · HM · PWC · ARP)

**Q.** What strategies exist for incremental loading? Compare watermark columns, Auto Loader, Change Data Feed and MERGE.

**A.** The goal is the same for all of them: load only what changed, and land it correctly. **Watermark-column loading** is the classic: track the max `updated_at` (or max `id`) from the last run, next run pulls `> watermark`. Simple and universal — but it depends on the source telling the truth: it misses late-arriving updates if rows can be updated with older timestamps, and it breaks when the source has no reliable audit column (Q68). **Auto Loader** is the answer for *files*: an incremental, exactly-once streaming reader that discovers new files in a directory (listing mode or file-notification mode), handles millions of files, and evolves schemas. It tracks its own progress in a checkpoint, so nothing is double-loaded. **Change Data Feed (CDF)** is the answer for *Delta-to-Delta*: the source table exposes row-level changes — inserts, updates, deletes with change type and commit version — so the consumer reads only the change sets. It solves the watermark problem completely, including deletes, which no timestamp column can express. **MERGE** is not a loading strategy but the landing engine: whatever the source of increments, the upsert by business key (Q134) is what makes the load idempotent and correct.

My default stack, stated as a rule: files → Auto Loader; Delta source → CDF; database with an honest audit column → watermark; and MERGE at the target in every case.

**Hook.** Watermark if the source is honest, Auto Loader for files, CDF for Delta — MERGE lands them all.

#### Q68 · Incremental load without a watermark column (★ ARP)

**Q.** You need incremental loads but the source has no updated_at / watermark column. What do you do?

**A.** First, look for a **surrogate**: a monotonically increasing `id` works as a watermark if inserts are appended in order — `max(id)` from the last load defines the next slice. That is the cheapest fix and I try it first.

If nothing reliable exists, the options in order of preference: **hash comparison** — pull a cheap key + hash-of-row for each partition, compare against the last snapshot’s hashes, and load only changed keys; heavier, but it also catches updates, which a watermark misses anyway. **Full copy + MERGE** — when the source fits, just extract everything and `MERGE` by key; the merge does the incremental work, deduplicating unchanged rows, and the load is idempotent by construction (Q69). **CDF**, if the source happens to be a Delta table already — then the change feed solves it directly (Q71). And **event-driven triggers** — ask the source system to notify (or write a manifest of changed keys) on change; sometimes the cleanest answer is at the source, not in the pipeline.

The principle I close with: a watermark is an optimization, not a requirement — correctness comes from the MERGE at the target; the source strategy only decides how much data I have to carry.

**Hook.** No watermark → id, hash-compare, full-copy-and-MERGE, or CDF; MERGE keeps it correct regardless.

#### Q69 · Idempotent incremental loads (★★ ACC · HM · DEL)

**Q.** How do you make an incremental load idempotent — safe to re-run after a failure?

**A.** Idempotent means: run the same batch twice, get the same final state — one execution or three, the table looks identical. That property is what makes retries, backfills and 3 AM failures boring instead of catastrophic. The core mechanism is **MERGE by business key** (Q134): the target row is updated to the source values if matched, inserted if not — re-applying the same batch converges to the same state, because the second apply just “updates” rows to values they already have. No duplicates, no double counting.

The supporting habits around the MERGE: **dedupe the batch first** — if the batch itself contains duplicate keys (retries upstream), take the latest per key with a `row_number` window before merging, or the MERGE errors on multiple matches. **Write batches to a dated, re-derivable path** so a failed run’s partial artifacts don’t mix with the next. And **track processed batches in a control table** — batch id, source version, row counts, load timestamp — so the recovery process knows exactly what to re-run and what to skip.

The line I use in interviews: *idempotency means I can rerun yesterday’s failed batch safely — same input, same final table, no matter how many times it runs.*

**Hook.** MERGE by key + pre-deduped batches + a control table = rerun anything safely.

#### Q70 · SCD Type 1, 2, 3 (★ DB · DEL)

**Q.** Explain SCD Type 1, Type 2 and Type 3. Where does each fit, and how do you implement them on Databricks?

**A.** Slowly Changing Dimensions describe how to store a dimension attribute when it changes. **Type 1 — overwrite in place:** the row is simply updated; no history exists. Right for corrections (a misspelled name) and for attributes where only the current value matters. On Databricks: `MERGE ... whenMatched UPDATE` or a targeted `UPDATE` — one statement (Q134).

**Type 2 — full history:** every change produces a *new row*, plus validity columns — `effective_from`, `effective_to`, `is_current` — so the old value stays queryable as “the address as of March.” The old row is expired (`effective_to = today, is_current = false`) and the new row inserted (`effective_from = today, is_current = true`). This is the audit-friendly default in finance, and the implementation is the classic two-part MERGE — code in Q137, which I can write from memory.

**Type 3 — limited history:** keep the current value *and* one `previous_value` column (optionally with a change date). Cheapest, answers “what was it before the last change” but nothing deeper — fits slowly-changing attributes where one step of history suffices.

If asked to choose: Type 2 for anything regulated or audited; Type 1 for typo-fixes and latest-state marts; Type 3 rarely, for single-step history.

**Hook.** Type 1 overwrites, Type 2 adds a row with validity dates, Type 3 keeps one previous column.

#### Q71 · CDC with Delta CDF (★ DEL · DE)

**Q.** How do you implement CDC (change data capture) with Delta's Change Data Feed?

**A.** The problem CDC solves: propagate not just inserts but *updates and deletes* from a source to downstream tables, without re-reading everything. With **Change Data Feed** enabled on the source table (`delta.enableChangeDataFeed = true`), Delta records the row-level changes as part of each commit — for each changed row you get the row data plus `_change_type` (insert / update_postimage / delete) and `_commit_version`. The consumer reads those change sets — `table_changes('src', sinceVersion)` in SQL, or `spark.readStream ... .option("readChangeFeed", "true")` for streaming — and gets *exactly* the changed rows, including deletes, which no timestamp watermark can ever express (Q67).

The landing pattern: the change stream is applied with a **MERGE** — inserts and update-postimages as upserts by key, deletes via `whenMatched AND s._change_type = 'delete' → DELETE`. In a streaming context that MERGE runs inside `foreachBatch` (Q138), with a checkpoint so each commit version is processed exactly once. For pipeline-native ingestion, Lakeflow SDP's **Auto CDC** implements this same apply-changes pattern declaratively.

**Hook.** CDF = row-level change sets with type + commit version; MERGE them downstream, deletes included.

#### Q72 · Auto Loader vs COPY INTO vs MERGE INTO vs Auto CDC (★ DE · DB)

**Q.** Compare Auto Loader, COPY INTO, MERGE INTO and Auto CDC. When do you use each?

**A.** These get confused because they all “move data,” but they answer different questions. **Auto Loader** is a *streaming file source*: it incrementally discovers new files in a directory (directory listing or file notifications via cloud events), delivers each exactly once, evolves schemas as new columns appear, and scales to millions of files. It is the default file-ingestion tool on Databricks — Bronze-layer loading from a landing zone. **COPY INTO** is the *SQL batch* equivalent: an idempotent, retryable table load — re-running it processes only new files. Simpler to write and schedule, but it re-lists the directory each run, so it stays comfortable only up to thousands of files; beyond that, Auto Loader wins. **MERGE INTO** is not a loader at all — it is the *upsert engine* that lands any batch by key (Q134). Confusing it with ingestion is the classic interview trap. **Auto CDC** is the *change-feed consumer*: it applies row-level changes from a source into a pipeline target declaratively (Q71), handling inserts, updates and deletes with deduplication and ordering rules.

So my one-line routing: files arriving continuously → Auto Loader; small, scheduled, SQL-only loads → COPY INTO; anything landing by business key → MERGE; change propagation → Auto CDC.

**Hook.** Auto Loader and COPY INTO ingest files; MERGE upserts keys; Auto CDC applies changes.

#### Q73 · Managed vs external tables; empty external table (★ ARP · DB)

**Q.** Managed vs external tables in Unity Catalog — and you created an external table that reads empty. Why, and how do you debug it?

**A.** A **managed** table is one Unity Catalog fully owns: data lives in the catalog-managed storage location, and `DROP TABLE` deletes the data with it. An **external** table points at a path you control (`CREATE TABLE ... USING DELTA LOCATION '...'`): the metadata lives in UC, but the files are yours — `DROP TABLE` removes only the metadata, and the files survive. Managed is the default and right choice when UC governs everything; external is for data shared with other systems, or already landed in a specific storage location.

For the empty-table debugging, my checklist in order: **wrong path** — a typo, or the right path in the wrong storage account/container; **wrong format** — declared DELTA but the path holds plain Parquet, or the files are CSV read with the wrong delimiter/options; **partition mismatch** — the table was created with a partition spec that doesn’t match the directory layout, so nothing is found under the expected folders; **no data has arrived yet** — the upstream landing job failed silently; **permissions** — the external location credential lacks read on that subpath, which can manifest as “empty” rather than an error; and a subtle one — the table was created with `CREATE TABLE ... LOCATION` when the path was empty, so it has a schema but zero files. My verification moves: `DESCRIBE DETAIL` shows the real location and file counts, and reading the path directly (a temporary view over the files) tells me whether the problem is the data or the table definition.

**Hook.** Managed = UC owns and deletes data; external = you own the path. Empty table → path, format, partitions, arrival, permissions.

#### Q74 · Rerun only the 3 corrupted tables (★ HM)

**Q.** A nightly job loads 50 tables; 3 arrived corrupted. How do you re-run only those 3?

**A.** This is a design question about job structure, and the answer is: the pipeline must be built per-table, not as one monolith. **Per-table tasks:** the job fans out over the table list — a Databricks job with a For-each task, or task array — so each table loads independently and failures are isolated to one task’s retry scope. **A control table** records per-table, per-batch status: table name, batch date, row counts, status (`loaded` / `failed` / `quarantined`), and the error message. Rerunning “the 3 corrupted tables” is then trivial and safe: the recovery job reads the control table for yesterday’s failures and rebuilds the task list from it — not from memory.

**Safety rails that make the rerun correct, not just convenient:** the loads are **idempotent** — MERGE by business key, so re-running a table converges rather than duplicates (Q69); **bad records quarantine** instead of blocking — the corrupted rows land in a quarantine table with the raw payload and error, the clean rows proceed, and the batch is flagged rather than rolled back wholesale; and **alerts carry table identity**, so on-call knows exactly which three tables and which failure mode. The closing principle: failure recovery should be data-driven from the control table, never a human editing a job’s table list at 2 AM.

**Hook.** Per-table tasks + control table + idempotent MERGE = rerun the failed three, safely.

#### Q75 · Handle bad records (★ HM)

**Q.** How do you handle bad/corrupt records in a batch load — and what are your options in structured streaming?

**A.** My philosophy first, because it frames everything: bad records should be **isolated and visible, never silently dropped and never allowed to block the good ones** — with an alert threshold that distinguishes “routine dirt” from “the source broke.”

**Mechanically, in batch:** malformed files → the `badRecordsPath` option, which parks the offending files aside for review; malformed *rows* → PERMISSIVE read mode with `_corrupt_record` captured (Q12), so the pipeline keeps the clean rows and the bad ones are inspectable; and the durable pattern — route failures to a **quarantine table** (a bronze-level table holding the raw payload, error message, source file and timestamp) so nothing is lost and analysts can review. And when the data is *schema-valid but semantically wrong* — negative amounts, future dates — those are rules, not corruption: filter them into the quarantine with a reason code.

**In streaming / pipelines:** a corrupted batch shouldn’t poison the stream; the same quarantine-table pattern applies per micro-batch. And in Lakeflow SDP, **expectations** are the native mechanism: declare rules on a dataset (`expect_valid_amounts`), attach them with `EXPECT ... ON VIOLATION DROP ROW` or `WARN`, and the pipeline tracks violation counts as metrics — enforced data quality as part of the DAG, not bolt-on code.

**Hook.** Quarantine and alert — never silently drop, never let one bad row stop the batch.

#### Q76 · Designing Bronze → Silver → Gold (★★ HM · DB · DE)

**Q.** Design a Bronze → Silver → Gold medallion pipeline. What does each layer contain and why does it exist?

**A.** I draw the layers and justify each one, because “why” is what’s being tested:

```text
Bronze  = raw, immutable, schema-on-read, + batch/file metadata
   │    (replay any day exactly as it arrived)
Silver  = cleaned, typed, deduped, business rules, quarantined
   │    (trustworthy, joins across domains)
Gold   = aggregated, business metrics, modeled for consumers
        (fast to query, stable contracts)
```

**Bronze** is the immutable landing zone: data exactly as it arrived, plus technical metadata (source, file name, load timestamp, batch id). No cleaning, no judgment — because bronze’s job is *reprocessability*: if silver logic has a bug, I can replay any day’s raw input and rebuild. **Silver** is where trust is manufactured: typed schemas enforced (Q31), nulls and duplicates handled, business rules and quality checks applied (quarantine for failures, Q75), conformed dimensions deduplicated so joins across domains give sane results. Silver is the layer analysts can be allowed to touch. **Gold** is consumption-shaped: aggregates, star schemas, metric tables, denormalized serving tables — modeled for specific consumers (dashboards, ML, reverse ETL), with stable contracts and fast access; it optimizes for read speed, not fidelity.

The line that lands the answer: bronze = reprocessability, silver = trust, gold = speed. Each layer exists so the one above it never has to worry about the problems of the one below.

#### Q77 · Lakeflow Declarative Pipelines (★ ARP · DE)

**Q.** What are Lakeflow Declarative Pipelines (formerly DLT)? Explain expectations, streaming tables and materialized views.

**A.** The mental shift is the word **declarative**: in a normal job I orchestrate everything — task order, reruns, incremental state, recovery. In a Lakeflow declarative pipeline I *define datasets and their dependencies*, and the engine handles execution order, retries, incremental processing and recovery. I declare “silver_orders is bronze_orders cleaned,” and whether it should be a full refresh or incremental is the pipeline’s problem.

The three building blocks. **Streaming tables (STs):** append-only tables fed from a stream — each increment processes only new data, with exactly-once handling via checkpoints; they are how Auto Loader/CDF sources land incrementally. **Materialized views (MVs):** tables whose *complete* result is defined once and then **refreshed incrementally** — the engine tracks which input parts changed and recomputes only the affected parts, which is what makes gold-layer aggregates cheap to maintain. **Expectations:** data-quality rules attached to datasets — `CONSTRAINT`/`EXPECT` clauses like `expected_total_positive: amount > 0` — with two severities: `WARN` keeps violating rows but records the metric, `DROP ROW` removes them; violation counts become pipeline metrics you can alert on (Q75).

**Hook.** Declare datasets, not orchestration: STs append incrementally, MVs refresh incrementally, expectations guard quality.

#### Q78 · Streaming checkpointing (★★ EY · ARP)

**Q.** What is checkpointing in structured streaming? What happens if you delete a checkpoint?

**A.** A streaming checkpoint directory is the stream’s entire memory of itself, stored in reliable cloud storage. It holds three things: the **source offsets** — exactly which input (files, Kafka partitions/offsets) has been consumed; **state** — the in-flight aggregation keys, dedup state, watermark trackers for stateful operations; and **progress/metadata** — batch ids and completion status of every micro-batch. On restart, the stream resumes from the checkpoint rather than from the source’s beginning: that is what makes a stream a *continuation*, not a fresh start.

**What happens if you delete it:** the stream forgets everything. It re-reads from the source’s earliest available data — so you get **duplicates** unless the sink is idempotent (a Delta MERGE by key converges, a plain append does not, Q83) — and it **loses all stateful context**: watermark-based windows restart from scratch, dedup keys vanish, and aggregates that were “in progress” recompute over overlapping data. It can also silently break semantics like exactly-once.

The rules I state: checkpoint in cloud storage, never local disk; **one writer per checkpoint location** — two streams on one checkpoint corrupt each other; treat checkpoint location as production infrastructure — version it in config, never delete it casually; and if you must reset a stream deliberately (changed aggregation logic irreconcilably), do it *knowingly*: expect the replay and make the sink idempotent.

**Hook.** The checkpoint is the stream’s brain — offsets, state, progress; delete it and you replay from zero.

#### Q79 · Late-arriving / out-of-order events (★ WIP)

**Q.** How do you handle late-arriving and out-of-order events in streaming?

**A.** The root problem: events arrive in an order that doesn’t match the times they happened — network retries, offline devices flushing hours later, upstream replays. Processing time is useless for correctness here, so the whole answer starts from one rule: **always process on event time**, never on arrival time. A batch keyed by event-date may legitimately see events from “yesterday” for a while, and the pipeline must accommodate that.

The core mechanism is the **watermark**: a moving threshold defined as *max event time seen so far minus an allowed lateness* — `withWatermark("ts", "30 minutes")`. Any stateful operation uses it to bound its state: an event older than the watermark is considered too late and dropped from aggregation; time windows close once the watermark passes their end, so results can be finalized and emitted. Out-of-order but *within* the window is handled naturally — the window simply hasn’t closed yet, so the late event lands in its correct window.

**The trade-off to state out loud:** a bigger allowed lateness accepts more late data but keeps more state alive (every open window holds keys and partials), so memory grows with the window × lateness × key cardinality. A tighter watermark frees memory but drops late events. And for the events that still arrive too late to aggregate: I route them to a side output — a late-events table — rather than losing them silently, because in finance “too late for the aggregate” is often still reportable.

**Hook.** Event time + watermark: windows close when the watermark passes them; lateness trades late data for memory.

#### Q80 · Kafka → Delta pipeline design (★ ARP · AMX)

**Q.** Design an end-to-end pipeline: Kafka topic with ~20M events/day, events must be queryable in under 2 minutes for dashboards. How do you build it?

**A.** I draw the flow, then justify each hop:

```text
Kafka ──readStream──► Bronze (raw events, append, checkpointed)
                          │ readStream + parse/enrich (stream-static join)
                          ▼
                      Silver (dedupe by event_id + MERGE dims)
                          │ foreachBatch / incremental MV
                          ▼
                      Gold (2-min fresh aggregates feeding dashboards)
```

**Bronze** is a streaming table off `spark.readStream.format("kafka")` — raw events appended as they arrive, checkpointed for exactly-once (Q78). Keeping bronze raw preserves replayability if parsing logic has a bug. **Silver** is a second stream: parse the payload, enrich with a stream-static broadcast join against reference dimensions, dedupe by `event_id` inside the watermark (Q79), and land clean rows. **Gold** serves the dashboards: aggregates maintained incrementally — a materialized view in a Lakeflow pipeline, or a `foreachBatch` MERGE — so consumers always query a table, never a stream.

**Sizing and ops, because 20M/day is actually modest** — ~230 events/second average, well within one stream’s capacity: trigger with `processingTime="1 minute"` (comfortably inside the 2-minute freshness SLA) or `availableNow=True` on a tight schedule if throughput allowed batching; one stream per checkpoint location; monitor **consumer lag** as the leading freshness indicator; and an idempotent sink everywhere (MERGE by event_id) so a replay after failure can’t double-count. Alert on lag and on freshness, not just on job failure.

**Hook.<arg_value> Kafka → raw bronze → clean silver → incrementally maintained gold; MERGE + checkpoints = safe replays.

#### Q81 · Triggers and output modes (NEW)

* Triggers: default (micro-batch ASAP), `processingTime="1 minute"`, `availableNow=True` (process everything then stop — great for scheduled incremental loads).
* Output modes: **append** (new rows only), **update** (changed rows — needs state), **complete** (full result each time, aggregations only).

#### Q82 · Stateful streaming (NEW)

* `dropDuplicatesWithinWatermark`/`dropDuplicates` bounded by watermark → dedupe state doesn't grow forever.
* Stream–stream join: watermark **both** sides + time bounds (event times within N hours) so state can be dropped.

#### Q83 · Exactly-once semantics (NEW)

* Exactly-once = **checkpointed offsets** (never re-read what's committed) + **idempotent sink** (Delta MERGE by key — replays converge to the same state). Source replay-safety + sink idempotency + offset tracking = the recipe.

### Theory: Scenarios, production, Python concepts and design (Q84–102)

#### Q84 · Duplicate transactions reaching downstream (★★ DEL · WIP)

* Defense in depth: (1) dedupe contract at source, (2) **MERGE by business key** at silver — last-write-wins by event version, (3) window dedupe before publish, (4) alert on duplicate-key counts.
* Say: *"the publish layer is the last gate — an idempotent MERGE means even a replayed upstream batch converges to the same table state."*

#### Q85 · Find and remove trade duplicates (★ WIP)

* Detect: `groupBy(trade_id).count() > 1`, compare on version/sequence columns. Remove: keep the latest by sequence using row_number.
* Then investigate the cause — retried upstream jobs? dual writes? replay after failure? Fix the cause, MERGE the correction downstream.

#### Q86 · High-accuracy, low-latency financial pipeline design (★ WIP)

* Exactly-once ingestion (checkpoints), Delta ACID per layer, dedupe by key, **control totals** (counts + sums reconciled per batch), idempotent MERGE, replay/repair plan, monitoring on freshness + volume + failures. Audit trail = Delta history.

#### Q87 · Inconsistent customer balances (DEL)

* Reproduce from source, then check the classics: join fan-out (duplicate dimension keys inflating sums), missing late updates, aggregation grain mismatch (daily vs transaction), null keys dropping rows. **Time travel** to find when it appeared + lineage to trace the table.

#### Q88 · Pipeline succeeds but data is wrong (★ ACC)

* Debug silent logic, not infrastructure: source-vs-target counts and checksums, then check filters, timezone handling, join keys, implicit schema inference, null/truncate semantics, dedupe rules dropping valid rows.
* Reproduce on a small sample with known expected output; add it as a unit test.

#### Q89 · Stale data in a downstream report (WIP)

* Walk upstream: job run history (failed/retry loops?), upstream freshness, incremental predicate correctness (timezone off-by-one on dates?), a cached view not refreshed, an empty batch overwriting a partition, or the consumer reading the wrong table.

#### Q90 · Critical load fails before market open (WIP)

* Recover first: **repair run** of only the failed tasks, **RESTORE** the table to the last good version, idempotent backfill, communicate the ETA. Prevent afterwards: retries with backoff, buffer time in the schedule, parallel table loads, early alerts.

#### Q91 · Failures, retries, monitoring, alerting (★ DB · ARP · PWC)

* Task/job auto-retries with backoff; alerts on failure **and** on success-with-zero-rows; freshness and volume dashboards; structured logs; on-call escalation.
* On Databricks: job-level email/webhook alerts, SQL alerts on freshness queries, system tables for run history.

#### Q92 · CI/CD for Databricks (★ DB · ARP)

* **Declarative Automation Bundles** = notebooks/jobs/pipelines/dashboards as code with dev/stage/prod targets, deployed from Git on merge. `pytest` with tiny local DataFrames for transformation logic (chispa's `assert_df_equality`); an integration smoke test on a job cluster per PR.

#### Q93 · GIL and decorators (AMX)

* **GIL** — one thread executes Python bytecode at a time → threads help IO-bound work only; CPU parallelism needs `multiprocessing`. ETL: ThreadPoolExecutor for API/IO, processes for CPU.
* **Decorator** — `@retry`, `@log_time`: a callable wrapping another function to add behavior without changing it.

#### Q94 · Unity Catalog grants for a service principal (★ ARP · DB · DE)

* `USE CATALOG` + `USE SCHEMA` on ancestors, `SELECT`/`WRITE` on tables, `READ VOLUME` for volumes, plus a **storage credential** + **external location** (read-only) for direct external paths. Grant the minimum, group-based where possible.

#### Q95 · Secure a lake + audit and lineage (★ DEL · WIP)

* Unity Catalog = central governance: grants (not per-path ACLs), **column masks** and **row filters**, governed tags for PII classification. Audit = UC audit log tables; lineage is captured automatically and queryable via system tables/APIs.

#### Q96 · "Describe your project" (★★ DEL · PWC · HM)

* Structure: business context (1 sentence) → architecture (sources → bronze/silver/gold Delta on Databricks, orchestration, streaming vs batch) → volume + SLA ("X TB/day, gold fresh within Y") → ONE deep technical challenge (skew / late data / small files) + how you fixed it → measurable impact.
* Practice this answer aloud — it is the most asked ★★ question.

#### Q97 · "Tell me about a production failure" (PWC)

* STAR, honest and technical: situation (nightly balance mismatch found by reconciliation), action (traced via Delta time travel to a bad MERGE condition), result (fix + regression test + alert). Demo variant: pipeline fails right before a demo → repair-run the failed task from checkpoint, show stable gold tables.

#### Q98 · Draw the end-to-end flow (AMX)

```text
Sources (Event Hub / SQL / files)
        │
        ▼
   ADLS (raw zone)
        │  Airflow orchestrates
        ▼
Databricks: Spark jobs / SDP → Bronze → Silver → Gold (Delta)
        │
        ▼
   Snowflake (serving) → Power BI dashboards
```

* Talk through *why* each hop exists (ADLS = cheap durable raw, Databricks = transformation muscle, Snowflake = BI serving).

#### Q99 · Real-time + multi-year history platform (★ ARP)

* **Lambda**: speed layer (streaming, fresh approximate) + batch layer (history, accurate) + serving merge. **Kappa**: everything is one replayable stream — no batch layer.
* Modern take: Delta + streaming tables + incremental MVs gives Kappa-style simplicity with batch-quality history.

#### Q100 · Archive strategy + mixed refresh rates (WIP)

* Partition by date; **VACUUM + move cold partitions** to cheaper storage (external Delta on a cool tier), keep recent partitions hot. Different consumers → separate gold tables / materialized views per consumer, each refreshing at its own cadence; CDF to fan out.

#### Q101 · Python gotchas (ARP)

* Python passes **object references by value** — mutable arguments can be modified inside functions.
* Missing argument → TypeError; fix with default values.
* **Mutable default trap**: `def f(x=[])` shares ONE list across all calls — use `x=None` and create the list inside.

#### Q102 · Feature engineering, point-in-time correctness (NEW · AI DE)

* Features for a prediction must use only data available **before** the prediction timestamp — as-of joins / windows that don't look forward. Otherwise **data leakage**: the model looks great offline and fails in production.

## Part 2 — Coding solutions

*Pattern for every coding question in the interview:* state input → output → the 3–6 functions you'd use → write the code calmly. `F` = `pyspark.sql.functions`, `W` = `pyspark.sql.window`.

### Coding: DataFrame API and core PySpark (Q103–129)

#### Q103 · Read JSON with an explicit schema (ARP)

```python
from pyspark.sql.types import StructType, StructField, IntegerType, StringType, ArrayType

schema = StructType([
    StructField("id", IntegerType()),
    StructField("name", StringType()),
    StructField("marks", ArrayType(IntegerType())),
])
df = spark.read.schema(schema).json("/path/to/events")
```

* Why: no inference pass, wrong types fail fast instead of silently.

#### Q104 · Read CSV with schema, header, delimiter, multiLine (ARP)

```python
df = (spark.read
      .option("header", True)
      .option("delimiter", "|")
      .option("multiLine", True)      # quoted newlines inside a field
      .schema(schema)
      .csv("/path/file.csv"))
```

#### Q105 · Efficiently read a very large CSV (★ PWC · LTM)

* Never `inferSchema=True` (extra full pass). Explicit schema, select only needed columns immediately, filter early.
* If the file is splittable (plain CSV/gzip? plain yes, gzip no) Spark parallelizes; if many files — read the directory.

```python
df = (spark.read.schema(schema).option("header", True).csv(path)
      .select("id", "ts", "amount")          # prune columns first
      .filter(F.col("ts") >= "2026-01-01"))   # filter early
# process → write as Parquet/Delta partitioned by date for next time
```

#### Q106 · Handle nulls efficiently (★★ NAG · DEL · LTM · PWC · ARP)

```python
df.na.drop(subset=["id"])                  # drop rows with null key
df.na.fill({"city": "unknown", "age": 0})  # per-column defaults, one job
df.withColumn("x", F.coalesce(F.col("a"), F.col("b"), F.lit(0)))
df.replace("", None, subset=["city"])      # empty string → null
```

* Efficient on a wide DF: pass **column subsets** so Spark doesn't touch every column; one `na.fill(dict)` beats many withColumn calls.

#### Q107 · Drop columns that contain nulls (DEL)

```python
nulls = df.select([F.sum(F.col(c).isNull().cast("int")).alias(c)
                   for c in df.columns]).first().asDict()          # single pass
df.drop(*[c for c, n in nulls.items() if n > 0])   # any-null columns
df.drop(*[c for c, n in nulls.items() if n > 0 and n != df.count()])  # all-null only
```

#### Q108 · Array column → separate columns; explode family (★★ DEL · ARP · DE)

```python
df.select("id", *[F.col("marks").getItem(i).alias(f"m{i}") for i in range(3)])

# explode      → 1 row per element, NULLS AND EMPTY ARRAYS DISAPPEAR
# explode_outer → keeps a row (null) for empty/null arrays
# posexplode   → adds pos: (pos, col) — needs posexplode_outer for the same null safety
```

#### Q109 · Nested JSON → flat DataFrame (★★ HM · ARP · Tiger)

```python
# {"OrderID":1, "CustomerData":{"Name":"A","City":"Pune"}, "orders":[...]}
flat = (df
        .select("OrderID", F.col("CustomerData.Name").alias("name"),
                F.col("CustomerData.City").alias("city"))
        .withColumn("order", F.explode("orders"))
        .select("OrderID", "name", "city", F.col("order.*")))
```

#### Q110 · Generic recursive struct flattening (★ ARP)

```python
def flatten(df):
    cols = []
    for f in df.schema.fields:
        if isinstance(f.dataType, StructType):
            nested = flatten(df.select(F.col(f.name + ".*")).toDF(
                *[f"{f.name}_{n}" for n in f.dataType.fieldNames()]))
            cols.extend(nested.columns)
        else:
            cols.append(f.name)
    return df.select(cols)
```

* Shape to remember: **struct → `col("a.*")`, array → explode, then recurse**. Prepend the parent name for uniqueness.

#### Q111 · Arrays of structs: customer → orders → items (★ ARP · Tiger)

```python
(df.select("customer_id", F.explode("orders").alias("o"))
  .select("customer_id", F.col("o.order_id").alias("order_id"),
          F.explode("o.items").alias("i"))
  .select("customer_id", "order_id", F.col("i.*")))
```

#### Q112 · Dedupe and keep the latest record (★★ ARP · AMX · DB)

```python
w = W.Window.partitionBy("id").orderBy(F.col("updated_at").desc())
(df.withColumn("rn", F.row_number().over(w))
   .filter("rn = 1").drop("rn"))
```

* Variant for "latest before a given timestamp": add `filter(updated_at <= ts)` before the window.

#### Q113 · Customers who spent > ₹1000 at S1 last month (★ DEL)

```python
sales.join(F.broadcast(store), "store_id").join(F.broadcast(cust), "cust_id") \
    .filter((F.col("store_id") == "S1") &
            (F.col("ts") >= F.add_months(F.trunc(F.current_date(), "month"), -1)) &
            (F.col("ts") < F.trunc(F.current_date(), "month"))) \
    .groupBy("cust_id").agg(F.sum("amount").alias("spend")) \
    .filter("spend > 1000")
```

#### Q114 · Join two DataFrames with generated row numbers (DEL)

```python
w = W.Window.orderBy("id")
l = l_df.withColumn("rn", F.row_number().over(w))
r = r_df.withColumn("rn", F.row_number().over(w))
l.join(r, "rn", "inner").drop("rn")
```

* Mention: global windows without partitionBy funnel through ONE partition — fine for small lookups, never for big data.

#### Q115 · Broadcast join + conditional aggregation (★ LTM · NAG)

```python
(emp.join(F.broadcast(dept), "dept_id")
    .filter(F.col("role") == "engineer")
    .groupBy("location")
    .agg(F.avg("salary").alias("avg_sal"))
    .orderBy(F.desc("avg_sal")).first())
```

#### Q116 · Best 3 marks per student, averaged (NAG)

```python
w = W.Window.partitionBy("student").orderBy(F.desc("marks"))
(df.withColumn("rn", F.row_number().over(w))
   .filter("rn <= 3")
   .groupBy("student").agg(F.avg("marks").alias("best_3_avg")))
```

#### Q117 · Salary bands with when/otherwise (LTM)

```python
(df.withColumn("band",
    F.when(F.col("salary") >= 80000, "High")
     .when(F.col("salary") >= 60000, "Medium")
     .otherwise("Low")))
```

* Order matters — conditions are evaluated top-down.

#### Q118 · 2nd and 3rd highest salary per department (★ LTM)

```python
w = W.Window.partitionBy("dept").orderBy(F.desc("salary"))
(df.withColumn("rk", F.dense_rank().over(w))
   .filter("rk IN (2, 3)").drop("rk"))
```

* Say: dense_rank not rank — with ties, rank skips numbers (1,1,3).

#### Q119 · Employees above their department average (LTM)

```python
w = W.Window.partitionBy("dept")
df.filter(F.col("salary") > F.avg("salary").over(w))
```

* Window vs groupBy+join: window = **one shuffle**; join = two shuffles + join. Window usually wins.

#### Q120 · Window functions: rank, dense_rank, lag, lead, running sum (★★ AMX · LTM · DB)

```python
w = W.Window.partitionBy("dept").orderBy("salary")
w2 = w.rowsBetween(W.Window.unboundedPreceding, 0)   # running sum frame
(df.withColumn("rank",       F.rank().over(w))
   .withColumn("dense_rank", F.dense_rank().over(w))
   .withColumn("prev",       F.lag("salary").over(w))
   .withColumn("next",       F.lead("salary").over(w))
   .withColumn("run_sum",    F.sum("salary").over(w2)))
```

* Frame defaults: orderBy without bounds = `rangeBetween(unbounded, current)` → growing totals. Be explicit.

#### Q121 · 3+ consecutive days / numbers 3× in a row (ARP · AMX)

```python
w = W.Window.partitionBy("emp_id").orderBy("dt")
d = (df.withColumn("prev", F.lag("dt").over(w))
      .withColumn("gap", F.datediff("dt", "prev")))
# consecutive = gap == 1; islands trick:
g = (d.withColumn("grp", F.sum((F.col("gap") != 1).cast("int")).over(w))
      .groupBy("emp_id", "grp")
      .agg(F.count("*").alias("streak"))
      .filter("streak >= 3"))
```

* Explain: each break increments a running counter → "islands" of consecutive rows → group by island.

#### Q122 · Multiple metrics with agg() (★ ARP · DE)

```python
(df.groupBy("dept")
   .agg(F.sum("salary").alias("total"),
        F.avg("salary").alias("avg"),
        F.countDistinct("emp_id").alias("n_emps")))
```

* groupBy+agg vs window: agg collapses rows; window keeps rows and adds a column.

#### Q123 · collect_list vs collect_set; rows → CSV string (DE · DEL)

```python
(df.groupBy("id")
   .agg(F.concat_ws(",", F.collect_list("val")).alias("vals"),
        F.collect_set("val").alias("unique_vals")))
```

* list keeps duplicates + order, set is distinct, both are aggregation (shuffle) — and both pull groups into one row, so beware huge groups.

#### Q124 · Most frequent word in a text column (ARP)

```python
(df.select(F.explode(F.split(F.lower("text"), "\\s+")).alias("word"))
   .filter(F.col("word") != "")
   .groupBy("word").count()
   .orderBy(F.desc("count")).first())
```

#### Q125 · Monthly revenue + same month last year + growth % (ARP)

```python
m = (df.groupBy(F.date_format("ts", "yyyy-MM").alias("ym"))
       .agg(F.sum("amount").alias("rev")))
w = W.Window.orderBy("ym")
(m.withColumn("rev_ly", F.lag("rev", 12).over(w))
   .withColumn("growth_pct", F.round((F.col("rev") - F.col("rev_ly")) / F.col("rev_ly") * 100, 2)))
```

#### Q126 · Remove reverse-direction duplicate routes (ARP)

```python
df.select("*", F.least("origin", "dest").alias("a"),
               F.greatest("origin", "dest").alias("b")) \
  .dropDuplicates(["a", "b"]).drop("a", "b")
```

#### Q127 · Pivot and unpivot (NEW)

```python
# pivot
(df.groupBy("year")
   .pivot("month", [1, 2, 3]).sum("sales"))   # explicit values = ONE scan

# unpivot via stack
df.selectExpr("year",
              "stack(3, 'm1', jan, 'm2', feb, 'm3', mar) as (month, sales)")
```

#### Q128 · Write to managed vs external Delta table (★ ARP · DB)

```python
df.write.mode("overwrite").saveAsTable("cat.sch.orders")          # managed
df.write.mode("overwrite").option("path", "/mnt/lake/orders") \
      .saveAsTable("cat.sch.orders_ext")                           # external
```

* Difference to state: managed = data inside UC storage, DROP deletes data; external = your path, DROP keeps the files.

#### Q129 · Unit-testing a PySpark transformation (NEW)

```python
def band(df):
    return df.withColumn("band", F.when(df.salary >= 80, "High").otherwise("Low"))

def test_band(spark):
    src = spark.createDataFrame([(1, 90), (2, 10)], "id int, salary int")
    out = band(src)
    assert out.filter("id = 1").first().band == "High"   # or chispa assert_df_equality
```

* Say: tiny DataFrames, pure functions (df in → df out), so tests run in seconds.

### Coding: Performance tuning (Q130–132)

#### Q130 · Salting a skewed join (★★ AMX · ARP)

```python
N = 8
big   = big.withColumn("salt", (F.rand() * N).cast("int")) \
           .withColumn("jkey", F.concat_ws("_", "country", "salt"))
small = (small.withColumn("salt", F.explode(F.sequence(F.lit(0), F.lit(N - 1))))
             .withColumn("jkey", F.concat_ws("_", "country", "salt")))
out = big.join(small, "jkey").drop("salt", "jkey")
```

```text
HOT KEY "US" ──► US_0 US_1 ... US_7   (random spread)
small "US"  ──► duplicated to all 8 salted keys  → balanced partitions
```

* Say: *"I split the hot key across N sub-keys and replicate the small side to match, so no single task gets the whole hot key."*

#### Q131 · Controlling output file count (NEW)

```python
df.repartition(16).write...          # full shuffle, 16 evenly-sized files
df.coalesce(4).write...              # no shuffle, merge to 4 — cheap after filters
df.repartitionByRange(16, "ts").write...  # range-split on a sort key → evenly-sized large files
```

* Rule: coalesce to reduce cheaply; repartition/repartitionByRange when balance or sort order matters. Watch `coalesce(1)` — one task, whole table.

#### Q132 · Same skewed join, three ways (NEW)

1. **AQE**: enable adaptive — Spark detects and splits skewed partitions itself. Zero code, best first answer.
2. **Salting**: full control (Q130) — when AQE is off or insufficient.
3. **Broadcast the small side**: no shuffle at all — if the small side truly fits (check size, not row count).
* Compare: AQE = automatic + free; salting = precise but custom code; broadcast = simplest but memory-bound. Order to try: broadcast → AQE → salting.

### Coding: Delta Lake, MERGE, SCD and streaming (Q133–139)

#### Q133 · Time travel and RESTORE (★★ DB · ARP)

```sql
DESCRIBE HISTORY cat.sch.orders;             -- find the version before the bad delete
SELECT * FROM orders VERSION AS OF 3;      -- read an old snapshot
RESTORE TABLE orders TO VERSION AS OF 3;    -- roll the table back
```

* Recover 1000 records after 200 were wrongly deleted: read the pre-delete version, anti-join with current, MERGE the 1000 good rows back — safer than a full restore.

#### Q134 · Delta MERGE / upsert (★★ NAG · HM · ARP · LTM · DB)

```python
from delta.tables import DeltaTable

dt = DeltaTable.forName(spark, "cat.sch.orders")
(dt.alias("t")
   .merge(src.alias("s"), "t.order_id = s.order_id")
   .whenMatchedUpdateAll()
   .whenNotMatchedInsertAll()
   .execute())
```

* Idempotent by key — rerunning the same batch is safe (that's the Q69 answer too).

#### Q135 · Plain-Spark upsert, no Delta (★ NAG)

```python
new = src.join(tgt, "key", "left_anti")              # not in target yet
upd = (src.alias("s").join(tgt.alias("t"), "key")
       .select("s.*"))                               # existing → replace
new.unionByName(upd).write.mode("overwrite").parquet(out_path)
```

* Say: *"anti-join for inserts, inner-join-and-replace for updates, union, overwrite — a manual MERGE."*

#### Q136 · Schema evolution code (★★ HM · DB · ARP)

```python
spark.read.option("mergeSchema", "true").parquet(path)        # additive columns
(dt.merge(src, cond)
   .withMergeSchema("true")          # allow target to evolve during MERGE
   .whenNotMatchedInsertAll()
   .execute())
```

* Contrast with enforcement: without these, a changed schema **fails** the write — by design.

#### Q137 · SCD Type 2 with Delta MERGE (★★ NAG · DB · ARP · EY)

```text
change detected ──► expire old row (end_date = today, is_current = false)
                └► insert new row  (start_date = today, is_current = true)
```

```python
rows = src.join(tgt.filter("is_current"), "cust_id") \
          .filter((src["city"] != tgt["city"]))          # changed only
updates = (rows.select("s.cust_id", "s.city",
                       F.lit(None).cast("date").alias("start_date"),
                       F.lit(None).cast("date").alias("end_date"),
                       F.lit(False).alias("is_current"),
                       F.lit("update").alias("merge_key"))
           .union(rows.select("s.cust_id", "s.city", F.current_date(),
                       F.lit(None).cast("date"), F.lit(True), F.lit("insert"))))
(dt.merge(rows_union, "t.cust_id = s.cust_id AND t.is_current AND s.merge_key = 'update'")
   .whenMatchedUpdate(set={"end_date": "current_date()", "is_current": "false"})
   .whenNotMatchedInsertAll()
   .execute())
```

* The trick to narrate: union the **old-row-expiry** and **new-row-insert** records with a `merge_key`, then one MERGE does both.

#### Q138 · SCD in a streaming pipeline (EY)

```python
(df.writeStream
   .foreachBatch(lambda df, epoch: merge_upsert(df))   # MERGE per micro-batch
   .option("checkpointLocation", chk)
   .trigger(availableNow=True)                          # or processingTime
   .start())
```

* foreachBatch is the only way to run MERGE (a sink, not an append) inside a stream; checkpoint makes it effectively once.

#### Q139 · Parallel JDBC read (★ ARP · AMX)

```python
(spark.read.format("jdbc")
     .option("url", url).option("dbtable", "big_table")
     .option("partitionColumn", "id")       # numeric, ideally uniform
     .option("lowerBound", 1).option("upperBound", 10_000_000)
     .option("numPartitions", 16).load())
```

* Spark generates 16 range predicates (`id BETWEEN ...`) → 16 parallel queries. Say: *"each executor pulls its own slice — no single connection bottleneck."*

### Coding: Python, ETL frameworks and AI data engineering (Q140–150)

#### Q140 · Config-driven ETL framework (★ ACC · PWC)

* Layout to describe: `config.yaml` (tables, paths, expectations) → `extract.py` / `transform.py` / `load.py` → `runner.py` orchestrating bronze→silver→gold, `logger` + `retry` decorators, control table for state. One sentence: *"every job is config + a set of pure transform functions, so adding a table is a YAML entry, not code."*

#### Q141 · Parallel Python ETL (ACC)

```python
from concurrent.futures import ThreadPoolExecutor

with ThreadPoolExecutor(max_workers=8) as ex:          # IO-bound (APIs, uploads)
    results = list(ex.map(load_table, table_names))
```

* Threads for IO (GIL released while waiting); `ProcessPoolExecutor` for CPU-bound work.

#### Q142 · Parameters between notebooks and jobs (DB · ARP)

```python
dbutils.widgets.text("env", "dev")
env = dbutils.widgets.get("env")
path = f"/mnt/lake/{env}/orders"
# job: task parameters {{job.parameters.env}}; secrets: dbutils.secrets.get(scope, key)
```

* Never hardcode paths or credentials; jobs pass widgets → notebooks stay portable across dev/prod.

#### Q143 · Masking PII for specific users (★★ HM · EY · ACC)

```sql
CREATE OR REPLACE FUNCTION cat.sch.mask_ssn(ssn STRING)
RETURNS STRING RETURN
  CASE WHEN is_account_group_member('pii_readers') THEN ssn ELSE '***-**-****' END;

ALTER TABLE cat.sch.customers
  ALTER COLUMN ssn SET MASKING POLICY cat.sch.mask_ssn;
-- row filters: similar function on a WHERE condition
```

* Point: masking evaluates per-query at runtime — no data duplication, works for every access path.

#### Q144 · Python: anagram, reverse, first non-repeating (★ PY · DEL · DSA)

```python
sorted(a) == sorted(b)                      # anagram
"".join(reversed(s))                        # reverse without slicing
from collections import Counter
next(c for c, n in Counter(s).items() if n == 1)   # first non-repeating
```

#### Q145 · Python: Two Sum + find duplicates (★ DEL · DSA · PY)

```python
def two_sum(nums, target):
    seen = {}                                  # value → index
    for i, n in enumerate(nums):
        if target - n in seen: return seen[target - n], i
        seen[n] = i                            # one pass, O(n)

[x for x, c in Counter(nums).items() if c > 1]  # duplicates
```

#### Q146 · Python: flatten nested list + LRU cache (PY)

```python
def flatten(x):
    out = []
    for i in x:
        out.extend(flatten(i)) if isinstance(i, list) else out.append(i)
    return out

from collections import OrderedDict
class LRU:
    def __init__(self, cap): self.cap, self.d = cap, OrderedDict()
    def get(self, k):
        if k not in self.d: return -1
        self.d.move_to_end(k); return self.d[k]
    def put(self, k, v):
        self.d[k] = v; self.d.move_to_end(k)
        if len(self.d) > self.cap: self.d.popitem(last=False)
```

#### Q147 · Pandas UDF for batch inference (NEW · AI DE)

```python
from pyspark.sql.functions import pandas_udf
from pyspark.sql.types import ArrayType, FloatType

@pandas_udf(ArrayType(FloatType()))
def embed(texts: pd.Series) -> pd.Series:
    return pd.Series(model.encode(texts.to_list()))   # vectorized batch call

df.withColumn("embedding", embed("text"))
```

* Say: *"Arrow batches the column to Python once per batch — not once per row."*

#### Q148 · Chunk → embed → incremental vector index (NEW · AI DE)

* Pipeline shape: Auto Loader (new docs) → chunking + `embed` Pandas UDF → Delta (chunks + embeddings, CDF enabled) → incremental sync job reads `table_changes` since last version → upserts into the vector index. Only changed chunks are re-embedded; checkpoints track the last CDF version.

#### Q149 · Rate-limited LLM API from Spark (NEW · AI DE)

```python
def call_partition(rows):
    client = make_client()                       # one client per partition
    for batch in batches_of(rows, 16):           # batch → fewer calls
        yield from retry_with_backoff(client, batch)   # 429 → exponential backoff

df.mapInPandas(call_partition, schema)
```

* Say: *"mapPartitions/mapInPandas keeps one connection pool per executor instead of per row; idempotency by content id so retries don't double-write."*

#### Q150 · FINAL MOCK — the 45-minute walkthrough (FINAL MOCK)

1. **Read nested JSON** — explicit `StructType`, `multiLine` (Q103/104).
2. **Flatten** — `col("a.*")` for structs, `explode` for arrays, generic recursion (Q109/110).
3. **Keep latest per key** — `row_number() over(partitionBy key orderBy updated_at desc)`, filter rn=1 (Q112).
4. **MERGE into Delta** — `DeltaTable.forName` + whenMatchedUpdateAll / whenNotMatchedInsertAll (Q134).
5. **Optimizations to narrate:** explicit schema (no inference), broadcast small dims, AQE on (auto coalesce + skew), cache after flatten if reused, `repartitionByRange` before write, Z-order the target on filter columns, idempotent MERGE = safe reruns.

> Night-before drill: read this file top to bottom once, then close it and recite the diagrams — architecture (Q1), join strategy (Q38), _delta_log (Q61), medallion (Q76), Kafka→Delta (Q80), end-to-end (Q98), SCD2 (Q137), salting (Q130). If you can draw those eight, you can talk your way through any of the 150.
