-- STEP 2 of 2. Run only AFTER the app code that uses crm_calling_notes is live.
-- IRREVERSIBLE: drops the old note columns. Until this runs, staff can still read
-- other staff's notes through crm_clients.
-- Copies notes the old app wrote since step 1 before dropping. Run it soon after the
-- deploy: a note an admin deleted in the new app since step 1 is copied back.

BEGIN;
LOCK TABLE public.crm_clients IN ACCESS EXCLUSIVE MODE;

SELECT public.copy_legacy_calling_notes();
DROP FUNCTION public.copy_legacy_calling_notes();

ALTER TABLE public.crm_clients
    DROP COLUMN calling_comment,
    DROP COLUMN calling_comment_history;

COMMIT;
