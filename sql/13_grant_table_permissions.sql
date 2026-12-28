/*
=========================================================
PHASE 2: TABLE-LEVEL PERMISSIONS
=========================================================
Database: smart_placement_db
*/

/*
1. PLACEMENT ADMIN

Can manage recruitment data.
Application status changes must go through
the controlled status-change function.
Audit history is read-only.
*/

GRANT SELECT, INSERT, UPDATE, DELETE
ON TABLE
    public.companies,
    public.students,
    public.skills,
    public.jobs,
    public.student_skills,
    public.job_required_skills,
    public.interviews,
    public.offers
TO placement_admin;

GRANT SELECT, INSERT, DELETE
ON TABLE public.applications
TO placement_admin;

GRANT SELECT
ON TABLE public.application_status_history
TO placement_admin;


/*
2. PLACEMENT REPORTER

Read-only access to project tables and audit history.
*/

GRANT SELECT
ON ALL TABLES IN SCHEMA public
TO placement_reporter;


/*
3. PLACEMENT FUNCTION OWNER

Only the permissions needed by
change_application_status().
*/

GRANT SELECT, UPDATE
ON TABLE public.applications
TO placement_function_owner;

GRANT SELECT
ON TABLE public.interviews
TO placement_function_owner;

GRANT INSERT
ON TABLE public.application_status_history
TO placement_function_owner;
