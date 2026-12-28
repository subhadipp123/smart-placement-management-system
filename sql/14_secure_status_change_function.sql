/*
=========================================================
PHASE 2: SECURE STATUS-CHANGE FUNCTION
=========================================================
*/

-- Temporarily allow the function owner to own
-- an object in the public schema.

GRANT CREATE ON SCHEMA public
TO placement_function_owner;


-- Transfer ownership to the restricted role.

ALTER FUNCTION public.change_application_status(
    BIGINT,
    TEXT,
    TEXT
)
OWNER TO placement_function_owner;


-- Run the function with its owner's permissions.

ALTER FUNCTION public.change_application_status(
    BIGINT,
    TEXT,
    TEXT
)
SECURITY DEFINER;


-- Use a controlled search path.

ALTER FUNCTION public.change_application_status(
    BIGINT,
    TEXT,
    TEXT
)
SET search_path = pg_catalog, public;


-- Remove temporary schema creation permission.

REVOKE CREATE ON SCHEMA public
FROM placement_function_owner;


-- Remove default public execution access.

REVOKE ALL ON FUNCTION public.change_application_status(
    BIGINT,
    TEXT,
    TEXT
)
FROM PUBLIC;


-- Allow placement administrators to execute it.

GRANT EXECUTE ON FUNCTION public.change_application_status(
    BIGINT,
    TEXT,
    TEXT
)
TO placement_admin;
