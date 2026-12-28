# Backup and Recovery

## 1. Objective

Establish a reliable PostgreSQL backup and recovery procedure for the Smart Placement Management System and verify that database objects and records can be restored successfully.

## 2. Environment

- PostgreSQL: 18.6
- Backup format: Custom (`-Fc`)
- Backup utility: `pg_dump`
- Restore utility: `pg_restore`
- Operating System: Windows
- Main database: `smart_placement_db`
- Restore-test database: `smart_placement_restore_test_db`

## 3. Backup Creation

Backup command:

```powershell
pg_dump -Fc -f ".\backups\smart_placement_db_2026-12-28.backup"
```

The backup was created successfully.

- File size: 949,771 bytes
- Format: PostgreSQL Custom Archive
- Backup date: 28 December 2026

## 4. Backup Restoration

A separate database named `smart_placement_restore_test_db` was created.

The backup was restored using:

```powershell
pg_restore --verbose --exit-on-error --dbname="smart_placement_restore_test_db" ".\backups\smart_placement_db_2026-12-28.backup"
```

The restoration completed without reported errors.

## 5. Recovery Verification

The restored database was checked for:

- 10 public tables
- 6 stored functions
- `eligible_student_jobs` view
- Indexes, primary keys, foreign keys and constraints
- Application status audit history
- 100,000 benchmark records in `performance_lab.applications`

All 10 public tables had matching record counts and matching MD5 checksums between the original and restored databases.

The benchmark dataset also matched in record count, minimum ID and maximum ID.

## 6. Functional Recovery Test

The restored `change_application_status()` function was executed inside a transaction.

The test verified that:
1. Application status changed successfully.
2. An audit history record was created.
3. Rolling back the transaction reversed both changes.

The original restored test data remained unchanged after rollback.

## 7. Backup Security

The backup contains database records and schema information. It must not be committed to a public GitHub repository.

The following patterns are excluded through `.gitignore`:

- `backups/`
- `*.backup`
- `*.dump`

Generated Java benchmark files under `statistics/` are also excluded.

## 8. Conclusion

The PostgreSQL custom-format backup was successfully restored into an isolated test database. Structural, data-integrity and functional recovery checks passed.

This demonstrates that the backup is recoverable under the tested environment and provides a reproducible recovery procedure for the project.