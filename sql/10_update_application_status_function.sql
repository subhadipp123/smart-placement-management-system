/*
=========================================================
PHASE 2: UPDATE APPLICATION STATUS FUNCTION
=========================================================

Adds automatic audit history recording.

Existing validation and row locking are preserved.
*/


CREATE OR REPLACE FUNCTION public.change_application_status(
    p_application_id BIGINT,
    p_new_status TEXT,
    p_reason TEXT DEFAULT NULL
)
RETURNS TEXT
LANGUAGE plpgsql
AS $function$

DECLARE
    v_current_status TEXT;

BEGIN

    -- Lock the application before checking or changing it.

    SELECT a.status
    INTO v_current_status
    FROM public.applications AS a
    WHERE a.application_id = p_application_id
    FOR UPDATE;


    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Application % does not exist.',
            p_application_id
            USING ERRCODE = 'P0002';
    END IF;


    -- Validate the requested status.

    IF p_new_status IS NULL
       OR p_new_status NOT IN (
           'submitted',
           'shortlisted',
           'interviewing',
           'selected',
           'rejected',
           'withdrawn'
       )
    THEN
        RAISE EXCEPTION
            'Invalid application status: %.',
            p_new_status
            USING ERRCODE = '23514';
    END IF;


    -- Validate allowed status transitions.

    IF NOT (
        (
            v_current_status = 'submitted'
            AND p_new_status IN (
                'shortlisted',
                'rejected',
                'withdrawn'
            )
        )
        OR
        (
            v_current_status = 'shortlisted'
            AND p_new_status IN (
                'interviewing',
                'rejected',
                'withdrawn'
            )
        )
        OR
        (
            v_current_status = 'interviewing'
            AND p_new_status IN (
                'selected',
                'rejected',
                'withdrawn'
            )
        )
    )
    THEN
        RAISE EXCEPTION
            'Transition from % to % is not allowed for application %.',
            v_current_status,
            p_new_status,
            p_application_id
            USING ERRCODE = '23514';
    END IF;


    -- Additional selection requirements.

    IF p_new_status = 'selected' THEN

        IF NOT EXISTS (
            SELECT 1
            FROM public.interviews AS i
            WHERE i.application_id = p_application_id
        )
        THEN
            RAISE EXCEPTION
                'Cannot select application %: at least one interview round is required.',
                p_application_id
                USING ERRCODE = '23514';
        END IF;


        IF EXISTS (
            SELECT 1
            FROM public.interviews AS i
            WHERE i.application_id = p_application_id
              AND i.result <> 'passed'
        )
        THEN
            RAISE EXCEPTION
                'Cannot select application %: every interview round must be passed.',
                p_application_id
                USING ERRCODE = '23514';
        END IF;

    END IF;


    -- Update the current application status.

    UPDATE public.applications
    SET status = p_new_status
    WHERE application_id = p_application_id;


    -- Record the status change in the audit table.

    INSERT INTO public.application_status_history (
        application_id,
        old_status,
        new_status,
        reason
    )
    VALUES (
        p_application_id,
        v_current_status,
        p_new_status,
        p_reason
    );


    RETURN p_new_status;

END;

$function$;
