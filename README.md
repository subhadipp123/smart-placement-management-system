# Smart Placement Management System

A database-focused campus recruitment management system built with **PostgreSQL 18, SQL, and PL/pgSQL**. The project models the recruitment lifecycle from student eligibility and application submission to interviews, selection, offer management, and placement analytics.

Beyond database design and workflow implementation, the project includes transaction and concurrency testing, audit logging, role-based security, backup and recovery validation, query optimization, and database monitoring.

**Repository:** [smart-placement-management-system](https://github.com/subhadipp123/smart-placement-management-system)

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Technology Stack](#2-technology-stack)
3. [System Architecture](#3-system-architecture)
4. [Database Design](#4-database-design)
5. [Eligibility and Business Rules](#5-eligibility-and-business-rules)
6. [Recruitment Workflow](#6-recruitment-workflow)
7. [Database Functions](#7-database-functions)
8. [Audit Logging and Security](#8-audit-logging-and-security)
9. [Reporting and Analytics](#9-reporting-and-analytics)
10. [Transaction and Concurrency Testing](#10-transaction-and-concurrency-testing)
11. [Backup and Recovery](#11-backup-and-recovery)
12. [Performance Optimization](#12-performance-optimization)
13. [Database Monitoring](#13-database-monitoring)
14. [Testing and Validation](#14-testing-and-validation)
15. [Installation and Setup](#15-installation-and-setup)
16. [Repository Structure](#16-repository-structure)
17. [Project Evidence and Screenshots](#17-project-evidence-and-screenshots)
18. [Known Limitations and Future Improvements](#18-known-limitations-and-future-improvements)

---

# 1. Project Overview

Campus placement management involves several connected operations:

- Maintaining student and company information.
- Publishing job openings with eligibility criteria.
- Matching students with suitable opportunities.
- Preventing duplicate applications.
- Managing application statuses and interview rounds.
- Recording interview outcomes.
- Creating and processing employment offers.
- Calculating placement statistics.
- Maintaining reliable and auditable database operations.

The Smart Placement Management System implements these operations through a relational PostgreSQL database.

The project emphasizes database-level correctness, integrity, security, reliability, and performance rather than frontend or backend application development.

### Project objectives

- Design a normalized relational database.
- Implement recruitment operations using SQL and PL/pgSQL.
- Enforce business rules through constraints and database functions.
- Handle concurrent operations safely.
- Maintain application status history.
- Apply role-based database permissions.
- Validate logical backup and recovery.
- Analyze query execution plans and optimize indexes.
- Monitor database activity, storage, and cache performance.

### Current implementation summary

| Component | Verified result |
|---|---:|
| PostgreSQL version | 18.6 |
| Public tables | 10 |
| Views | 1 |
| Core PL/pgSQL functions | 6 |
| Public constraints | 93 |
| Public indexes | 17 |
| Main database size | Approximately 24 MB |
| Performance benchmark dataset | 100,000 synthetic rows |
| Completed development phases | 5 |

---

# 2. Technology Stack

| Technology | Purpose |
|---|---|
| PostgreSQL 18.6 | Relational database management system |
| SQL | Schema creation, data manipulation, reporting, and validation |
| PL/pgSQL | Database workflow functions and business logic |
| pgAdmin 4 | Database administration and query execution |
| EXPLAIN ANALYZE | Query execution-plan analysis |
| pg_dump | Logical database backup |
| pg_restore | Database restoration |
| Git | Version control |
| GitHub | Source-code hosting and project documentation |

The project was developed and tested on a local Windows environment using PostgreSQL 18.6.

---

# 3. System Architecture

The project follows a database-centric architecture.

```text
                 Smart Placement Management System
                                |
                                v
                       PostgreSQL Database
                                |
             +------------------+------------------+
             |                  |                  |
             v                  v                  v
        Core Tables       PL/pgSQL Functions    Reporting
             |                  |                  |
             v                  v                  v
       Data Integrity     Recruitment Workflow   SQL Queries
             |                  |                  |
             v                  v                  v
       Constraints       Transaction Control    Analytics
             |
             v
       Audit History
             |
             v
       Database Security
             |
             v
       Backup, Recovery and Monitoring
```

### Main database components

- **Data layer:** Ten relational tables.
- **Eligibility layer:** `eligible_student_jobs` view.
- **Business logic layer:** Six PL/pgSQL functions.
- **Integrity layer:** Primary keys, foreign keys, unique constraints, check constraints, and indexes.
- **Audit layer:** Application status transition history.
- **Security layer:** PostgreSQL roles and restricted permissions.
- **Performance layer:** Dedicated benchmark schema and execution-plan analysis.
- **Recovery layer:** Custom-format logical backup and restoration verification.

The `performance_lab` schema is separate from the main `public` application schema.

---

# 4. Database Design

The public schema contains ten related tables.

| Table | Responsibility |
|---|---|
| `companies` | Stores recruiting company information |
| `students` | Stores student profiles and academic details |
| `skills` | Maintains the common skill catalog |
| `jobs` | Stores job openings and eligibility requirements |
| `student_skills` | Maps students to their skills |
| `job_required_skills` | Maps jobs to their required skills |
| `applications` | Stores student applications and current application statuses |
| `interviews` | Stores interview rounds, schedules, results, and feedback |
| `offers` | Stores compensation packages and offer responses |
| `application_status_history` | Records application status transitions and audit information |

### Database relationships

- One company can publish multiple jobs.
- One student can possess multiple skills.
- One skill can belong to multiple students.
- One job can require multiple skills.
- One student can apply to multiple jobs.
- One application can contain multiple interview rounds.
- One application can have at most one offer.
- One application can have multiple status-history records.

### Integrity mechanisms

The database uses:

- Primary keys for unique row identification.
- Foreign keys to maintain referential integrity.
- Unique constraints to prevent duplicate mappings and applications.
- Check constraints to validate permitted values.
- `NOT NULL` constraints for mandatory attributes.
- Indexes to support frequently used lookups and relationships.

Important uniqueness rules include:

- A student cannot apply to the same job more than once.
- A student-skill pair cannot be duplicated.
- A job-skill pair cannot be duplicated.
- An interview round number cannot be repeated within the same application.
- An application cannot have multiple offers.

### Database documentation

- [Entity Relationship Diagram](docs/er-diagram.md)
- [Requirements and Business Rules](docs/requirements.md)
- [Database Schema](sql/01_schema.sql)
- [Setup Guide](docs/setup-guide.md)

---

# 5. Eligibility and Business Rules

The system evaluates whether a student qualifies for a particular job.

A student is eligible when all applicable conditions are satisfied:

1. The student's CGPA meets the minimum required CGPA.
2. The student's graduation year matches the job requirement.
3. The student has no active backlogs unless the job permits them.
4. The student possesses every skill required by the job.
5. The job is currently open.

A job without any required skills passes the skills requirement.

### Eligibility view

The `eligible_student_jobs` view identifies currently eligible student-job combinations.

It combines student academic information, job requirements, and skill mappings.

The view represents eligibility based on current data. It does not independently exclude student-job pairs that already have applications; duplicate submission is prevented by the database's application uniqueness rule and submission function.

### Important distinction: Selected vs. Placed

A selected application does not automatically mean that a student is placed.

A student is considered placed only when they have at least one accepted offer.

Placement percentage is calculated as:

\[
\text{Placement Percentage} =
\frac{\text{Distinct placed students in a batch}}
{\text{Total students in that batch}} \times 100
\]

Students without applications remain part of the batch denominator.

If a student has multiple accepted offers, that student is counted only once in placement statistics.

---

# 6. Recruitment Workflow

The recruitment workflow is implemented through database functions.

```text
Student Eligibility
        |
        v
Application Submission
        |
        v
Application Shortlisting
        |
        v
Interview Scheduling
        |
        v
Interview Result Recording
        |
        v
Selection
        |
        v
Offer Creation
        |
        v
Offer Response
        |
        +----------------------+
        |                      |
        v                      v
     Accepted               Declined
        |
        v
 Student Considered Placed
```

Applications may also be rejected or withdrawn through permitted status transitions.

### Workflow rules

- An application must be eligible before submission.
- Duplicate applications are not permitted.
- Application status changes must follow allowed transitions.
- Interviews can be scheduled only when the application is in the appropriate status.
- Interview results cannot be overwritten once recorded.
- Selection requires at least one interview and all recorded interview rounds to be passed.
- Offers can be created only for selected applications.
- An offer can be responded to only while it is pending.
- Repeated offer responses are rejected.

Application status and offer status are maintained separately.

For example, an application can remain `selected` even after its associated offer becomes `accepted`.

---

# 7. Database Functions

Six core PL/pgSQL functions implement the recruitment workflow.

| Function | Responsibility |
|---|---|
| `submit_application(BIGINT, BIGINT)` | Validates and submits a student-job application |
| `change_application_status(BIGINT, TEXT, TEXT)` | Validates status transitions, updates application status, and records audit history |
| `schedule_interview(BIGINT, INTEGER, TEXT, TIMESTAMPTZ)` | Schedules an interview round |
| `record_interview_result(BIGINT, INTEGER, TEXT, TEXT)` | Records interview outcomes and feedback |
| `create_offer(BIGINT, NUMERIC, TIMESTAMPTZ)` | Creates an offer for a selected application |
| `respond_to_offer(BIGINT, TEXT, TIMESTAMPTZ)` | Processes offer acceptance or decline |

### Transaction safety

The functions validate input and enforce workflow requirements before making changes.

Row locking is used in important operations to reduce race conditions when multiple transactions attempt to modify the same application, interview, or offer.

The application status function uses a row-level lock and records the status change in the audit table within the same transaction.

If the status update or audit insertion fails, the transaction does not leave a partially completed status change.

[Function implementation](sql/04_functions.sql)

---

# 8. Audit Logging and Security

This phase introduced application status auditing and database role-based access control.

## 8.1 Application Status History

The `application_status_history` table records application status transitions.

| Column | Data type | Purpose |
|---|---|---|
| `history_id` | BIGINT | Unique audit record identifier |
| `application_id` | BIGINT | Related application |
| `old_status` | VARCHAR | Previous application status |
| `new_status` | VARCHAR | New application status |
| `changed_at` | TIMESTAMPTZ | Time of the status change |
| `changed_by` | TEXT | Database session user |
| `reason` | TEXT | Optional explanation for the change |

### Audit behavior

- A successful status change creates an audit record.
- Failed status transitions do not create audit records.
- Audit records are inserted as part of the same transaction as the status update.
- Rolling back a transaction also rolls back its audit entry.
- The audit table uses a foreign key to associate history with applications.
- The table includes constraints to prevent invalid or unchanged status transitions.

The audit system records application status transitions; it is not a complete audit log of every database operation or every column change.

## 8.2 Role-Based Access Control

The database defines four application-related roles:

| Role | Responsibility |
|---|---|
| `placement_admin` | Administrative application operations |
| `placement_admin_login` | Login role inheriting administrative permissions |
| `placement_reporter` | Read-only reporting access |
| `placement_function_owner` | Restricted ownership role for controlled function execution |

### Permission design

- The administrator can read, insert, and delete application records but does not receive direct application-table `UPDATE` permission.
- The reporting role receives read-only access.
- The function-owner role receives the specific permissions needed by the security-definer status function.
- The function-owner role is restricted to updating the application status column rather than unrestricted application updates.
- Direct insertion into the audit-history table is denied to the administrative login role.
- The `PUBLIC` role does not have schema `CREATE` permission.
- Function execution privileges are restricted according to the role design.

The status-change function uses `SECURITY DEFINER` with a controlled search path and schema-qualified table references.

### Security validation

The implementation was checked for:

- Role existence and role attributes.
- Table-level privileges.
- Schema-level privileges.
- Function execution privileges.
- Direct application updates being denied to the restricted login role.
- Direct audit-history insertion being denied to the restricted login role.

**Important implementation detail:** Restricted-role tests used `SET ROLE placement_admin_login` in the PostgreSQL session. This validates effective role permissions, but `SESSION_USER` remains the original database login. Therefore, audit entries in those tests can show `postgres` as `changed_by`; this is not proof that a separate login identity was used.

---

# 9. Reporting and Analytics

The project includes SQL reports for recruitment and placement analysis.

| Query | Purpose |
|---|---|
| [01 — Eligible Students](queries/01_eligible_students.sql) | Lists eligible student-job pairs |
| [02 — Application List](queries/02_application_list.sql) | Displays application details |
| [03 — Interview List](queries/03_interview_list.sql) | Displays interview schedules and outcomes |
| [04 — Offer List](queries/04_offer_list.sql) | Displays offer details and responses |
| [05 — Placed Students](queries/05_placed_students.sql) | Lists each placed student once |
| [06 — Placement Percentage by Year](queries/06_placement_percentage_by_year.sql) | Calculates batch-wise placement percentages |
| [07 — Company Recruitment Summary](queries/07_company_recruitment_summary.sql) | Summarizes recruitment by company |
| [08 — Application Status Summary](queries/08_application_status_summary.sql) | Summarizes current application statuses |
| [09 — Offer Outcome Summary](queries/09_offer_outcome_summary.sql) | Summarizes offer outcomes and accepted packages |

### Reporting considerations

- Placement reports count distinct students rather than accepted offers.
- Students without applications remain in the placement denominator.
- Application status summaries represent current status distribution, not a historical conversion funnel.
- Accepted-package statistics are calculated per accepted offer, not per distinct student.

### Original demonstration dataset

The original sample data includes:

| Record type | Count |
|---|---:|
| Companies | 5 |
| Students | 10 |
| Skills | 8 |
| Jobs | 6 |
| Student-skill mappings | 30 |
| Job-required-skill mappings | 13 |
| Applications | 8 |
| Interviews | 4 |
| Offers | 3 |

The original demonstration outcomes include accepted, pending, and declined offers, along with selected and rejected applications.

The original sample reporting scenario has one placed student in the 2027 batch: **12.50% placement (1 out of 8 students).**

These counts describe the original demonstration build, not the later restore-test database used for Phase 5 workflow validation.

---

# 10. Transaction and Concurrency Testing

The first development phase focused on transaction correctness and concurrent database operations.

### Scenarios tested

- Concurrent duplicate application submissions.
- Concurrent offer responses.
- Concurrent interview result recording.
- Concurrent application status changes.
- Transaction rollback and atomicity.

### Key objectives

- Prevent duplicate student-job applications.
- Prevent conflicting updates to the same workflow record.
- Maintain consistent offer and interview outcomes.
- Ensure failed transactions do not leave partial data.
- Validate the use of row-level locking and transaction boundaries.

Tests were executed using the main and separate verification databases as appropriate.

The concurrency tests were performed as targeted database checks rather than as a single automated load-testing suite.

---

# 11. Backup and Recovery

The third phase focused on logical backup, restoration, and data-integrity verification.

## 11.1 Backup method

A PostgreSQL custom-format logical backup was created using `pg_dump`.

The backup was generated for the main database using PostgreSQL 18.6 tools.

```powershell
& "C:\Program Files\PostgreSQL\18\bin\pg_dump.exe" `
  -U postgres `
  -d smart_placement_db `
  -F c `
  -f "backups\smart_placement_db_2026-12-28.backup"
```

The archive was approximately 928 KB.

The backup was inspected using `pg_restore -l` to verify that it was a valid custom-format archive and contained the expected database objects.

## 11.2 Restoration

The backup was restored into a separate database:

`smart_placement_restore_test_db`

The restoration used `pg_restore` with error checking enabled.

```powershell
& "C:\Program Files\PostgreSQL\18\bin\pg_restore.exe" `
  -U postgres `
  -d smart_placement_restore_test_db `
  --verbose `
  --exit-on-error `
  "backups\smart_placement_db_2026-12-28.backup"
```

The original main database was not overwritten.

## 11.3 Recovery verification

The restored database was checked for:

- Expected tables and views.
- Core PL/pgSQL functions.
- Constraints and indexes.
- Application and audit-history records.
- Schema permissions.
- Benchmark schema objects.
- Data consistency between source and restored databases.

MD5 checksums and row counts were compared for all ten public tables.

The source and restored table checksums matched.

The restored `performance_lab.applications` table was also checked against the original benchmark data.

A workflow function was executed inside a transaction and rolled back to verify that the restored function behaved correctly without leaving test changes behind.

### Backup details

| Property | Result |
|---|---|
| Format | PostgreSQL custom archive |
| Tool | `pg_dump` |
| Restore tool | `pg_restore` |
| PostgreSQL version | 18.6 |
| Restore target | `smart_placement_restore_test_db` |
| Main database overwritten | No |
| Table checksum comparison | Matched for all 10 public tables |
| Benchmark data verification | Completed |

### Backup safety

Backup files are excluded from Git using `.gitignore`.

The backup archive is not intended to be published to a public repository because it contains database records.

[Backup and Recovery Documentation](docs/backup_recovery.md)

---

# 12. Performance Optimization

The fourth phase focused on query execution plans, index selection, benchmark comparisons, and database performance analysis.

A separate `performance_lab` schema was used to avoid mixing synthetic benchmark data with the application dataset.

## 12.1 Benchmark dataset

The benchmark table contains:

- 100,000 synthetic application records.
- 1,000 distinct job IDs.
- Approximately 100 applications per job.
- Synthetic application dates and status values.

The benchmark was used to compare sequential scans, bitmap scans, and index scans.

## 12.2 Job lookup optimization

A B-tree index was evaluated for job-based application retrieval.

```sql
CREATE INDEX applications_job_id_idx
ON performance_lab.applications (job_id);
```

The measured job lookup returned 100 matching records.

The original captured comparison was:

| Measurement | Before index | After index |
|---|---:|---:|
| Execution plan | Sequential Scan | Bitmap Index Scan + Bitmap Heap Scan |
| Returned rows | 100 | 100 |
| Shared buffer hits | 935 | 102 |
| Execution time | 5.215 ms | 0.248 ms |

The captured executions showed approximately **95.2% lower execution time** for this specific lookup.

These are individual local benchmark measurements, not repeated-run averages. Buffer hits represent cached page access, not physical disk reads.

## 12.3 Date-range index optimization

A second optimization exercise examined filtering applications by `applied_at`.

A B-tree index was added:

```sql
CREATE INDEX idx_performance_applications_applied_at
ON performance_lab.applications (applied_at);
```

The date-range query returned 15,371 rows.

### Execution-plan comparison

| Measurement | Sequential scan | Indexed scan |
|---|---:|---:|
| Returned rows | 15,371 | 15,371 |
| Execution time in captured run | 7.959 ms | 3.213 ms |
| Plan | Sequential Scan | Index Scan |

The individual captured comparison showed approximately **59.6% lower execution time** in the indexed run.

The eight indexed runs were:

`6.822, 3.213, 5.687, 4.149, 4.984, 2.277, 2.588, 2.062 ms`

| Statistic | Indexed execution time |
|---|---:|
| Average | 3.973 ms |
| Median | 3.681 ms |
| Minimum | 2.062 ms |
| Maximum | 6.822 ms |

The sequential and indexed measurements were not collected under a fully controlled cache-state experiment. The percentage comparison should therefore be interpreted as an observed run comparison, not a universal performance guarantee.

## 12.4 Composite index analysis

The benchmark also examined the leftmost-prefix behavior of the composite index:

`(student_id, job_id)`

Observed behavior:

- Filtering by `student_id` can use the composite index.
- Filtering by both `student_id` and `job_id` can use the composite index.
- Filtering only by `job_id` uses the separate job ID index.

No additional composite index was justified by the tested query patterns.

## 12.5 Production query plans

The following production queries were examined:

- Application status summary.
- Company-wise job count.
- Student application report.
- Eligibility view.

The production tables are small, so the observed plans were generally efficient without additional indexes.

The eligibility view execution completed in approximately **0.297 ms** in the recorded plan.

No additional indexes were added merely to force index usage on small tables.

## 12.6 Index trade-offs

Indexes improve some read operations but also introduce costs:

- Additional disk storage.
- Index maintenance during inserts and updates.
- Potentially higher write overhead.
- More objects for PostgreSQL to maintain.

Index decisions were based on query patterns and measured execution plans rather than adding indexes indiscriminately.

[Detailed Performance Analysis](docs/performance-analysis.md)

---

# 13. Database Monitoring

Database monitoring was performed using PostgreSQL statistics and catalog views.

### Monitoring areas

- Database connection count.
- Transaction commits and rollbacks.
- Shared block reads and cache hits.
- Cache hit ratio.
- Active and idle sessions.
- Database size.
- Table and index storage.
- Table statistics.

### Recorded monitoring results

| Metric | Observed result |
|---|---:|
| Main database size | Approximately 24 MB |
| Connected sessions in captured snapshot | 17 |
| Transaction commits | 4,461 |
| Transaction rollbacks | 24 |
| Shared block reads | 1,851 |
| Shared buffer hits | 175,338 |
| Cache hit ratio | 98.96% |

The cache hit ratio was calculated from the captured PostgreSQL statistics.

These values represent a monitoring snapshot, not permanent database characteristics.

### Session monitoring

An `idle in transaction` session was identified during monitoring.

It was recorded as a potential operational concern because long-running open transactions can retain locks and delay cleanup operations.

The session was identified but was not terminated as part of the recorded validation. The project therefore does not claim that the session issue was resolved.

### Storage monitoring

The main database was approximately 24 MB.

Table and index sizes were inspected to understand storage distribution and index overhead.

---

# 14. Testing and Validation

Testing was carried out across five development phases.

| Phase | Focus | Result |
|---|---|---|
| Phase 1 | Transaction correctness and concurrency | Completed |
| Phase 2 | Audit logging and database security | Completed |
| Phase 3 | Backup and recovery | Completed |
| Phase 4 | Performance optimization and monitoring | Completed |
| Phase 5 | Final integration, negative testing, and project evaluation | Completed |

## Phase 1 — Transaction and Concurrency

Validated concurrent application submission, offer responses, interview results, application status updates, and transaction rollback behavior.

## Phase 2 — Audit Logging and Security

Validated:

- Audit-history table structure.
- Successful status-change logging.
- Failed status-change rejection without an audit entry.
- Transaction rollback removing its audit entry.
- Role permissions.
- Restricted function execution.
- Denial of direct application updates.
- Denial of direct audit-history insertion.

## Phase 3 — Backup and Recovery

Validated:

- Custom-format logical backup.
- Archive inspection.
- Separate database restoration.
- Restored object counts.
- Data row counts and checksums.
- Restored function execution.
- Schema permissions.
- Benchmark data restoration.

## Phase 4 — Performance and Monitoring

Validated:

- Sequential scan and index scan behavior.
- Job-based lookup optimization.
- Date-range index optimization.
- Composite index usage.
- Production query execution plans.
- Database cache statistics.
- Session monitoring.
- Database and index storage.

## Phase 5 — Final Integration and Evaluation

The final workflow was tested in the restored database, keeping the main database unchanged.

The end-to-end workflow included:

1. Submission of an eligible application.
2. Shortlisting.
3. Moving the application to the interviewing stage.
4. Scheduling a technical interview.
5. Recording a passed interview result.
6. Selecting the candidate.
7. Creating an offer.
8. Accepting the offer.
9. Verifying application status and audit-history records.

The test used Ananya Das and the Cloud Support Intern job in `smart_placement_restore_test_db`.

The resulting application was selected, the technical interview was passed, and an 8 LPA offer was accepted.

### Negative testing

The final integration checks also verified:

- An invalid application status transition is rejected.
- An unsupported status value is rejected.
- Interview scheduling for an application in the wrong state is rejected.
- A repeated response to an already accepted offer is rejected.
- Application, interview, offer, and audit records have no detected orphan references.
- Duplicate student-job applications were not detected.
- Duplicate interview rounds were not detected.
- Multiple offers for one application were not detected.

The invalid interview-result branch was not independently validated through a dedicated negative test in the final phase; the attempted check was abandoned rather than counted as a completed test.

### Phase 5 scope

No new screenshots, folders, or files were added for Phase 5. Existing database results and earlier phase evidence were used for final evaluation.

---

# 15. Installation and Setup

## Prerequisites

- PostgreSQL 18.
- pgAdmin 4.
- Git.
- A local copy of this repository.

All demonstration records are fictional.

## Step 1 — Clone the repository

```bash
git clone https://github.com/subhadipp123/smart-placement-management-system.git
```

Move into the project directory:

```bash
cd smart-placement-management-system
```

## Step 2 — Create a database

Open pgAdmin and connect to your PostgreSQL server.

Open the Query Tool for the `postgres` database and execute:

```sql
CREATE DATABASE smart_placement_db;
```

Refresh the Databases node and open a new Query Tool connected specifically to `smart_placement_db`.

Verify the connection:

```sql
SELECT current_database();
```

## Step 3 — Execute the SQL build scripts

Execute the following files in order:

| Order | File | Purpose |
|---:|---|---|
| 1 | `sql/01_schema.sql` | Creates the relational schema |
| 2 | `sql/02_sample_data.sql` | Inserts companies, students, skills, jobs, and mappings |
| 3 | `sql/03_views.sql` | Creates the eligibility view |
| 4 | `sql/04_functions.sql` | Creates the core workflow functions |
| 5 | `sql/05_sample_applications.sql` | Creates sample applications |
| 6 | `sql/06_sample_workflow.sql` | Executes the primary sample workflow |
| 7 | `sql/07_additional_sample_outcomes.sql` | Adds additional sample outcomes |
| 8 | `sql/08_indexes.sql` | Creates the additional application lookup index |

These are fresh-install scripts, not repeatable migrations.

Execute each complete file once and inspect the result before moving to the next file.

Some scripts contain multiple transaction blocks. If an error occurs, stop and investigate the database state rather than blindly rerunning the script.

**Important:** The Phase 2 audit-history and role-security implementation must also be present in the SQL definitions used for a clean rebuild. Do not assume that the original eight-file setup sequence alone recreates every later security and audit change unless the corresponding schema and function definitions have been updated to include them.

## Step 4 — Verify database objects

Check public table count:

```sql
SELECT COUNT(*) AS public_table_count
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE';
```

Check the eligibility view:

```sql
SELECT *
FROM public.eligible_student_jobs;
```

Check the core functions:

```sql
SELECT
    routine_name,
    routine_type
FROM information_schema.routines
WHERE routine_schema = 'public'
ORDER BY routine_name;
```

The completed database should contain ten public tables, one eligibility view, and six core workflow functions.

## Step 5 — Run reporting queries

Execute the SQL files inside `queries/` to inspect eligibility, applications, interviews, offers, placement percentages, and company recruitment summaries.

## Step 6 — Optional performance benchmark

The performance benchmark is separate from the normal demonstration build.

Use the SQL files under `performance/` to create and inspect the synthetic benchmark dataset.

Do not run benchmark setup scripts against the main application database without understanding their effects.

For the full procedure, refer to [Performance Analysis](docs/performance-analysis.md).

## Additional setup documentation

[Detailed Setup Guide](docs/setup-guide.md)

---

# 16. Repository Structure

The project repository is organized as follows:

```text
smart-placement-management-system/
│
├── sql/
│   ├── 01_schema.sql
│   ├── 02_sample_data.sql
│   ├── 03_views.sql
│   ├── 04_functions.sql
│   ├── 05_sample_applications.sql
│   ├── 06_sample_workflow.sql
│   ├── 07_additional_sample_outcomes.sql
│   ├── 08_indexes.sql
│   ├── inspect_indexes.sql
│   ├── verify_sample_data.sql
│   └── verify_schema.sql
│
├── queries/
│   ├── 01_eligible_students.sql
│   ├── 02_application_list.sql
│   ├── 03_interview_list.sql
│   ├── 04_offer_list.sql
│   ├── 05_placed_students.sql
│   ├── 06_placement_percentage_by_year.sql
│   ├── 07_company_recruitment_summary.sql
│   ├── 08_application_status_summary.sql
│   └── 09_offer_outcome_summary.sql
│
├── tests/
│   └── SQL validation scripts
│
├── performance/
│   └── Benchmark setup and execution-plan scripts
│
├── docs/
│   ├── er-diagram.md
│   ├── requirements.md
│   ├── setup-guide.md
│   ├── performance-analysis.md
│   └── backup_recovery.md
│
├── screenshots/
│   ├── concurrency/
│   ├── audit-logging/
│   ├── backup-recovery/
│   └── performance/
│
├── .gitignore
└── README.md
```

The screenshot folder names above describe the intended organization of the phase evidence. Keep the actual repository paths consistent with the image links in this README.

Backup archives and generated files are excluded from version control through `.gitignore`.

---

# 17. Project Evidence and Screenshots

The following screenshots document the implementation and testing performed during Phases 1–4.

Phase 5 intentionally introduced no additional screenshots.

## Phase 1 — Database Design, Workflow and Transaction Testing

The original screenshot collection contains evidence of table creation, constraints, sample data, eligibility checks, application submission, interviews, offers, placement reports, and the initial job-lookup benchmark.

### Database schema and constraints

| Screenshot | Description |
|---|---|
| `01_companies_table.png` | Companies table |
| `02_students_table.png` | Students table |
| `03_skills_table.png` | Skills table |
| `04_jobs_table.png` | Jobs table |
| `05_student_skills_table.png` | Student-skill mapping |
| `06_job_required_skills_table.png` | Job-required-skill mapping |
| `07_applications_table.png` | Applications table |
| `08_interviews_table.png` | Interviews table |
| `09_offers_table.png` | Offers table |
| `10_all_tables.png` | Table inventory |
| `11_constraint_counts.png` | Constraint verification |

### Data validation and eligibility

| Screenshot | Description |
|---|---|
| `12_invalid_cgpa_rejected.png` | Invalid CGPA rejected |
| `13_duplicate_email_rejected.png` | Duplicate student email rejected |
| `14_invalid_company_rejected.png` | Invalid company reference rejected |
| `15_sample_companies.png` | Sample company data |
| `16_sample_skills.png` | Sample skill data |
| `17_sample_students.png` | Sample student data |
| `18_sample_student_skills.png` | Student-skill mappings |
| `19_sample_jobs.png` | Sample job data |
| `20_sample_job_required_skills.png` | Required job skills |
| `21_sample_data_counts.png` | Sample record counts |
| `22_eligible_students.png` | Eligibility results |
| `23_eligibility_test_pass.png` | Eligibility validation |
| `24_eligibility_view_test.png` | Eligibility view verification |

### Application and interview workflow

| Screenshot | Description |
|---|---|
| `25_valid_application_submission.png` | Successful application submission |
| `26_ineligible_application_rejected.png` | Ineligible application rejected |
| `27_duplicate_application_rejected.png` | Duplicate application rejected |
| `28_sample_applications.png` | Sample application records |
| `29_shortlist_application.png` | Application shortlisting |
| `30_invalid_status_transition_rejected.png` | Invalid status transition rejected |
| `31_application_interviewing.png` | Application moved to interviewing |
| `32_scheduled_interview.png` | Interview scheduling |
| `33_interview_wrong_status_rejected.png` | Interview scheduling restriction |
| `34_interview_result_recorded.png` | Interview result recorded |
| `35_interview_result_overwrite_rejected.png` | Interview result overwrite rejected |
| `36_selection_pending_interview_rejected.png` | Selection rejected with pending interview |
| `37_application_selected.png` | Successful application selection |

### Offers and placement reports

| Screenshot | Description |
|---|---|
| `38_pending_offer.png` | Pending offer |
| `39_offer_before_selection_rejected.png` | Offer creation before selection rejected |
| `40_offer_acceptance_test.png` | Offer acceptance validation |
| `41_early_offer_response_rejected.png` | Early offer response rejected |
| `42_repeated_offer_response_rejected.png` | Repeated offer response rejected |
| `43_offer_accepted.png` | Offer accepted |
| `44_placed_students.png` | Placed student report |
| `45_placement_percentage_by_year.png` | Placement percentage by graduation year |
| `46_multiple_offers_single_placement.png` | Multiple offers counted as one placement |
| `47_company_recruitment_summary.png` | Company recruitment summary |
| `48_pending_offer_scenario.png` | Pending offer scenario |
| `49_declined_offer_scenario.png` | Declined offer scenario |
| `50_rejected_application_scenario.png` | Rejected application scenario |
| `51_application_status_summary.png` | Application status summary |
| `52_offer_outcome_summary.png` | Offer outcome summary |

### Initial index analysis and rebuild

| Screenshot | Description |
|---|---|
| `53_existing_indexes.png` | Existing index inventory |
| `54_small_dataset_query_plan.png` | Small dataset query plan |
| `55_large_dataset_before_index.png` | Large dataset before index |
| `56_large_dataset_after_index.png` | Large dataset after index |
| `57_main_application_indexes.png` | Main application indexes |
| `58_fresh_database_rebuild.png` | Fresh database rebuild evidence |

## Phase 2 — Audit Logging and Database Security

The eight screenshots below document the audit-history implementation and restricted database permissions.

### Audit logging

![Audit history table created](screenshots/audit-logging/01_audit_history_table_created.png)

**01 — `01_audit_history_table_created`**

Audit-history table structure and its columns.

![Status change audit verified](screenshots/audit-logging/02_status_change_audit_verified.png)

**02 — `02_status_change_audit_verified`**

Successful application status change recorded in the audit history.

![Failed status change creates no history](<screenshots/audit-logging/03_Failed_status_ change_creates_ no_history.png>)

**03 — `03_Failed_status_ change_creates_ no_history`**

Failed status transition does not create an audit entry.

![Transaction rollback removes audit entry](screenshots/audit-logging/04_Transaction_rollback_also_removes_audit_entry.png)

**04 — `04_Transaction_rollback_also_removes_audit_entry`**

Transaction rollback also removes the associated audit entry.

### Role-based security

![Role permissions verified](screenshots/audit-logging/05_role_permissions_verified.png)

**05 — `05_role_permissions_verified`**

Verification of role permissions and function execution privileges.

![Restricted role function execution](screenshots/audit-logging/06_restricted_role_function_execution.png)

**06 — `06_restricted_role_function_execution`**

Restricted-role function execution.

![Direct update denied](screenshots/audit-logging/07_direct_update_denied.png)

**07 — `07_direct_update_denied`**

Direct application-table update denied.

![Direct audit insert denied](screenshots/audit-logging/08_direct_audit_insert_denied.png)

**08 — `08_direct_audit_insert_denied`**

Direct audit-history insertion denied.

## Phase 3 — Backup and Recovery

The following screenshots document the restoration and verification process.

![Restored table counts](screenshots/backup-recovery/01_restored_table_counts.png)

**01 — `01_restored_table_counts`**

Restored database table counts.

![Restored data verification](screenshots/backup-recovery/02_restored_data_verification.png)

**02 — `02_restored_data_verification`**

Data verification in the restored database.

![Restored functions](screenshots/backup-recovery/03_restored_functions.png)

**03 — `03_restored_functions`**

Verification of restored functions.

![Source restore checksum comparison](screenshots/backup-recovery/04_source_restore_checksum_comparison.png)

**04 — `04_source_restore_checksum_comparison`**

Source and restored table checksum comparison.

![Public schema permissions](screenshots/backup-recovery/05_public_schema_permissions.png)

**05 — `05_public_schema_permissions`**

Verification of restored schema permissions.

## Phase 4 — Performance Optimization and Monitoring

### Date-range query optimization

![Date range indexed run](screenshots/performance/01_date_range_index_run_1.png)

**01 — `01_date_range_index_run_1`**

Recorded indexed date-range query execution.

![Date range after index](screenshots/performance/02_date_range_after_index.png)

**02 — `02_date_range_after_index`**

Date-range query using the applied index.

![Sequential scan comparison](screenshots/performance/03_date_range_sequential_comparison.png)

**03 — `03_date_range_sequential_comparison`**

Sequential-scan comparison for the date-range query.

### Query plans and database monitoring

![Eligibility view execution plan](screenshots/performance/04_eligibility_view_execution_plan.png)

**04 — `04_eligibility_view_execution_plan`**

Eligibility view execution-plan evidence.

![Database cache statistics](screenshots/performance/05_database_cache_statistics.png)

**05 — `05_database_cache_statistics`**

Database cache and transaction statistics.

![Database session monitoring](screenshots/performance/06_database_session_monitoring.png)

**06 — `06_database_session_monitoring`**

Database session monitoring.

![Database size](screenshots/performance/07_database_size.png)

**07 — `07_database_size`**

Database size inspection.

![Table and index storage](screenshots/performance/08_table_index_storage.png)

**08 — `08_table_index_storage`**

Table and index storage analysis.

---

# 18. Known Limitations and Future Improvements

The current implementation is database-focused and intentionally does not include a frontend or backend API.

### Known limitations

- No web or desktop user interface.
- No application backend or REST API.
- Audit logging covers application status transitions, not every database change.
- The restricted-role security tests used `SET ROLE`; a separate login identity was not used for those checks.
- The reporting role has broad read access to public tables, which may require further restriction in a production environment.
- Concurrent changes to all eligibility inputs are not comprehensively coordinated by the application submission function.
- Some timestamp and cross-table chronology rules are not fully enforced.
- Reopening terminal applications and correcting completed interview results or offer responses are outside the current workflow.
- The benchmark dataset is synthetic and does not represent a production workload.
- The benchmark measurements depend on cache state, data distribution, hardware, and database activity.
- The detected idle-in-transaction session was not terminated as part of the monitoring exercise.
- The project does not implement point-in-time recovery or a cross-machine disaster-recovery exercise.
- The SQL validation scripts are stepwise tests, not a single automated test suite.

### Possible future improvements

- Build a frontend for students, recruiters, and administrators.
- Develop a backend API for database operations.
- Add more granular reporting permissions and row-level security where appropriate.
- Introduce a dedicated application audit framework for additional important data changes.
- Add automated regression testing.
- Add scheduled backup verification and recovery drills.
- Introduce controlled database migrations.
- Evaluate performance with larger and more realistic workloads.
- Improve operational monitoring and alerting.
- Add explicit retention and archival policies for application and audit data.

---

## Author

**Subhadip Pradhan**

Computer Science and Engineering

[GitHub Profile](https://github.com/subhadipp123)

[Project Repository](https://github.com/subhadipp123/smart-placement-management-system)

---

*Smart Placement Management System — A PostgreSQL-based database engineering project focused on data integrity, workflow correctness, security, recovery, and performance.*