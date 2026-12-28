/*
=========================================================
TEST 01: CONCURRENT DUPLICATE APPLICATION SUBMISSION
=========================================================

Database: smart_placement_db
Student ID: 5
Job ID: 6

Purpose:
Verify that two concurrent submissions for the same
student-job pair cannot create duplicate applications.

IMPORTANT:
Run Session A and Session B in TWO SEPARATE Query Tool
connections. Do not execute the entire file at once.
*/


/*
=========================================================
SESSION A
=========================================================

1. Execute BEGIN.
2. Execute the application submission.
3. Keep this transaction OPEN.
4. Do not commit yet.
*/

BEGIN;

SELECT public.submit_application(5, 6);


/*
=========================================================
SESSION B
=========================================================

Open another Query Tool connection.

1. Execute BEGIN.
2. Execute the SAME application submission.
3. This query should wait while Session A is uncommitted.

BEGIN;

SELECT public.submit_application(5, 6);

*/


/*
=========================================================
BACK TO SESSION A
=========================================================

After Session B is waiting, execute:

COMMIT;


=========================================================
BACK TO SESSION B
=========================================================

Expected:
The submission should fail with a duplicate-key
violation because Session A committed first.

Then execute:

ROLLBACK;


=========================================================
FINAL VERIFICATION
=========================================================

Run this after both sessions finish.
*/

SELECT
    student_id,
    job_id,
    COUNT(*) AS application_count
FROM public.applications
WHERE student_id = 5
  AND job_id = 6
GROUP BY student_id, job_id;
