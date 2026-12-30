-- STEP 1 of 2. Run BEFORE deploying the app code that uses crm_calling_notes.
-- Moves calling notes out of crm_clients so RLS can restrict them per author.
-- Only copies: the old columns stay, so the currently deployed app keeps working.

CREATE TABLE IF NOT EXISTS public.crm_calling_notes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id UUID NOT NULL REFERENCES public.crm_clients(id) ON DELETE CASCADE,
    comment TEXT NOT NULL,
    author_id UUID,          -- auth user id; no FK, so notes outlive deleted accounts
    author_role TEXT CHECK (author_role IN ('admin', 'staff')),
    author_name TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_crm_calling_notes_client
    ON public.crm_calling_notes(client_id, created_at DESC);

ALTER TABLE public.crm_calling_notes ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.crm_calling_notes FROM anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.crm_calling_notes TO authenticated;

DROP POLICY IF EXISTS "Admins can manage calling notes" ON public.crm_calling_notes;
CREATE POLICY "Admins can manage calling notes"
    ON public.crm_calling_notes
    FOR ALL
    USING (EXISTS (SELECT 1 FROM public.admins WHERE id = auth.uid()))
    WITH CHECK (EXISTS (SELECT 1 FROM public.admins WHERE id = auth.uid()));

-- Notes with no known author (author_id and author_role NULL) are admin-only.
DROP POLICY IF EXISTS "Staff can read own and admin calling notes" ON public.crm_calling_notes;
CREATE POLICY "Staff can read own and admin calling notes"
    ON public.crm_calling_notes
    FOR SELECT
    USING (
        (author_id = auth.uid() OR author_role = 'admin')
        AND EXISTS (SELECT 1 FROM public.crm_staff WHERE id = auth.uid() AND is_active = true)
    );

-- Same lead access rule as the staff UPDATE policy on crm_clients.
DROP POLICY IF EXISTS "Staff can add own calling notes" ON public.crm_calling_notes;
CREATE POLICY "Staff can add own calling notes"
    ON public.crm_calling_notes
    FOR INSERT
    WITH CHECK (
        author_id = auth.uid()
        AND author_role = 'staff'
        AND EXISTS (SELECT 1 FROM public.crm_staff WHERE id = auth.uid() AND is_active = true)
        AND EXISTS (
            SELECT 1 FROM public.crm_clients c
            WHERE c.id = client_id
              AND (
                  c.added_by = auth.uid()
                  OR EXISTS (
                      SELECT 1 FROM public.crm_sheet_access a
                      WHERE a.sheet_id = c.sheet_id AND a.staff_id = auth.uid()
                  )
              )
        )
    );

-- Copies notes not copied yet. Step 2 calls it again, then drops it.
CREATE OR REPLACE FUNCTION public.copy_legacy_calling_notes()
RETURNS void
LANGUAGE sql
SET search_path = public
AS $$
    INSERT INTO crm_calling_notes (client_id, comment, author_id, author_role, author_name, created_at)
    SELECT n.*
    FROM (
        SELECT
            c.id AS client_id,
            e->>'comment' AS comment,
            NULLIF(e->>'addedById', '')::uuid AS author_id,
            COALESCE(
                e->>'addedByRole',
                CASE WHEN lower(e->>'addedBy') IN ('admin', 'staff') THEN lower(e->>'addedBy') END
            ) AS author_role,
            NULLIF(e->>'addedBy', 'migrated') AS author_name,
            COALESCE(NULLIF(e->>'date', '')::timestamptz, c.created_at, NOW()) AS created_at
        FROM crm_clients c
        CROSS JOIN LATERAL jsonb_array_elements(
            CASE WHEN jsonb_typeof(c.calling_comment_history) = 'array'
                 THEN c.calling_comment_history ELSE '[]'::jsonb END
        ) e
        WHERE NULLIF(trim(e->>'comment'), '') IS NOT NULL

        UNION ALL

        -- CSV imports wrote only calling_comment, never the history.
        SELECT c.id, c.calling_comment, c.added_by,
               CASE WHEN c.added_by IS NOT NULL THEN 'staff' END,
               (SELECT 'Staff - ' || s.name FROM crm_staff s WHERE s.id = c.added_by),
               COALESCE(c.created_at, NOW())
        FROM crm_clients c
        WHERE NULLIF(trim(c.calling_comment), '') IS NOT NULL
          AND NOT COALESCE(
              c.calling_comment_history @> jsonb_build_array(jsonb_build_object('comment', c.calling_comment)),
              false
          )
    ) n
    WHERE NOT EXISTS (
        SELECT 1 FROM crm_calling_notes x
        WHERE x.client_id = n.client_id
          AND x.created_at = n.created_at
          AND x.author_id IS NOT DISTINCT FROM n.author_id
    );
$$;
REVOKE ALL ON FUNCTION public.copy_legacy_calling_notes() FROM PUBLIC, anon, authenticated;

SELECT public.copy_legacy_calling_notes();

-- Live updates for the admin CRM (realtime respects the policies above)
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = 'crm_calling_notes'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.crm_calling_notes;
    END IF;
END $$;
