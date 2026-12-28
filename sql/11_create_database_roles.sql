/*
=========================================================
PHASE 2: DATABASE ROLE CREATION
=========================================================
*/

CREATE ROLE placement_admin
    NOLOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE;

CREATE ROLE placement_reporter
    NOLOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE;

CREATE ROLE placement_function_owner
    NOLOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE;
