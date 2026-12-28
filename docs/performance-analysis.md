# Performance Analysis

## 1. Objective

The objective of Phase 4 is to evaluate database performance, understand PostgreSQL query execution plans, examine index effectiveness, and monitor database activity and storage.

This phase covers:

- Index optimization using a large synthetic dataset.
- Date-range query optimization.
- Production eligibility-view execution analysis.
- Database cache statistics.
- Database session monitoring.
- Database and table storage analysis.

All experiments were performed using PostgreSQL 18.6 on a local Windows machine through pgAdmin 4.

---

## 2. Environment

| Component | Details |
|---|---|
| Database | PostgreSQL 18.6 |
| Operating System | Windows |
| Database Tool | pgAdmin 4 |
| Query Analysis | EXPLAIN (ANALYZE, BUFFERS) |
| Main Database | smart_placement_db |
| Benchmark Schema | performance_lab |
| Benchmark Table | performance_lab.applications |

The benchmark experiments use synthetic data in an isolated schema. They do not modify the demonstration records in the main `public` schema.

---

# Part A: Large-Dataset Index Optimization

## 3. Job-Based Application Lookup

### 3.1 Objective

Measure the effect of a dedicated `job_id` index when retrieving applications for one job.

### 3.2 Environment and Dataset

- Isolated benchmark table: `performance_lab.applications`.
- 100,000 synthetic applications.
- 100,000 distinct synthetic student IDs.
- 1,000 synthetic job IDs.
- 100 applications per job.
- Baseline indexes: application primary-key index and unique index on `(student_id, job_id)`.
- No foreign-key constraints in the benchmark table.
- `ANALYZE` was run after loading the dataset.

The benchmark measures application lookup performance. It does not simulate the complete placement workflow or concurrent users.

### 3.3 Benchmark Query

The same query was used before and after creating the index:

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    application_id,
    student_id,
    status,
    applied_at
FROM performance_lab.applications
WHERE job_id = 42;
```

The query returns 100 rows, representing 0.1% of the benchmark table.

### 3.4 Added Benchmark Index

```sql
CREATE INDEX applications_job_id_idx
ON performance_lab.applications (job_id);
```

This creates a B-tree index on `job_id`.

The existing unique index begins with `(student_id, job_id)`. The additional index provides a direct access path for queries filtering by `job_id`.

### 3.5 Observed Results

| Measurement | Before Index | After Index |
|---|---:|---:|
| Scan method | Sequential Scan | Bitmap Index Scan + Bitmap Heap Scan |
| Returned rows | 100 | 100 |
| Rows removed by filter | 99,900 | Not reported |
| Shared buffer hits at top-level node | 935 | 102 |
| Planning time | 0.103 ms | 0.175 ms |
| Execution time | 5.215 ms | 0.248 ms |

These values come from one captured execution plan per condition. They are not averages or medians.

### 3.6 Execution-Time Comparison

Execution-time reduction:

```text
((5.215 - 0.248) / 5.215) × 100 ≈ 95.2%
```

Speedup:

```text
5.215 / 0.248 ≈ 21.0×
```

For these captured runs, the indexed query had approximately 95.2% lower execution time, equivalent to about a 21× speedup.

These figures describe this specific synthetic lookup and are not production performance guarantees.

### 3.7 Execution-Plan Interpretation

**Before the index**

PostgreSQL used a Sequential Scan:

- Scanned the application table.
- Returned 100 matching rows.
- Removed 99,900 rows through the filter.
- Reported 935 shared buffer hits.

**After the index**

PostgreSQL used:

1. A Bitmap Index Scan on `applications_job_id_idx` to locate matching rows.
2. A Bitmap Heap Scan to retrieve matching table rows.

The plan reported:

- 100 returned rows.
- 100 exact heap blocks.
- 102 shared buffer hits at the top-level node.
- 2 shared buffer hits within the index-scan node.

The top-level buffer count includes child-node activity. The index scan's 2 hits must not be added to the top-level 102 again.

Both captured executions reported shared buffer hits without reported shared reads. The comparison therefore demonstrates reduced lookup work with cached data, rather than a measured reduction in physical disk reads.

### 3.8 Correctness and Limitations

Both plans returned 100 rows for the same query and dataset.

The query has no `ORDER BY`, so row order is unspecified and may change when the execution plan changes.

Limitations:

- The additional index consumes storage.
- Inserts and relevant updates require index maintenance.
- Index size and write overhead were not measured in this comparison.
- Results depend on data distribution, selectivity, cache state, hardware, and concurrent activity.
- Queries returning a large proportion of the table may favor a sequential scan.
- The benchmark uses uniformly distributed synthetic job IDs.
- The measured improvement applies to this lookup, not every report or the entire application.

### 3.9 Benchmark Setup and Reproducibility

The original measured benchmark was created using `LIKE public.applications INCLUDING ALL`, before the main table had a dedicated `job_id` index.

The setup script now defines the equivalent baseline table structure explicitly, including its primary-key and student-job unique indexes. This prevents future indexes on the main table from being inherited by a fresh benchmark.

The recorded timings remain those from the original captured runs.

Reproduction steps:

1. Use a database without an existing `performance_lab` schema.
2. Run `performance/02_setup_performance_lab.sql` once.
3. Confirm 100,000 applications, 1,000 distinct jobs, and 100 applications for job 42.
4. Run `performance/03_job_lookup_before_index.sql` three times.
5. Preserve the baseline plans and execution times.
6. Run `performance/04_add_job_lookup_index.sql` once.
7. Run `performance/05_job_lookup_after_index.sql` three times.
8. Compare returned row counts, scan methods, buffers, and execution times.

After the benchmark index exists, rerunning the before-index query file does not recreate the original baseline. PostgreSQL plans queries using the indexes currently available.

The results table records the two captured screenshots; other run timings were not included.

### 3.10 Main Project Index

The corresponding main-table index is defined in `sql/08_indexes.sql`:

```sql
CREATE INDEX applications_job_id_idx
ON public.applications (job_id);
```

The main-table index and benchmark index belong to different schemas.

This index supports job-based application lookups. It does not replace the unique `(student_id, job_id)` index, which enforces one application per student-job pair.

PostgreSQL may still choose a sequential scan for the small demonstration table. The benchmark speedup should not be attributed to that table without a separate measurement.

### 3.11 Evidence

**Before-index sequential scan**

![Job lookup before index](../screenshots/55_large_dataset_before_index.png)

**After-index lookup**

![Job lookup after index](../screenshots/56_large_dataset_after_index.png)

---

# Part B: Date-Range Index Optimization

## 4. Date-Based Application Lookup

### 4.1 Objective

Evaluate the effect of a dedicated B-tree index on `applied_at` when retrieving applications within a date range.

### 4.2 Dataset

- Benchmark table: `performance_lab.applications`.
- Total records: 100,000.
- Date range: March 1–11, 2026.
- Matching records: 15,371.
- Records excluded by the date filter: 84,629.
- PostgreSQL 18.6.
- Query analysis performed using `EXPLAIN (ANALYZE, BUFFERS)`.

### 4.3 Benchmark Query

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    application_id,
    student_id,
    job_id,
    status,
    applied_at
FROM performance_lab.applications
WHERE applied_at >=
    TIMESTAMPTZ '2026-03-01 00:00:00+05:30'
AND applied_at <
    TIMESTAMPTZ '2026-03-12 00:00:00+05:30';
```

The query returns 15,371 matching records.

### 4.4 Added Index

```sql
CREATE INDEX idx_performance_applications_applied_at
ON performance_lab.applications USING BTREE (applied_at);

ANALYZE performance_lab.applications;
```

The B-tree index provides an access path for date-range filtering.

### 4.5 Indexed Execution Results

The following execution times were recorded after creating the date index.

| Run | Execution Time |
|---|---:|
| Screenshot run 1 | 6.822 ms |
| Screenshot run 2 | 3.213 ms |
| Additional run 1 | 5.687 ms |
| Additional run 2 | 4.149 ms |
| Additional run 3 | 4.984 ms |
| Additional run 4 | 2.277 ms |
| Additional run 5 | 2.588 ms |
| Additional run 6 | 2.062 ms |

All eight executions used the index scan and returned 15,371 rows.

The eight recorded values have:

- Average execution time: approximately 3.973 ms.
- Median execution time: 3.681 ms.
- Minimum execution time: 2.062 ms.
- Maximum execution time: 6.822 ms.

These are measurements from the executions shared during the experiment, not a controlled benchmark with identical cache conditions.

### 4.6 Sequential-Scan Comparison

A comparison was performed with index and bitmap scans disabled for the transaction.

The resulting plan used a Sequential Scan.

The captured screenshot reported:

| Measurement | Result |
|---|---:|
| Scan method | Sequential Scan |
| Rows returned | 15,371 |
| Rows removed by filter | 84,629 |
| Shared buffer hits | 935 |
| Planning time | 0.328 ms |
| Execution time | 7.959 ms |

Another sequential-scan execution reported 8.396 ms. The screenshot evidence uses the 7.959 ms result.

### 4.7 Execution-Plan Interpretation

**Indexed execution**

The indexed plans used:

- Index Scan on `idx_performance_applications_applied_at`.
- Index condition on the specified timestamp range.
- 15,371 returned rows.
- 189 shared buffer hits in the captured indexed plans.

The first screenshot recorded 6.822 ms, while the second recorded 3.213 ms.

**Sequential-scan comparison**

The sequential-scan plan used:

- Sequential Scan on the benchmark table.
- 15,371 returned rows.
- 84,629 rows removed by the filter.
- 935 shared buffer hits.

The captured sequential-scan execution took 7.959 ms.

### 4.8 Interpretation and Limitations

The date index allowed PostgreSQL to use an Index Scan instead of reading the entire table through a Sequential Scan.

The screenshot comparison shows 3.213 ms for one indexed execution and 7.959 ms for the sequential-scan execution. This is approximately 59.6% lower execution time in those two captured runs.

However, the indexed executions varied from 2.062 ms to 6.822 ms. The sequential-scan comparison is not a controlled cold-cache versus warm-cache experiment.

The results therefore demonstrate that the date index provides an efficient access path for this benchmark query, but they do not establish a guaranteed performance improvement for every workload.

### 4.9 Evidence

**Indexed date-range execution — first captured run**

![Date range index run 1](../screenshots/performance/01_date_range_index_run_1.png)

**Indexed date-range execution — second captured run**

![Date range after index](../screenshots/performance/02_date_range_after_index.png)

**Sequential-scan comparison**

![Date range sequential comparison](../screenshots/performance/03_date_range_sequential_comparison.png)

---

# Part C: Production Query-Plan Analysis

## 5. Eligibility View Analysis

The `public.eligible_student_jobs` view identifies jobs for which students satisfy the eligibility requirements.

The eligibility logic considers:

- Graduation year.
- Minimum CGPA.
- Active backlog restrictions.
- Open job status.
- Required skills.
- Student skill matching.

### 5.1 Analysis Query

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM public.eligible_student_jobs;
```

### 5.2 Observed Results

The captured execution plan reported:

| Measurement | Result |
|---|---:|
| Rows returned | 17 |
| Execution time | 0.297 ms |
| Planning time | 6.420 ms |
| Shared buffer hits during execution | 5 |
| Shared buffer hits during planning | 460 |
| Planning buffers dirtied | 1 |

The plan used:

- Hash Join.
- Hash Anti Join.
- Hash Join for student and job eligibility matching.
- Sequential scans on small tables.
- A hashed subplan for student skill matching.

The plan showed:

- 10 student records scanned.
- 5 open jobs scanned.
- 13 job-required-skill records scanned.
- 30 student-skill records scanned.
- 5 company records scanned.
- 17 eligible student-job combinations returned.

### 5.3 Interpretation

The view completed in 0.297 ms for the current demonstration dataset.

PostgreSQL used hash-based joins and sequential scans because the participating tables contain relatively few records.

The execution plan does not indicate a need to add more indexes to these small tables solely to eliminate sequential scans.

The planning time was higher than the execution time. This is not unusual for a query involving a view with multiple joins and subqueries, particularly when the actual data volume is small.

### 5.4 Evidence

![Eligibility view execution plan](../screenshots/performance/04_eligibility_view_execution_plan.png)

---

# Part D: Database Monitoring

## 6. Database Cache Statistics

PostgreSQL database statistics were inspected using `pg_stat_database`.

The captured monitoring query returned:

| Metric | Captured Value |
|---|---:|
| Connected sessions | 17 |
| Committed transactions | 4,461 |
| Rolled-back transactions | 24 |
| Blocks read | 1,851 |
| Cache blocks hit | 175,338 |
| Cache hit ratio | 98.96% |

A cache hit ratio of 98.96% indicates that most block accesses recorded in these database statistics were served from PostgreSQL shared buffers.

The cache hit ratio is cumulative for the database statistics period. It is not a measurement of the cache hit ratio for one specific query.

### Evidence

![Database cache statistics](../screenshots/performance/05_database_cache_statistics.png)

---

## 7. Database Session Monitoring

Database sessions were inspected using PostgreSQL's `pg_stat_activity` view.

The monitoring query included:

- Process ID.
- Database username.
- Application name.
- Session state.
- Wait event type.
- Wait event.
- Query or transaction duration.
- Query preview.

The captured session output contained 17 rows, primarily pgAdmin connections in the idle state.

One connection was identified as `idle in transaction`:

| Field | Observed Value |
|---|---|
| PID | 23288 |
| Application | pgAdmin 4 |
| Session state | idle in transaction |
| Reported transaction age in a follow-up check | 00:36:49.46593 |

An idle connection is not necessarily a problem. However, a connection that remains idle in a transaction deserves attention because it can retain transaction resources and potentially interfere with vacuum cleanup or lock availability.

The session was identified for investigation. Its presence in the monitoring output does not by itself prove that it caused blocking or a performance problem.

### Evidence

![Database session monitoring](../screenshots/performance/06_database_session_monitoring.png)

---

## 8. Database Size

The total database size was inspected using PostgreSQL's database-size functions.

```sql
SELECT
    current_database() AS database_name,
    pg_size_pretty(
        pg_database_size(current_database())
    ) AS total_database_size;
```

The captured result was:

| Database | Total Size |
|---|---:|
| smart_placement_db | 24 MB |

This represents the database's total allocated storage, not just the size of the ten application tables.

### Evidence

![Database size](../screenshots/performance/07_database_size.png)

---

## 9. Table and Index Storage Analysis

Table and index storage were inspected using PostgreSQL relation-size functions and `pg_stat_user_tables`.

The analysis covered:

- Table heap size.
- Index size.
- Total relation size.
- Storage distribution across the ten production tables.

The captured output reported:

| Table | Table Size | Index Size | Total Size |
|---|---:|---:|---:|
| applications | 8 KB | 48 KB | 56 KB |
| interviews | 8 KB | 32 KB | 48 KB |
| application_status_history | 8 KB | 32 KB | 48 KB |
| offers | 8 KB | 32 KB | 40 KB |
| students | 8 KB | 32 KB | 40 KB |
| skills | 8 KB | 32 KB | 40 KB |
| companies | 8 KB | 16 KB | 32 KB |
| jobs | 8 KB | 16 KB | 24 KB |
| student_skills | 8 KB | 16 KB | 24 KB |
| job_required_skills | 8 KB | 16 KB | 24 KB |

The table heaps were reported as 8,192 bytes each.

Index storage exceeded heap storage on some small tables because indexes have their own page and metadata overhead.

Primary-key and unique indexes were retained because they enforce database integrity.

### Evidence

![Table and index storage](../screenshots/performance/08_table_index_storage.png)

---

# 10. Index Optimization Decisions

The experiments demonstrated that different queries benefit from different index access paths.

| Query Pattern | Index / Strategy | Decision |
|---|---|---|
| Application lookup by job ID | B-tree on `job_id` | Retain |
| Student-job uniqueness | Unique `(student_id, job_id)` | Retain |
| Date-range lookup | B-tree on `applied_at` in benchmark schema | Retain in benchmark |
| Small-table reporting | Sequential scans | No additional index justified |
| Eligibility matching | Existing primary-key and unique indexes | Retain |

The benchmark date index belongs to `performance_lab`. It is not an additional production index.

The production index on `applications.job_id` is defined in `sql/08_indexes.sql`.

No additional production indexes were justified by the query plans examined during this phase.

---

# 11. Overall Findings

Phase 4 examined database performance through synthetic benchmarks, execution-plan analysis, and PostgreSQL monitoring.

Key findings:

1. A dedicated `job_id` index reduced the captured execution time for the selective synthetic job lookup from 5.215 ms to 0.248 ms.
2. A dedicated `applied_at` index provided an index-based access path for date-range filtering in the benchmark dataset.
3. The indexed date-range executions returned 15,371 records and reported 189 shared buffer hits.
4. The sequential-scan comparison returned the same records but reported 84,629 rows removed by the filter and 935 shared buffer hits.
5. PostgreSQL used hash-based joins and sequential scans for the small production eligibility-view dataset.
6. The eligibility view completed in 0.297 ms in the captured execution.
7. Database monitoring showed a cache hit ratio of 98.96%.
8. The main database occupied approximately 24 MB.
9. Table and index storage were examined across all ten production tables.
10. Session monitoring identified an `idle in transaction` connection for further investigation.

---

# 12. Limitations and Future Work

The following limitations apply:

- Benchmark records are synthetic.
- The main demonstration dataset is small.
- Tests were performed on a local machine.
- No sustained concurrent-user workload was simulated.
- Execution times depend on cache state and local system activity.
- Index write overhead was not measured.
- The cache hit ratio is cumulative rather than query-specific.
- No production-scale workload or distributed deployment was evaluated.

Possible future improvements include:

- Larger and more realistic datasets.
- Concurrent workload benchmarking.
- Query-statistics collection using `pg_stat_statements`.
- Long-running monitoring under sustained workloads.
- Write-performance and index-maintenance measurements.

---

# 13. Conclusion

Phase 4 established a performance-analysis and monitoring process for the Smart Placement Management System.

The project now includes large-dataset index experiments, date-range query optimization, execution-plan analysis, eligibility-view evaluation, database session monitoring, cache statistics, and storage analysis.

The experiments demonstrate how PostgreSQL chooses between sequential scans, index scans, bitmap scans, hash joins, and aggregation operations depending on query conditions and data size.

They also demonstrate that adding indexes indiscriminately is not an effective optimization strategy. Indexes should be justified by query patterns, selectivity, execution plans, storage overhead, and workload characteristics.

The phase provides measurable performance evidence and a foundation for further database optimization.