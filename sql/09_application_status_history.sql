/*
=========================================================
PHASE 2: APPLICATION STATUS HISTORY
=========================================================

Purpose:
Store an audit record for every successful application
status transition.

Database: smart_placement_db
*/


CREATE TABLE public.application_status_history (

    history_id BIGINT GENERATED ALWAYS AS IDENTITY,

    application_id BIGINT NOT NULL,

    old_status VARCHAR(20) NOT NULL,

    new_status VARCHAR(20) NOT NULL,

    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    changed_by TEXT NOT NULL DEFAULT SESSION_USER,

    reason TEXT,

    CONSTRAINT application_status_history_pkey PRIMARY KEY (history_id),

    CONSTRAINT application_status_history_application_fk
        FOREIGN KEY (application_id)
        REFERENCES public.applications(application_id)
        ON DELETE RESTRICT,

    CONSTRAINT application_status_history_status_check
        CHECK (
            old_status IN (
                'submitted',
                'shortlisted',
                'interviewing',
                'selected',
                'rejected',
                'withdrawn'
            )
            AND
            new_status IN (
                'submitted',
                'shortlisted',
                'interviewing',
                'selected',
                'rejected',
                'withdrawn'
            )
        ),

    CONSTRAINT application_status_history_transition_check CHECK (old_status <> new_status)

);


-- Index for retrieving the history of an application.

CREATE INDEX idx_application_status_history_application
ON public.application_status_history (application_id, changed_at DESC);
