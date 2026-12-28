-- Create a login role for testing placement administrator permissions.
CREATE ROLE placement_admin_login
    LOGIN
    INHERIT
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE;

-- Assign the placement administrator permissions to this login.
GRANT placement_admin TO placement_admin_login;