/*
=========================================================
PHASE 2: HARDEN PUBLIC SCHEMA
=========================================================
*/

REVOKE CREATE ON SCHEMA public
FROM placement_admin;

REVOKE CREATE ON SCHEMA public
FROM placement_reporter;

REVOKE CREATE ON SCHEMA public
FROM placement_function_owner;