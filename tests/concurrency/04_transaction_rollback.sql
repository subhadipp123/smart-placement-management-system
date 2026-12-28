/*
=========================================================
TEST 04: TRANSACTION ROLLBACK AND ATOMICITY
=========================================================

Database: smart_placement_verify_db
Application ID: 8

Expected:
A valid update happens temporarily.
A later invalid operation fails.
ROLLBACK restores the original application status.
*/


-- STEP 1: Start transaction

BEGIN;


-- STEP 2: Perform a valid status change

SELECT public.change_application_status(
    8,
    'shortlisted'
);


-- STEP 3: Intentionally attempt an invalid transition

-- This should fail because shortlisted -> selected
-- is not an allowed direct transition.

SELECT public.change_application_status(
    8,
    'selected'
);


-- STEP 4: After the error, execute separately:

-- ROLLBACK;


-- STEP 5: Verify after rollback

SELECT
    application_id,
    student_id,
    status
FROM public.applications
WHERE application_id = 8;
