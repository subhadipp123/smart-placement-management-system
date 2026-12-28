-- Remove UPDATE permission on the entire applications table.
REVOKE UPDATE
ON TABLE public.applications
FROM placement_function_owner;

-- Allow UPDATE only on the status column.
GRANT UPDATE (status)
ON TABLE public.applications
TO placement_function_owner;