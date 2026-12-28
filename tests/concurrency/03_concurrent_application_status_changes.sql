/*
=========================================================
TEST 03: CONCURRENT APPLICATION STATUS CHANGES
=========================================================

Database: smart_placement_verify_db
Application ID: 5

Session A: submitted -> rejected
Session B: submitted -> shortlisted

Expected:
Session A succeeds.
Session B waits and then fails.
Final status: rejected.
*/


-- SESSION A
-- Run in Query Tool A. Do not commit yet.

BEGIN;

SELECT public.change_application_status(5, 'rejected');


/*
SESSION B
Run separately in Query Tool B:

BEGIN;

SELECT public.change_application_status(5, 'shortlisted');

*/


/*
SESSION A:
After Session B starts waiting, execute:

COMMIT;
*/


/*
SESSION B:
Expected transition error.

Then execute:

ROLLBACK;
*/


-- FINAL VERIFICATION

SELECT
    application_id,
    student_id,
    status
FROM public.applications
WHERE application_id = 5;
