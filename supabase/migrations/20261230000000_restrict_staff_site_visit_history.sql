-- Staff may read only their own site visits and visits recorded by admins.
-- Replaces the read-all policy from 20260429150000. Admin policies are unchanged.

DROP POLICY IF EXISTS "Staff can read all site visits" ON public.site_visits;
DROP POLICY IF EXISTS "Staff can read own and admin site visits" ON public.site_visits;

CREATE POLICY "Staff can read own and admin site visits"
    ON public.site_visits
    FOR SELECT
    USING (
        (staff_id = auth.uid() OR admin_id IS NOT NULL)
        AND EXISTS (
            SELECT 1 FROM public.crm_staff WHERE id = auth.uid() AND is_active = true
        )
    );
