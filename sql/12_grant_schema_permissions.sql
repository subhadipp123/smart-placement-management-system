/*
=========================================================
PHASE 2: SCHEMA PERMISSIONS
=========================================================
*/

-- Allow the three roles to access objects in public schema.

GRANT USAGE ON SCHEMA public
TO placement_admin,
   placement_reporter,
   placement_function_owner;

-- Only administrators may create objects in public schema.

GRANT CREATE ON SCHEMA public
TO placement_admin;