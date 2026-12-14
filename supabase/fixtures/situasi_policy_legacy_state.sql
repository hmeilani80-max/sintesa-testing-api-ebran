-- Recreate the audited production policy drift on top of the canonical
-- semantic baseline for disposable CI only. Never run this fixture in production.
BEGIN;

DROP POLICY situasi_topic_monitoring_authenticated_all
  ON public.situasi_topic_monitoring;
DROP POLICY situasi_topics_authenticated_all
  ON public.situasi_topics;

CREATE POLICY situasi_authenticated_access
  ON public.situasi_account_profiles FOR ALL TO authenticated
  USING (true) WITH CHECK (true);
CREATE POLICY situasi_authenticated_access
  ON public.situasi_account_relations FOR ALL TO authenticated
  USING (true) WITH CHECK (true);
CREATE POLICY situasi_authenticated_access
  ON public.situasi_account_uploads FOR ALL TO authenticated
  USING (true) WITH CHECK (true);
CREATE POLICY situasi_authenticated_access
  ON public.situasi_actors FOR ALL TO authenticated
  USING (true) WITH CHECK (true);
CREATE POLICY situasi_authenticated_access
  ON public.situasi_clusters FOR ALL TO authenticated
  USING (true) WITH CHECK (true);
CREATE POLICY situasi_authenticated_access
  ON public.situasi_comments FOR ALL TO authenticated
  USING (true) WITH CHECK (true);
CREATE POLICY situasi_authenticated_access
  ON public.situasi_manipulation_contents FOR ALL TO authenticated
  USING (true) WITH CHECK (true);
CREATE POLICY situasi_authenticated_access
  ON public.situasi_manipulation_patterns FOR ALL TO authenticated
  USING (true) WITH CHECK (true);
CREATE POLICY situasi_authenticated_access
  ON public.situasi_narratives FOR ALL TO authenticated
  USING (true) WITH CHECK (true);
CREATE POLICY situasi_authenticated_access
  ON public.situasi_region_metrics FOR ALL TO authenticated
  USING (true) WITH CHECK (true);
CREATE POLICY situasi_authenticated_access
  ON public.situasi_sentiment_metrics FOR ALL TO authenticated
  USING (true) WITH CHECK (true);
CREATE POLICY situasi_authenticated_access
  ON public.situasi_topic_monitoring FOR ALL TO authenticated
  USING (true) WITH CHECK (true);
CREATE POLICY situasi_authenticated_access
  ON public.situasi_topics FOR ALL TO authenticated
  USING (true) WITH CHECK (true);
CREATE POLICY situasi_authenticated_access
  ON public.situasi_trend_points FOR ALL TO authenticated
  USING (true) WITH CHECK (true);

COMMIT;
