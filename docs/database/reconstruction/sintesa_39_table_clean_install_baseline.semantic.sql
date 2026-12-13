-- Sintesa 39-table semantic clean-install baseline (catalog-derived)
-- Production catalog evidence: project kaafosgeoxcqeidtzblq, observed 2026-12-14.
-- Semantic reconstruction for disposable-database validation; NOT recovered historical SQL.
-- Schema only: no demo seed, backfill, normalization, or one-time recalculation DML.
-- Supabase-managed auth schema/users are prerequisites, not recreated here.
-- Local-only arsip_items/shared-workspace changes are intentionally excluded.
-- Approved provenance exceptions: 20261010045225 (no demo seed), 20261126182638 (Kritis CHECK).
-- Run only on a fresh disposable Supabase database. Never apply to production.

-- SECTION A: 17 non-Situasi tables, constraints and indexes
CREATE TABLE public.app_state (
  key text NOT NULL,
  data jsonb NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public.production_approval_events (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  production_id text NOT NULL,
  version_number integer,
  decision text NOT NULL,
  actor text DEFAULT 'Tidak diketahui'::text NOT NULL,
  note text,
  occurred_at text,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  event_key text
);

CREATE TABLE public.production_item_versions (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  production_id text NOT NULL,
  version_number integer NOT NULL,
  snapshot jsonb NOT NULL,
  change_label text DEFAULT 'Imported Snapshot'::text NOT NULL,
  created_by text,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public.production_items (
  id text NOT NULL,
  title text DEFAULT ''::text NOT NULL,
  output_type text DEFAULT ''::text NOT NULL,
  output_family text DEFAULT ''::text NOT NULL,
  destinations jsonb DEFAULT '[]'::jsonb NOT NULL,
  source text DEFAULT 'Manual'::text NOT NULL,
  strategy_slug text,
  strategy_title text,
  situation_slug text,
  situation_name text,
  production_status text DEFAULT 'Draft'::text NOT NULL,
  approval_status text,
  active_version integer DEFAULT 0 NOT NULL,
  variant integer DEFAULT 0 NOT NULL,
  brief jsonb DEFAULT '{}'::jsonb NOT NULL,
  content jsonb DEFAULT '{}'::jsonb NOT NULL,
  review_note text,
  submitted_by text,
  submitted_at text,
  submitted_day text,
  snapshot jsonb DEFAULT '{}'::jsonb NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public.production_prompt_templates (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  output_type text NOT NULL,
  output_family text NOT NULL,
  prompt_text text NOT NULL,
  version integer DEFAULT 1 NOT NULL,
  updated_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public.production_snapshot_imports (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  source text NOT NULL,
  snapshot_key text NOT NULL,
  item_count integer NOT NULL,
  payload jsonb NOT NULL,
  imported_at timestamp with time zone DEFAULT now() NOT NULL,
  notes text DEFAULT 'Imported from current frontend seed data; statuses preserved as-is.'::text NOT NULL
);

CREATE TABLE public.social_campaign_approvals (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid NOT NULL,
  campaign_id uuid NOT NULL,
  decision text NOT NULL,
  actor text DEFAULT ''::text NOT NULL,
  note text,
  decided_at timestamp with time zone DEFAULT now() NOT NULL,
  snapshot jsonb DEFAULT '{}'::jsonb NOT NULL
);

CREATE TABLE public.social_campaign_history (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid NOT NULL,
  campaign_id uuid NOT NULL,
  occurred_at timestamp with time zone DEFAULT now() NOT NULL,
  event_text text NOT NULL,
  snapshot jsonb DEFAULT '{}'::jsonb NOT NULL
);

CREATE TABLE public.social_campaign_posts (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid NOT NULL,
  campaign_id uuid NOT NULL,
  legacy_post_id text NOT NULL,
  account_key text NOT NULL,
  asset_id text NOT NULL,
  platform text NOT NULL,
  scheduled_date date,
  scheduled_time time without time zone,
  caption text DEFAULT ''::text NOT NULL,
  prep_status text DEFAULT 'Belum Disiapkan'::text NOT NULL,
  execution_status text DEFAULT 'Ready'::text NOT NULL,
  published_url text,
  error_message text,
  snapshot jsonb DEFAULT '{}'::jsonb NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public.social_campaign_targets (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid NOT NULL,
  campaign_id uuid NOT NULL,
  account_key text NOT NULL,
  platform text NOT NULL,
  handle text NOT NULL,
  snapshot jsonb DEFAULT '{}'::jsonb NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public.social_campaigns (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid NOT NULL,
  legacy_id text NOT NULL,
  name text NOT NULL,
  status text DEFAULT 'Draft'::text NOT NULL,
  approval_status text,
  production_id text DEFAULT ''::text NOT NULL,
  content_ids text[] DEFAULT '{}'::text[] NOT NULL,
  purpose text[] DEFAULT '{}'::text[] NOT NULL,
  direction text DEFAULT ''::text NOT NULL,
  platforms text[] DEFAULT '{}'::text[] NOT NULL,
  timing jsonb DEFAULT '{}'::jsonb NOT NULL,
  staggered boolean DEFAULT true NOT NULL,
  submitted_by text,
  submitted_at text,
  submitted_day text,
  snapshot jsonb DEFAULT '{}'::jsonb NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public.strategi_action_handoffs (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  strategy_id uuid NOT NULL,
  strategy_version integer,
  target_module text DEFAULT 'aksi'::text NOT NULL,
  tasks jsonb DEFAULT '[]'::jsonb NOT NULL,
  handoff_status text DEFAULT 'Diteruskan'::text NOT NULL,
  created_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  metadata jsonb DEFAULT '{}'::jsonb NOT NULL
);

CREATE TABLE public.strategi_approval_events (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  strategy_id uuid NOT NULL,
  version_number integer,
  event_type text NOT NULL,
  reviewer_id uuid,
  reviewer_label text,
  note text,
  created_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public.strategi_archives (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  strategy_id uuid NOT NULL,
  version_number integer,
  snapshot jsonb NOT NULL,
  archive_reason text,
  archived_by uuid,
  archived_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public.strategi_evidence_sources (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  strategy_id uuid NOT NULL,
  statement text NOT NULL,
  source_name text NOT NULL,
  platform text,
  source_url text,
  source_time timestamp with time zone,
  verification_status text DEFAULT 'Belum Terverifikasi'::text NOT NULL,
  classification text DEFAULT 'Publik'::text NOT NULL,
  note text,
  metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
  created_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE public.strategi_strategies (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  slug text NOT NULL,
  title text NOT NULL,
  source text NOT NULL,
  situation_slug text,
  situation_name text,
  status text DEFAULT 'Dalam Penyusunan'::text NOT NULL,
  objective text DEFAULT ''::text NOT NULL,
  context text,
  audience text,
  region text,
  platforms jsonb DEFAULT '[]'::jsonb NOT NULL,
  approach text,
  metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
  created_by uuid,
  updated_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  archived_at timestamp with time zone
);

CREATE TABLE public.strategi_strategy_versions (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  strategy_id uuid NOT NULL,
  version_number integer NOT NULL,
  snapshot jsonb NOT NULL,
  change_note text,
  created_by uuid,
  created_at timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE public.app_state ADD CONSTRAINT app_state_pkey PRIMARY KEY (key);

ALTER TABLE public.production_approval_events ADD CONSTRAINT production_approval_events_decision_check CHECK (decision = ANY (ARRAY['Diajukan'::text, 'Diajukan Kembali'::text, 'Disetujui'::text, 'Perlu Revisi'::text, 'Ditolak'::text, 'Tidak Berlaku'::text]));

ALTER TABLE public.production_approval_events ADD CONSTRAINT production_approval_events_pkey PRIMARY KEY (id);

ALTER TABLE public.production_approval_events ADD CONSTRAINT production_approval_events_production_id_fkey FOREIGN KEY (production_id) REFERENCES production_items(id) ON DELETE CASCADE;

ALTER TABLE public.production_approval_events ADD CONSTRAINT production_approval_events_version_number_check CHECK (version_number IS NULL OR version_number > 0);

ALTER TABLE public.production_approval_events ADD CONSTRAINT production_approval_events_event_key_key UNIQUE (event_key);

ALTER TABLE public.production_item_versions ADD CONSTRAINT production_item_versions_production_id_version_number_key UNIQUE (production_id, version_number);

ALTER TABLE public.production_item_versions ADD CONSTRAINT production_item_versions_version_number_check CHECK (version_number > 0);

ALTER TABLE public.production_item_versions ADD CONSTRAINT production_item_versions_pkey PRIMARY KEY (id);

ALTER TABLE public.production_item_versions ADD CONSTRAINT production_item_versions_production_id_fkey FOREIGN KEY (production_id) REFERENCES production_items(id) ON DELETE CASCADE;

ALTER TABLE public.production_item_versions ADD CONSTRAINT production_item_versions_snapshot_check CHECK (jsonb_typeof(snapshot) = 'object'::text);

ALTER TABLE public.production_items ADD CONSTRAINT production_items_content_check CHECK (jsonb_typeof(content) = 'object'::text);

ALTER TABLE public.production_items ADD CONSTRAINT production_items_id_check CHECK (length(btrim(id)) > 0);

ALTER TABLE public.production_items ADD CONSTRAINT production_items_pkey PRIMARY KEY (id);

ALTER TABLE public.production_items ADD CONSTRAINT production_items_production_status_check CHECK (production_status = ANY (ARRAY['Draft'::text, 'Generating'::text, 'Generated'::text]));

ALTER TABLE public.production_items ADD CONSTRAINT production_items_snapshot_check CHECK (jsonb_typeof(snapshot) = 'object'::text);

ALTER TABLE public.production_items ADD CONSTRAINT production_items_source_check CHECK (source = ANY (ARRAY['Strategi'::text, 'Manual'::text]));

ALTER TABLE public.production_items ADD CONSTRAINT production_items_variant_check CHECK (variant >= 0);

ALTER TABLE public.production_items ADD CONSTRAINT production_items_active_version_check CHECK (active_version >= 0);

ALTER TABLE public.production_items ADD CONSTRAINT production_items_approval_status_check CHECK (approval_status IS NULL OR (approval_status = ANY (ARRAY['Menunggu'::text, 'Disetujui'::text, 'Ditolak'::text, 'Perlu Revisi'::text])));

ALTER TABLE public.production_items ADD CONSTRAINT production_items_brief_check CHECK (jsonb_typeof(brief) = 'object'::text);

ALTER TABLE public.production_items ADD CONSTRAINT production_items_destinations_check CHECK (jsonb_typeof(destinations) = 'array'::text);

ALTER TABLE public.production_prompt_templates ADD CONSTRAINT production_prompt_templates_version_check CHECK (version > 0);

ALTER TABLE public.production_prompt_templates ADD CONSTRAINT production_prompt_templates_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE public.production_prompt_templates ADD CONSTRAINT production_prompt_templates_prompt_text_check CHECK (char_length(prompt_text) >= 20 AND char_length(prompt_text) <= 20000);

ALTER TABLE public.production_prompt_templates ADD CONSTRAINT production_prompt_templates_pkey PRIMARY KEY (id);

ALTER TABLE public.production_prompt_templates ADD CONSTRAINT production_prompt_templates_output_type_key UNIQUE (output_type);

ALTER TABLE public.production_prompt_templates ADD CONSTRAINT production_prompt_templates_output_type_check CHECK (output_type = ANY (ARRAY['News Article'::text, 'Infografis'::text, 'Carousel'::text, 'Video Pendek'::text, 'Audio / Podcast'::text, 'Distribusi Sosial'::text]));

ALTER TABLE public.production_prompt_templates ADD CONSTRAINT production_prompt_templates_output_family_check CHECK (output_family = ANY (ARRAY['News'::text, 'Visual'::text, 'Video'::text, 'Audio'::text, 'Social'::text]));

ALTER TABLE public.production_snapshot_imports ADD CONSTRAINT production_snapshot_imports_source_check CHECK (source = 'frontend_snapshot'::text);

ALTER TABLE public.production_snapshot_imports ADD CONSTRAINT production_snapshot_imports_item_count_check CHECK (item_count >= 0);

ALTER TABLE public.production_snapshot_imports ADD CONSTRAINT production_snapshot_imports_pkey PRIMARY KEY (id);

ALTER TABLE public.social_campaign_approvals ADD CONSTRAINT social_campaign_approvals_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE public.social_campaign_approvals ADD CONSTRAINT social_campaign_approvals_pkey PRIMARY KEY (id);

ALTER TABLE public.social_campaign_approvals ADD CONSTRAINT social_campaign_approvals_campaign_owner_fkey FOREIGN KEY (campaign_id, user_id) REFERENCES social_campaigns(id, user_id) ON DELETE CASCADE;

ALTER TABLE public.social_campaign_history ADD CONSTRAINT social_campaign_history_pkey PRIMARY KEY (id);

ALTER TABLE public.social_campaign_history ADD CONSTRAINT social_campaign_history_campaign_owner_fkey FOREIGN KEY (campaign_id, user_id) REFERENCES social_campaigns(id, user_id) ON DELETE CASCADE;

ALTER TABLE public.social_campaign_history ADD CONSTRAINT social_campaign_history_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE public.social_campaign_posts ADD CONSTRAINT social_campaign_posts_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE public.social_campaign_posts ADD CONSTRAINT social_campaign_posts_pkey PRIMARY KEY (id);

ALTER TABLE public.social_campaign_posts ADD CONSTRAINT social_campaign_posts_campaign_owner_fkey FOREIGN KEY (campaign_id, user_id) REFERENCES social_campaigns(id, user_id) ON DELETE CASCADE;

ALTER TABLE public.social_campaign_posts ADD CONSTRAINT social_campaign_posts_campaign_id_legacy_post_id_key UNIQUE (campaign_id, legacy_post_id);

ALTER TABLE public.social_campaign_targets ADD CONSTRAINT social_campaign_targets_campaign_owner_fkey FOREIGN KEY (campaign_id, user_id) REFERENCES social_campaigns(id, user_id) ON DELETE CASCADE;

ALTER TABLE public.social_campaign_targets ADD CONSTRAINT social_campaign_targets_pkey PRIMARY KEY (id);

ALTER TABLE public.social_campaign_targets ADD CONSTRAINT social_campaign_targets_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE public.social_campaign_targets ADD CONSTRAINT social_campaign_targets_campaign_id_account_key_key UNIQUE (campaign_id, account_key);

ALTER TABLE public.social_campaigns ADD CONSTRAINT social_campaigns_pkey PRIMARY KEY (id);

ALTER TABLE public.social_campaigns ADD CONSTRAINT social_campaigns_user_id_legacy_id_key UNIQUE (user_id, legacy_id);

ALTER TABLE public.social_campaigns ADD CONSTRAINT social_campaigns_id_user_id_key UNIQUE (id, user_id);

ALTER TABLE public.social_campaigns ADD CONSTRAINT social_campaigns_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE public.strategi_action_handoffs ADD CONSTRAINT strategi_action_handoffs_strategy_id_fkey FOREIGN KEY (strategy_id) REFERENCES strategi_strategies(id) ON DELETE CASCADE;

ALTER TABLE public.strategi_action_handoffs ADD CONSTRAINT strategi_action_handoffs_tasks_check CHECK (jsonb_typeof(tasks) = 'array'::text);

ALTER TABLE public.strategi_action_handoffs ADD CONSTRAINT strategi_action_handoffs_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE public.strategi_action_handoffs ADD CONSTRAINT strategi_action_handoffs_handoff_status_check CHECK (handoff_status = ANY (ARRAY['Diteruskan'::text, 'Diproses'::text, 'Selesai'::text, 'Dibatalkan'::text]));

ALTER TABLE public.strategi_action_handoffs ADD CONSTRAINT strategi_action_handoffs_metadata_check CHECK (jsonb_typeof(metadata) = 'object'::text);

ALTER TABLE public.strategi_action_handoffs ADD CONSTRAINT strategi_action_handoffs_pkey PRIMARY KEY (id);

ALTER TABLE public.strategi_action_handoffs ADD CONSTRAINT strategi_action_handoffs_strategy_version_check CHECK (strategy_version IS NULL OR strategy_version > 0);

ALTER TABLE public.strategi_approval_events ADD CONSTRAINT strategi_approval_events_pkey PRIMARY KEY (id);

ALTER TABLE public.strategi_approval_events ADD CONSTRAINT strategi_approval_events_strategy_id_fkey FOREIGN KEY (strategy_id) REFERENCES strategi_strategies(id) ON DELETE CASCADE;

ALTER TABLE public.strategi_approval_events ADD CONSTRAINT strategi_approval_events_version_number_check CHECK (version_number IS NULL OR version_number > 0);

ALTER TABLE public.strategi_approval_events ADD CONSTRAINT strategi_approval_events_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE public.strategi_approval_events ADD CONSTRAINT strategi_approval_events_event_type_check CHECK (event_type = ANY (ARRAY['Diajukan'::text, 'Disetujui'::text, 'Ditolak'::text, 'Perlu Perubahan'::text, 'Dibatalkan'::text]));

ALTER TABLE public.strategi_approval_events ADD CONSTRAINT strategi_approval_events_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE public.strategi_archives ADD CONSTRAINT strategi_archives_version_number_check CHECK (version_number IS NULL OR version_number > 0);

ALTER TABLE public.strategi_archives ADD CONSTRAINT strategi_archives_archived_by_fkey FOREIGN KEY (archived_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE public.strategi_archives ADD CONSTRAINT strategi_archives_pkey PRIMARY KEY (id);

ALTER TABLE public.strategi_archives ADD CONSTRAINT strategi_archives_snapshot_check CHECK (jsonb_typeof(snapshot) = 'object'::text);

ALTER TABLE public.strategi_archives ADD CONSTRAINT strategi_archives_strategy_id_fkey FOREIGN KEY (strategy_id) REFERENCES strategi_strategies(id) ON DELETE RESTRICT;

ALTER TABLE public.strategi_evidence_sources ADD CONSTRAINT strategi_evidence_sources_metadata_check CHECK (jsonb_typeof(metadata) = 'object'::text);

ALTER TABLE public.strategi_evidence_sources ADD CONSTRAINT strategi_evidence_sources_classification_check CHECK (classification = ANY (ARRAY['Publik'::text, 'Internal'::text, 'Terbatas'::text, 'Rahasia'::text]));

ALTER TABLE public.strategi_evidence_sources ADD CONSTRAINT strategi_evidence_sources_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE public.strategi_evidence_sources ADD CONSTRAINT strategi_evidence_sources_pkey PRIMARY KEY (id);

ALTER TABLE public.strategi_evidence_sources ADD CONSTRAINT strategi_evidence_sources_statement_check CHECK (length(btrim(statement)) > 0);

ALTER TABLE public.strategi_evidence_sources ADD CONSTRAINT strategi_evidence_sources_strategy_id_fkey FOREIGN KEY (strategy_id) REFERENCES strategi_strategies(id) ON DELETE CASCADE;

ALTER TABLE public.strategi_evidence_sources ADD CONSTRAINT strategi_evidence_sources_verification_status_check CHECK (verification_status = ANY (ARRAY['Terverifikasi'::text, 'Belum Terverifikasi'::text, 'Ditolak'::text, 'Perlu Ditinjau'::text]));

ALTER TABLE public.strategi_strategies ADD CONSTRAINT strategi_strategies_approach_check CHECK (approach IS NULL OR (approach = ANY (ARRAY['News-led'::text, 'Social-led'::text, 'Integrated'::text])));

ALTER TABLE public.strategi_strategies ADD CONSTRAINT strategi_strategies_slug_key UNIQUE (slug);

ALTER TABLE public.strategi_strategies ADD CONSTRAINT strategi_strategies_platforms_check CHECK (jsonb_typeof(platforms) = 'array'::text);

ALTER TABLE public.strategi_strategies ADD CONSTRAINT strategi_strategies_pkey PRIMARY KEY (id);

ALTER TABLE public.strategi_strategies ADD CONSTRAINT strategi_strategies_metadata_check CHECK (jsonb_typeof(metadata) = 'object'::text);

ALTER TABLE public.strategi_strategies ADD CONSTRAINT strategi_strategies_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE public.strategi_strategies ADD CONSTRAINT strategi_strategies_check CHECK (source = 'Situasi'::text AND situation_slug IS NOT NULL OR source = 'Input Manual'::text);

ALTER TABLE public.strategi_strategies ADD CONSTRAINT strategi_strategies_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE public.strategi_strategies ADD CONSTRAINT strategi_strategies_title_check CHECK (length(btrim(title)) > 0);

ALTER TABLE public.strategi_strategies ADD CONSTRAINT strategi_strategies_status_check CHECK (status = ANY (ARRAY['Draf'::text, 'Dalam Penyusunan'::text, 'Siap Dilaksanakan'::text, 'Diteruskan ke Aksi'::text, 'Arsip'::text]));

ALTER TABLE public.strategi_strategies ADD CONSTRAINT strategi_strategies_source_check CHECK (source = ANY (ARRAY['Situasi'::text, 'Input Manual'::text]));

ALTER TABLE public.strategi_strategy_versions ADD CONSTRAINT strategi_strategy_versions_strategy_id_version_number_key UNIQUE (strategy_id, version_number);

ALTER TABLE public.strategi_strategy_versions ADD CONSTRAINT strategi_strategy_versions_strategy_id_fkey FOREIGN KEY (strategy_id) REFERENCES strategi_strategies(id) ON DELETE CASCADE;

ALTER TABLE public.strategi_strategy_versions ADD CONSTRAINT strategi_strategy_versions_snapshot_check CHECK (jsonb_typeof(snapshot) = 'object'::text);

ALTER TABLE public.strategi_strategy_versions ADD CONSTRAINT strategi_strategy_versions_pkey PRIMARY KEY (id);

ALTER TABLE public.strategi_strategy_versions ADD CONSTRAINT strategi_strategy_versions_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE public.strategi_strategy_versions ADD CONSTRAINT strategi_strategy_versions_version_number_check CHECK (version_number > 0);

CREATE INDEX production_approval_events_history_idx ON public.production_approval_events USING btree (production_id, created_at DESC);

CREATE INDEX production_item_versions_history_idx ON public.production_item_versions USING btree (production_id, version_number DESC);

CREATE INDEX production_items_approval_idx ON public.production_items USING btree (approval_status, updated_at DESC);

CREATE INDEX production_items_status_idx ON public.production_items USING btree (production_status, updated_at DESC);

CREATE INDEX production_items_strategy_idx ON public.production_items USING btree (strategy_slug) WHERE (strategy_slug IS NOT NULL);

CREATE INDEX production_snapshot_imports_key_imported_at_idx ON public.production_snapshot_imports USING btree (snapshot_key, imported_at DESC);

CREATE INDEX social_campaign_approvals_campaign_idx ON public.social_campaign_approvals USING btree (campaign_id, decided_at DESC);

CREATE INDEX social_campaign_history_campaign_idx ON public.social_campaign_history USING btree (campaign_id, occurred_at DESC);

CREATE INDEX social_campaign_posts_campaign_date_idx ON public.social_campaign_posts USING btree (campaign_id, scheduled_date, scheduled_time);

CREATE INDEX social_campaign_targets_campaign_idx ON public.social_campaign_targets USING btree (campaign_id);

CREATE INDEX social_campaigns_user_updated_idx ON public.social_campaigns USING btree (user_id, updated_at DESC);

CREATE INDEX strategi_action_handoffs_strategy_idx ON public.strategi_action_handoffs USING btree (strategy_id, created_at DESC);

CREATE INDEX strategi_approval_events_history_idx ON public.strategi_approval_events USING btree (strategy_id, created_at DESC);

CREATE INDEX strategi_archives_history_idx ON public.strategi_archives USING btree (strategy_id, archived_at DESC);

CREATE INDEX strategi_evidence_sources_verification_idx ON public.strategi_evidence_sources USING btree (verification_status);

CREATE INDEX strategi_evidence_sources_strategy_idx ON public.strategi_evidence_sources USING btree (strategy_id, created_at DESC);

CREATE INDEX strategi_strategies_situation_slug_idx ON public.strategi_strategies USING btree (situation_slug) WHERE (situation_slug IS NOT NULL);

CREATE INDEX strategi_strategies_status_updated_idx ON public.strategi_strategies USING btree (status, updated_at DESC);

CREATE INDEX strategi_strategy_versions_history_idx ON public.strategi_strategy_versions USING btree (strategy_id, version_number DESC);

-- SECTION B: non-Situasi RLS, policies and table grants
ALTER TABLE public.app_state ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.production_approval_events ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.production_item_versions ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.production_items ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.production_prompt_templates ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.production_snapshot_imports ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.social_campaign_approvals ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.social_campaign_history ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.social_campaign_posts ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.social_campaign_targets ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.social_campaigns ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.strategi_action_handoffs ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.strategi_approval_events ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.strategi_archives ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.strategi_evidence_sources ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.strategi_strategies ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.strategi_strategy_versions ENABLE ROW LEVEL SECURITY;

CREATE POLICY workspace_insert_authenticated ON public.app_state AS permissive FOR INSERT TO authenticated WITH CHECK ((key = ANY (ARRAY['situasi'::text, 'strategi'::text, 'aksi'::text])));

CREATE POLICY workspace_read_authenticated ON public.app_state AS permissive FOR SELECT TO authenticated USING ((key = ANY (ARRAY['situasi'::text, 'strategi'::text, 'aksi'::text])));

CREATE POLICY workspace_update_authenticated ON public.app_state AS permissive FOR UPDATE TO authenticated USING ((key = ANY (ARRAY['situasi'::text, 'strategi'::text, 'aksi'::text]))) WITH CHECK ((key = ANY (ARRAY['situasi'::text, 'strategi'::text, 'aksi'::text])));

CREATE POLICY production_approval_events_authenticated_all ON public.production_approval_events AS permissive FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY production_item_versions_authenticated_all ON public.production_item_versions AS permissive FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY production_items_authenticated_all ON public.production_items AS permissive FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY production_prompt_templates_insert_authenticated ON public.production_prompt_templates AS permissive FOR INSERT TO authenticated WITH CHECK (((( SELECT auth.uid() AS uid) IS NOT NULL) AND ((updated_by IS NULL) OR (updated_by = ( SELECT auth.uid() AS uid)))));

CREATE POLICY production_prompt_templates_select_authenticated ON public.production_prompt_templates AS permissive FOR SELECT TO authenticated USING (true);

CREATE POLICY production_prompt_templates_update_authenticated ON public.production_prompt_templates AS permissive FOR UPDATE TO authenticated USING (true) WITH CHECK (((updated_by IS NULL) OR (updated_by = ( SELECT auth.uid() AS uid))));

CREATE POLICY "Production snapshots insert authenticated" ON public.production_snapshot_imports AS permissive FOR INSERT TO authenticated WITH CHECK (true);

CREATE POLICY "Production snapshots read authenticated" ON public.production_snapshot_imports AS permissive FOR SELECT TO authenticated USING (true);

CREATE POLICY social_campaign_approvals_delete_own ON public.social_campaign_approvals AS permissive FOR DELETE TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_approvals_insert_own ON public.social_campaign_approvals AS permissive FOR INSERT TO authenticated WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_approvals_select_own ON public.social_campaign_approvals AS permissive FOR SELECT TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_approvals_update_own ON public.social_campaign_approvals AS permissive FOR UPDATE TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid))) WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_history_delete_own ON public.social_campaign_history AS permissive FOR DELETE TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_history_insert_own ON public.social_campaign_history AS permissive FOR INSERT TO authenticated WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_history_select_own ON public.social_campaign_history AS permissive FOR SELECT TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_history_update_own ON public.social_campaign_history AS permissive FOR UPDATE TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid))) WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_posts_delete_own ON public.social_campaign_posts AS permissive FOR DELETE TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_posts_insert_own ON public.social_campaign_posts AS permissive FOR INSERT TO authenticated WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_posts_select_own ON public.social_campaign_posts AS permissive FOR SELECT TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_posts_update_own ON public.social_campaign_posts AS permissive FOR UPDATE TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid))) WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_targets_delete_own ON public.social_campaign_targets AS permissive FOR DELETE TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_targets_insert_own ON public.social_campaign_targets AS permissive FOR INSERT TO authenticated WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_targets_select_own ON public.social_campaign_targets AS permissive FOR SELECT TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaign_targets_update_own ON public.social_campaign_targets AS permissive FOR UPDATE TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid))) WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaigns_delete_own ON public.social_campaigns AS permissive FOR DELETE TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaigns_insert_own ON public.social_campaigns AS permissive FOR INSERT TO authenticated WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaigns_select_own ON public.social_campaigns AS permissive FOR SELECT TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY social_campaigns_update_own ON public.social_campaigns AS permissive FOR UPDATE TO authenticated USING ((user_id = ( SELECT auth.uid() AS uid))) WITH CHECK ((user_id = ( SELECT auth.uid() AS uid)));

CREATE POLICY strategi_action_handoffs_team_access ON public.strategi_action_handoffs AS permissive FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY strategi_approval_events_team_access ON public.strategi_approval_events AS permissive FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY strategi_archives_team_access ON public.strategi_archives AS permissive FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY strategi_evidence_sources_team_access ON public.strategi_evidence_sources AS permissive FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY strategi_strategies_team_access ON public.strategi_strategies AS permissive FOR ALL TO authenticated USING (true) WITH CHECK (true);

CREATE POLICY strategi_strategy_versions_team_access ON public.strategi_strategy_versions AS permissive FOR ALL TO authenticated USING (true) WITH CHECK (true);

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.app_state TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.app_state TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_approval_events TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_approval_events TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_item_versions TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_item_versions TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_items TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_items TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_prompt_templates TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_prompt_templates TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_snapshot_imports TO anon;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_snapshot_imports TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.production_snapshot_imports TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaign_approvals TO anon;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaign_approvals TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaign_approvals TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaign_history TO anon;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaign_history TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaign_history TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaign_posts TO anon;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaign_posts TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaign_posts TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaign_targets TO anon;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaign_targets TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaign_targets TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaigns TO anon;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaigns TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.social_campaigns TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.strategi_action_handoffs TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.strategi_action_handoffs TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.strategi_approval_events TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.strategi_approval_events TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.strategi_archives TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.strategi_archives TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.strategi_evidence_sources TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.strategi_evidence_sources TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.strategi_strategies TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.strategi_strategies TO service_role;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.strategi_strategy_versions TO authenticated;

GRANT DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE ON TABLE public.strategi_strategy_versions TO service_role;

-- SECTION C: non-Situasi RPC definitions and function ACLs
CREATE OR REPLACE FUNCTION public.clear_stale_situasi_finding_risk()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if new.data_quality='insufficient' then
    new.risk := null;
    new.warning_status := 'Data belum cukup';
    new.risk_score := null;
  end if;
  return new;
end $function$


CREATE OR REPLACE FUNCTION public.handle_situasi_observation_ews()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if tg_op='DELETE' then
    perform public.refresh_situasi_ews_for_topic(old.topic_slug);
    return old;
  elsif tg_op='UPDATE' then
    if old.topic_slug is distinct from new.topic_slug then
      perform public.refresh_situasi_ews_for_topic(old.topic_slug);
    end if;
    perform public.refresh_situasi_ews_for_topic(new.topic_slug);
    return new;
  else
    perform public.refresh_situasi_ews_for_topic(new.topic_slug);
    return new;
  end if;
end;
$function$


CREATE OR REPLACE FUNCTION public.ingest_situasi_apify_observation(p_topic_slug text, p_platform text, p_actor text, p_content text, p_narrative text, p_observed_at timestamp with time zone, p_source_url text, p_region text DEFAULT NULL::text, p_metadata jsonb DEFAULT '{}'::jsonb)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v_inserted integer;
begin
  if p_topic_slug is null or p_content is null or length(trim(p_content)) = 0
     or p_source_url is null or p_observed_at is null then
    raise exception 'topic, content, source URL, and observed_at are required';
  end if;
  if not exists (select 1 from public.situasi_system_findings where slug = p_topic_slug) then
    raise exception 'unknown system finding topic';
  end if;

  insert into public.situasi_observations(
    topic_slug, actor, platform, content, narrative, region, observed_at, source_url, metadata
  ) values (
    p_topic_slug, nullif(left(trim(coalesce(p_actor,'')),300),''),
    left(coalesce(nullif(trim(p_platform),''),'Apify'),80),
    left(p_content,12000), left(coalesce(p_narrative,''),1000),
    nullif(left(trim(coalesce(p_region,'')),160),''),
    p_observed_at, p_source_url,
    coalesce(p_metadata,'{}'::jsonb) || jsonb_build_object('ingestion_source','apify')
  )
  on conflict (source_url)
    where (metadata ->> 'ingestion_source') = 'apify' and source_url is not null
  do nothing;

  get diagnostics v_inserted = row_count;
  return v_inserted = 1;
end;
$function$


CREATE OR REPLACE FUNCTION public.ingest_situasi_rss_observation(p_topic_slug text, p_actor text, p_content text, p_narrative text, p_observed_at timestamp with time zone, p_source_url text, p_metadata jsonb DEFAULT '{}'::jsonb)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v_inserted integer;
begin
  if p_topic_slug is null or p_content is null or length(trim(p_content)) = 0
     or p_source_url is null then
    raise exception 'topic, content, and source URL are required';
  end if;

  insert into public.situasi_observations(
    topic_slug, actor, platform, content, narrative, observed_at, source_url, metadata
  ) values (
    p_topic_slug, p_actor, 'RSS', left(p_content, 12000), left(p_narrative, 1000),
    p_observed_at, p_source_url, coalesce(p_metadata, '{}'::jsonb) || jsonb_build_object('ingestion_source','rss')
  )
  on conflict (source_url) where platform = 'RSS' and source_url is not null do nothing;

  get diagnostics v_inserted = row_count;
  return v_inserted = 1;
end;
$function$


CREATE OR REPLACE FUNCTION public.persist_social_campaign_atomic(p_campaign jsonb, p_targets jsonb DEFAULT '[]'::jsonb, p_posts jsonb DEFAULT '[]'::jsonb, p_approvals jsonb DEFAULT '[]'::jsonb, p_history jsonb DEFAULT '[]'::jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_user_id uuid := auth.uid();
  v_campaign_id uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  if p_campaign is null or jsonb_typeof(p_campaign) <> 'object'
     or nullif(p_campaign->>'id', '') is null
     or nullif(p_campaign->>'name', '') is null then
    raise exception 'Invalid campaign payload' using errcode = '22023';
  end if;

  insert into public.social_campaigns (
    user_id, legacy_id, name, status, approval_status, production_id,
    content_ids, purpose, direction, platforms, timing, staggered,
    submitted_by, submitted_at, submitted_day, snapshot, updated_at
  ) values (
    v_user_id, p_campaign->>'id', p_campaign->>'name',
    coalesce(p_campaign->>'status', 'Draft'), p_campaign->>'approval',
    coalesce(p_campaign->>'productionId', ''),
    coalesce(array(select jsonb_array_elements_text(coalesce(p_campaign->'contentIds','[]'::jsonb))), '{}'),
    coalesce(array(select jsonb_array_elements_text(coalesce(p_campaign->'purpose','[]'::jsonb))), '{}'),
    coalesce(p_campaign->>'direction', ''),
    coalesce(array(select jsonb_array_elements_text(coalesce(p_campaign->'platforms','[]'::jsonb))), '{}'),
    coalesce(p_campaign->'timing', '{}'::jsonb),
    coalesce((p_campaign->>'staggered')::boolean, true),
    p_campaign->>'submittedBy', p_campaign->>'submittedAt', p_campaign->>'submittedDay',
    p_campaign, now()
  )
  on conflict (user_id, legacy_id) do update set
    name=excluded.name, status=excluded.status, approval_status=excluded.approval_status,
    production_id=excluded.production_id, content_ids=excluded.content_ids,
    purpose=excluded.purpose, direction=excluded.direction, platforms=excluded.platforms,
    timing=excluded.timing, staggered=excluded.staggered,
    submitted_by=excluded.submitted_by, submitted_at=excluded.submitted_at,
    submitted_day=excluded.submitted_day, snapshot=excluded.snapshot, updated_at=now()
  returning id into v_campaign_id;

  delete from public.social_campaign_targets where campaign_id=v_campaign_id;
  delete from public.social_campaign_posts where campaign_id=v_campaign_id;
  delete from public.social_campaign_approvals where campaign_id=v_campaign_id;
  delete from public.social_campaign_history where campaign_id=v_campaign_id;

  if jsonb_typeof(coalesce(p_targets,'[]'::jsonb)) <> 'array'
     or jsonb_typeof(coalesce(p_posts,'[]'::jsonb)) <> 'array'
     or jsonb_typeof(coalesce(p_approvals,'[]'::jsonb)) <> 'array'
     or jsonb_typeof(coalesce(p_history,'[]'::jsonb)) <> 'array' then
    raise exception 'Child payloads must be JSON arrays' using errcode = '22023';
  end if;

  insert into public.social_campaign_targets
    (user_id,campaign_id,account_key,platform,handle,snapshot)
  select v_user_id,v_campaign_id,x->>'account_key',
    coalesce(x->>'platform',''),coalesce(x->>'handle',''),coalesce(x->'snapshot','{}'::jsonb)
  from jsonb_array_elements(coalesce(p_targets,'[]'::jsonb)) x;

  insert into public.social_campaign_posts
    (user_id,campaign_id,legacy_post_id,account_key,asset_id,platform,
     scheduled_date,scheduled_time,caption,prep_status,execution_status,
     published_url,error_message,snapshot,updated_at)
  select v_user_id,v_campaign_id,x->>'legacy_post_id',coalesce(x->>'account_key',''),
    coalesce(x->>'asset_id',''),coalesce(x->>'platform',''),
    nullif(x->>'scheduled_date','')::date,nullif(x->>'scheduled_time','')::time,
    coalesce(x->>'caption',''),coalesce(x->>'prep_status','Belum Disiapkan'),
    coalesce(x->>'execution_status','Ready'),x->>'published_url',x->>'error_message',
    coalesce(x->'snapshot','{}'::jsonb),now()
  from jsonb_array_elements(coalesce(p_posts,'[]'::jsonb)) x;

  insert into public.social_campaign_approvals
    (user_id,campaign_id,decision,actor,note,snapshot)
  select v_user_id,v_campaign_id,coalesce(x->>'decision',''),
    coalesce(x->>'actor',''),x->>'note',coalesce(x->'snapshot','{}'::jsonb)
  from jsonb_array_elements(coalesce(p_approvals,'[]'::jsonb)) x;

  insert into public.social_campaign_history
    (user_id,campaign_id,event_text,snapshot)
  select v_user_id,v_campaign_id,coalesce(x->>'event_text',''),
    coalesce(x->'snapshot','{}'::jsonb)
  from jsonb_array_elements(coalesce(p_history,'[]'::jsonb)) x;

  return v_campaign_id;
end;
$function$


CREATE OR REPLACE FUNCTION public.production_save_item(p_item jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_id text;
  v_version integer;
  v_existing_version integer;
  v_snapshot jsonb;
  v_history jsonb;
  v_event jsonb;
  v_event_key text;
  v_actor text;
  v_created boolean := false;
begin
  if auth.uid() is null then
    raise exception 'Unauthorized' using errcode = '28000';
  end if;

  if jsonb_typeof(p_item) <> 'object'
     or coalesce(p_item->>'id', '') = ''
     or coalesce(p_item->>'title', '') = ''
     or coalesce(p_item->>'type', '') = ''
     or coalesce(p_item->>'family', '') = ''
     or jsonb_typeof(p_item->'brief') <> 'object'
     or jsonb_typeof(p_item->'content') <> 'object' then
    raise exception 'Invalid production payload' using errcode = '22023';
  end if;

  v_id := p_item->>'id';
  v_version := greatest(coalesce((p_item->>'version')::integer, 0), 0);
  v_snapshot := p_item;
  v_history := case when jsonb_typeof(p_item->'approvals') = 'array' then p_item->'approvals' else '[]'::jsonb end;
  v_actor := auth.uid()::text;

  -- Lock existing item so concurrent writes cannot silently overwrite a newer version.
  select active_version into v_existing_version
    from public.production_items where id = v_id for update;

  if found then
    if v_version < coalesce(v_existing_version, 0) then
      raise exception 'Stale production version: incoming %, current %', v_version, v_existing_version
        using errcode = '40001';
    end if;
  else
    v_created := true;
  end if;

  insert into public.production_items (
    id, title, output_type, output_family, destinations, source,
    strategy_slug, strategy_title, situation_slug, situation_name,
    production_status, approval_status, active_version, variant, brief, content,
    review_note, submitted_by, submitted_at, submitted_day, snapshot, updated_at
  ) values (
    v_id, p_item->>'title', p_item->>'type', p_item->>'family',
    coalesce(p_item->'dest', '[]'::jsonb), coalesce(p_item->>'source', 'Manual'),
    p_item->>'strategySlug', p_item->>'strategyTitle', p_item->>'situationSlug', p_item->>'situationName',
    coalesce(p_item->>'status', 'Draft'), p_item->>'approval', v_version,
    coalesce((p_item->>'variant')::integer, 0), p_item->'brief', p_item->'content',
    p_item->>'reviewNote', v_actor, p_item->>'submittedAt', p_item->>'submittedDay',
    v_snapshot, now()
  )
  on conflict (id) do update set
    title = excluded.title, output_type = excluded.output_type, output_family = excluded.output_family,
    destinations = excluded.destinations, source = excluded.source,
    strategy_slug = excluded.strategy_slug, strategy_title = excluded.strategy_title,
    situation_slug = excluded.situation_slug, situation_name = excluded.situation_name,
    production_status = excluded.production_status, approval_status = excluded.approval_status,
    active_version = excluded.active_version, variant = excluded.variant, brief = excluded.brief,
    content = excluded.content, review_note = excluded.review_note,
    submitted_by = excluded.submitted_by, submitted_at = excluded.submitted_at,
    submitted_day = excluded.submitted_day, snapshot = excluded.snapshot, updated_at = now();

  if v_version > 0 then
    insert into public.production_item_versions
      (production_id, version_number, snapshot, change_label, created_by)
    values (
      v_id, v_version, v_snapshot,
      coalesce(p_item#>>'{history,-1,label}', 'Snapshot'),
      v_actor
    )
    on conflict (production_id, version_number) do nothing;
  end if;

  for v_event in select value from jsonb_array_elements(v_history)
  loop
    if coalesce(v_event->>'decision', '') <> '' then
      v_event_key := v_id || ':' || coalesce(v_event->>'version', '0') || ':' ||
        coalesce(v_event->>'decision', '') || ':' || coalesce(v_event->>'at', '') || ':' ||
        md5(coalesce(v_event->>'actor', '') || ':' || coalesce(v_event->>'note', ''));
      insert into public.production_approval_events
        (production_id, version_number, decision, actor, note, occurred_at, event_key)
      values (
        v_id, nullif(v_event->>'version', '')::integer, v_event->>'decision',
        v_actor, v_event->>'note', v_event->>'at', v_event_key
      )
      on conflict (event_key) do nothing;
    end if;
  end loop;

  return jsonb_build_object('id', v_id, 'version', v_version, 'created', v_created);
end;
$function$


CREATE OR REPLACE FUNCTION public.refresh_situasi_ews_for_topic(p_topic_slug text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_name text; v_recent integer:=0; v_previous integer:=0; v_actors integer:=0;
  v_regions integer:=0; v_negative numeric:=0; v_growth numeric:=0;
  v_narrative text; v_regions_label text;
  v_score integer; v_level text; v_previous_level text; v_last timestamptz;
  v_quality text:='insufficient'; v_triggers text[]:='{}';
begin
  select name into v_name from public.situasi_system_findings where slug=p_topic_slug;
  if v_name is null then return; end if;

  select count(*) filter(where observed_at>=now()-interval '7 days')::integer,
         count(*) filter(where observed_at>=now()-interval '14 days' and observed_at<now()-interval '7 days')::integer,
         count(distinct actor) filter(where observed_at>=now()-interval '7 days')::integer,
         count(distinct region) filter(where observed_at>=now()-interval '7 days')::integer,
         coalesce(100.0*count(*) filter(where observed_at>=now()-interval '7 days' and sentiment='Negatif')
           / nullif(count(*) filter(where observed_at>=now()-interval '7 days'),0),0),
         max(observed_at)
    into v_recent,v_previous,v_actors,v_regions,v_negative,v_last
    from public.situasi_observations
   where topic_slug=p_topic_slug;

  if v_last>=now()-interval '7 days' and v_recent>=5 then v_quality:='sufficient'; end if;

  select narrative into v_narrative from public.situasi_observations
   where topic_slug=p_topic_slug and observed_at>=now()-interval '7 days' and narrative is not null
   group by narrative order by count(*) desc limit 1;
  select string_agg(region, ', ' order by n desc) into v_regions_label from (
    select region,count(*) as n from public.situasi_observations
    where topic_slug=p_topic_slug and observed_at>=now()-interval '7 days' and region is not null
    group by region order by n desc limit 5
  ) region_summary;

  if v_quality='insufficient' then
    update public.situasi_system_findings set risk=null,warning_status='Data belum cukup',risk_score=null,data_quality='insufficient',
      evidence_count=v_recent,last_observed_at=v_last,updated_at=now() where slug=p_topic_slug;
    update public.situasi_ews set risk_score=null,data_quality='insufficient',evidence_count=v_recent,
      last_observed_at=v_last,last_calculated_at=now(),updated_at=now(),
      metadata=coalesce(metadata,'{}'::jsonb)||jsonb_build_object('calculation_status','insufficient_data','minimum_evidence',5,'window_days',7)
      where topic_slug=p_topic_slug;
    insert into public.situasi_risk_profiles(topic_slug,active_regions,warning_count,new_actors,
      negative_sentiment,spread_potential,growing_regions,driving_narrative,factors,dimensions,
      warnings,risk_details,unusual_activity,risk_score,data_quality,evidence_count,last_observed_at,updated_at)
    values(p_topic_slug,v_regions,0,null,null,null,null,null,'[]','[]','[]','[]',
      'Belum cukup observasi aktual terbaru untuk menghitung risiko. Diperlukan minimal 5 observasi dalam 7 hari terakhir.',
      null,'insufficient',v_recent,v_last,now())
    on conflict(topic_slug) do update set active_regions=excluded.active_regions,warning_count=0,
      new_actors=null,negative_sentiment=null,spread_potential=null,growing_regions=null,
      driving_narrative=null,factors='[]',dimensions='[]',warnings='[]',risk_details='[]',
      unusual_activity=excluded.unusual_activity,risk_score=null,data_quality='insufficient',
      evidence_count=excluded.evidence_count,last_observed_at=excluded.last_observed_at,updated_at=now();
    return;
  end if;

  v_growth:=case when v_previous>0 then 100.0*(v_recent-v_previous)::numeric/v_previous
                 else 0 end;
  v_score:=round(least(100,greatest(0,v_growth))*0.35
      + least(100,v_actors*10)*0.20 + least(100,v_regions*20)*0.20 + v_negative*0.25)::integer;
  v_level:=case when v_score>=75 then 'Kritis' when v_score>=55 then 'Tinggi'
                when v_score>=30 then 'Sedang' else 'Rendah' end;
  if v_growth>=25 then v_triggers:=array_append(v_triggers,format('Pertumbuhan observasi %.1f%% dalam 7 hari',v_growth)); end if;
  if v_actors>=5 then v_triggers:=array_append(v_triggers,format('%s aktor teramati dalam 7 hari',v_actors)); end if;
  if v_regions>=2 then v_triggers:=array_append(v_triggers,format('Aktivitas teramati di %s wilayah',v_regions)); end if;
  if v_negative>=40 then v_triggers:=array_append(v_triggers,format('Sentimen negatif %.1f%%',v_negative)); end if;
  if v_previous=0 then v_triggers:=array_append(v_triggers,'Baseline 7 hari sebelumnya belum tersedia; pertumbuhan volume tidak dihitung'); end if;
  if cardinality(v_triggers)=0 then v_triggers:=array['Indikator berada dalam pemantauan rutin']; end if;
  select level into v_previous_level from public.situasi_ews where slug=p_topic_slug;

  update public.situasi_system_findings set risk=v_level,risk_score=v_score,data_quality='sufficient',
    evidence_count=v_recent,last_observed_at=v_last,
    warning_status=case when v_score>=55 then 'Early warning aktif' else 'Dalam pemantauan' end,
    updated_at=now() where slug=p_topic_slug;

  insert into public.situasi_ews(slug,topic_slug,name,level,first_detected_at,triggers,
    handling_status,reason,metadata,risk_score,data_quality,evidence_count,last_observed_at,last_calculated_at,updated_at)
  values(p_topic_slug,p_topic_slug,v_name,v_level,now(),v_triggers,'Baru',
    'Dihitung dari observasi aktual 7 hari terakhir.',
    jsonb_build_object('calculation_status','calculated','window_days',7,
      'volume_growth_percent',round(v_growth,2),'negative_sentiment_percent',round(v_negative,2)),
    v_score,'sufficient',v_recent,v_last,now(),now())
  on conflict(slug) do update set topic_slug=excluded.topic_slug,name=excluded.name,level=excluded.level,
    triggers=excluded.triggers,reason=excluded.reason,metadata=excluded.metadata,
    risk_score=excluded.risk_score,data_quality='sufficient',evidence_count=excluded.evidence_count,
    last_observed_at=excluded.last_observed_at,last_calculated_at=now(),updated_at=now();

  insert into public.situasi_risk_profiles(topic_slug,active_regions,warning_count,new_actors,
    negative_sentiment,spread_potential,growing_regions,driving_narrative,factors,dimensions,
    warnings,risk_details,unusual_activity,risk_score,data_quality,evidence_count,last_observed_at,updated_at)
  values(p_topic_slug,v_regions,case when v_score>=55 then 1 else 0 end,v_actors::text,
    round(v_negative,1)::text||'%',v_level,coalesce(v_regions_label,v_regions::text||' wilayah'),v_narrative,
    jsonb_build_array(
      jsonb_build_object('factor','Pertumbuhan observasi','condition',round(v_growth,1)::text||'%','change',round(v_growth,1)::text||'%'),
      jsonb_build_object('factor','Aktor teramati','condition',v_actors::text,'change',v_actors::text),
      jsonb_build_object('factor','Cakupan wilayah','condition',v_regions::text,'change',v_regions::text),
      jsonb_build_object('factor','Sentimen negatif','condition',round(v_negative,1)::text||'%','change',round(v_negative,1)::text||'%')
    ),
    jsonb_build_array(
      jsonb_build_object('name','Pertumbuhan volume','impact',case when v_growth>=50 then 'Tinggi' when v_growth>=25 then 'Sedang' else 'Rendah' end,'momentum',round(v_growth,1)::text||'%'),
      jsonb_build_object('name','Aktor teramati','impact',case when v_actors>=10 then 'Tinggi' when v_actors>=5 then 'Sedang' else 'Rendah' end,'momentum',v_actors::text),
      jsonb_build_object('name','Cakupan wilayah','impact',case when v_regions>=4 then 'Tinggi' when v_regions>=2 then 'Sedang' else 'Rendah' end,'momentum',v_regions::text),
      jsonb_build_object('name','Sentimen negatif','impact',case when v_negative>=60 then 'Tinggi' when v_negative>=40 then 'Sedang' else 'Rendah' end,'momentum',round(v_negative,1)::text||'%')
    ),
    case when v_score>=55 then jsonb_build_array(jsonb_build_object('level',v_level,'title','Early warning berdasarkan observasi','meta',v_recent||' observasi / 7 hari')) else '[]' end,
    jsonb_build_array(jsonb_build_object('indicator','Observasi aktual 7 hari','level',v_level,'volume',v_recent::text,'growth',round(v_growth,1)::text||'%','actors',v_actors::text,'region',coalesce(v_regions_label,v_regions::text||' wilayah'),'status',case when v_score>=55 then 'Meningkat' else 'Dipantau' end)),
    'Skor: pertumbuhan 35%, aktor 20%, cakupan wilayah 20%, sentimen negatif 25%.',
    v_score,'sufficient',v_recent,v_last,now())
  on conflict(topic_slug) do update set active_regions=excluded.active_regions,
    warning_count=excluded.warning_count,new_actors=excluded.new_actors,
    negative_sentiment=excluded.negative_sentiment,spread_potential=excluded.spread_potential,
    growing_regions=excluded.growing_regions,factors=excluded.factors,dimensions=excluded.dimensions,
    warnings=excluded.warnings,risk_details=excluded.risk_details,unusual_activity=excluded.unusual_activity,
    risk_score=excluded.risk_score,data_quality='sufficient',evidence_count=excluded.evidence_count,
    last_observed_at=excluded.last_observed_at,updated_at=now();

  if v_previous_level is distinct from v_level then
    insert into public.situasi_ews_history(ews_slug,event_at,event,status,actor,notes)
    values(p_topic_slug,now(),
      case when v_previous_level is null then 'Early warning dibuat oleh mesin deteksi'
           else 'Level risiko berubah dari '||v_previous_level||' menjadi '||v_level end,
      'Baru','Mesin EWS',format('Skor %s/100 dari %s observasi aktual dalam 7 hari.',v_score,v_recent));
  end if;
end $function$


REVOKE ALL ON FUNCTION clear_stale_situasi_finding_risk() FROM PUBLIC;

REVOKE ALL ON FUNCTION handle_situasi_observation_ews() FROM PUBLIC;

REVOKE ALL ON FUNCTION ingest_situasi_apify_observation(text,text,text,text,text,timestamp with time zone,text,text,jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION ingest_situasi_rss_observation(text,text,text,text,timestamp with time zone,text,jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION persist_social_campaign_atomic(jsonb,jsonb,jsonb,jsonb,jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION production_save_item(jsonb) FROM PUBLIC;

REVOKE ALL ON FUNCTION refresh_situasi_ews_for_topic(text) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION clear_stale_situasi_finding_risk() TO service_role;

GRANT EXECUTE ON FUNCTION handle_situasi_observation_ews() TO service_role;

GRANT EXECUTE ON FUNCTION ingest_situasi_apify_observation(text,text,text,text,text,timestamp with time zone,text,text,jsonb) TO service_role;

GRANT EXECUTE ON FUNCTION ingest_situasi_rss_observation(text,text,text,text,timestamp with time zone,text,jsonb) TO service_role;

GRANT EXECUTE ON FUNCTION persist_social_campaign_atomic(jsonb,jsonb,jsonb,jsonb,jsonb) TO authenticated;

GRANT EXECUTE ON FUNCTION persist_social_campaign_atomic(jsonb,jsonb,jsonb,jsonb,jsonb) TO service_role;

GRANT EXECUTE ON FUNCTION production_save_item(jsonb) TO authenticated;

GRANT EXECUTE ON FUNCTION production_save_item(jsonb) TO service_role;

GRANT EXECUTE ON FUNCTION refresh_situasi_ews_for_topic(text) TO service_role;

-- SECTION D: 22 Situasi tables and catalog-derived objects
-- SEMANTIC RECONSTRUCTION FROM READ-ONLY PRODUCTION CATALOG
-- Observed: 2026-12-14 | Supabase project: kaafosgeoxcqeidtzblq
-- NOT recovered historical SQL; NOT yet a canonical migration.
-- Review/disposable-database use only. No data seed/backfill/normalization.
-- Equivalent duplicate permissive policies are consolidated.

create extension if not exists pgcrypto with schema extensions;

create table public.situasi_account_profiles (
  username text not null,
  platform text,
  status text,
  first_detected_at timestamp with time zone,
  profile_url text,
  posts_monitored bigint default 0 not null,
  interactions_monitored bigint default 0 not null,
  mentions bigint default 0 not null,
  dominant_topic text,
  activity_change text,
  behavior_change jsonb default '{}'::jsonb not null,
  ai_insight text,
  metadata jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table public.situasi_account_relations (
  id uuid default gen_random_uuid() not null,
  username text not null,
  related_username text not null,
  interactions bigint default 0 not null,
  relation_type text,
  created_at timestamp with time zone default now() not null
);

create table public.situasi_account_uploads (
  id uuid default gen_random_uuid() not null,
  username text not null,
  upload_date timestamp with time zone,
  content text not null,
  topic text,
  interactions bigint default 0 not null,
  source_url text,
  created_at timestamp with time zone default now() not null
);

create table public.situasi_actors (
  id uuid default gen_random_uuid() not null,
  topic_slug text,
  actor_name text not null,
  category text,
  platform text,
  interactions bigint default 0 not null,
  reach bigint,
  influence text,
  cluster_name text,
  dominant_narrative text,
  metadata jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null
);

create table public.situasi_apify_ingestion_runs (
  id uuid default gen_random_uuid() not null,
  source_category text not null,
  actor_id text not null,
  actor_run_id text,
  dataset_id text,
  status text default 'running'::text not null,
  items_seen integer default 0 not null,
  items_saved integer default 0 not null,
  observations_inserted integer default 0 not null,
  duplicates_skipped integer default 0 not null,
  unmatched_items integer default 0 not null,
  errors jsonb default '[]'::jsonb not null,
  metadata jsonb default '{}'::jsonb not null,
  started_at timestamp with time zone default now() not null,
  finished_at timestamp with time zone
);

create table public.situasi_apify_items (
  id uuid default gen_random_uuid() not null,
  item_hash text not null,
  run_id uuid,
  source_category text not null,
  source_name text,
  platform text,
  title text,
  content text not null,
  source_url text,
  published_at timestamp with time zone,
  province text,
  region text,
  actor_name text,
  topic_slug text,
  match_status text default 'unmatched'::text not null,
  raw_item jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null
);

create table public.situasi_clusters (
  id uuid default gen_random_uuid() not null,
  topic_slug text,
  cluster_name text not null,
  member_count bigint default 0 not null,
  focus text,
  metadata jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null
);

create table public.situasi_comments (
  id uuid default gen_random_uuid() not null,
  topic_slug text,
  content text not null,
  actor text,
  platform text,
  sentiment text,
  emotion text,
  observed_at timestamp with time zone,
  parent_post text,
  source_url text,
  metadata jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null
);

create table public.situasi_ews (
  slug text not null,
  topic_slug text,
  name text not null,
  level text default 'Sedang'::text not null,
  first_detected_at timestamp with time zone,
  triggers text[] default '{}'::text[] not null,
  handling_status text default 'Baru'::text not null,
  pic text,
  reason text,
  metadata jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  risk_score integer,
  data_quality text default 'insufficient'::text not null,
  evidence_count integer default 0 not null,
  last_observed_at timestamp with time zone,
  last_calculated_at timestamp with time zone
);

create table public.situasi_ews_history (
  id uuid default gen_random_uuid() not null,
  ews_slug text not null,
  event_at timestamp with time zone default now() not null,
  event text not null,
  status text default 'Baru'::text not null,
  actor text,
  notes text,
  created_at timestamp with time zone default now() not null
);

create table public.situasi_manipulation_contents (
  id uuid default gen_random_uuid() not null,
  pattern_id text not null,
  content text not null,
  actor text,
  platform text,
  observed_at timestamp with time zone,
  reason text,
  source_url text,
  metadata jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null
);

create table public.situasi_manipulation_patterns (
  id text not null,
  topic_slug text,
  name text not null,
  description text default ''::text not null,
  detected_count bigint default 0 not null,
  trend text,
  dominant_platform text,
  related_narrative text,
  example text,
  metadata jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table public.situasi_narratives (
  id uuid default gen_random_uuid() not null,
  topic_slug text,
  name text not null,
  volume bigint default 0 not null,
  actor_count bigint default 0 not null,
  growth_percent numeric(8,2),
  status text,
  metadata jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null
);

create table public.situasi_observations (
  id uuid default gen_random_uuid() not null,
  topic_slug text,
  actor text,
  platform text default ''::text not null,
  content text not null,
  narrative text,
  sentiment text,
  emotion text,
  region text,
  risk text,
  observed_at timestamp with time zone,
  source_url text,
  metadata jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null
);

create table public.situasi_region_metrics (
  id uuid default gen_random_uuid() not null,
  topic_slug text,
  region_name text not null,
  period_date date,
  volume bigint default 0 not null,
  growth_percent numeric(8,2),
  metadata jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null
);

create table public.situasi_risk_profiles (
  topic_slug text not null,
  active_regions integer default 0 not null,
  warning_count integer default 0 not null,
  new_actors text,
  negative_sentiment text,
  spread_potential text,
  growing_regions text,
  driving_narrative text,
  factors jsonb default '[]'::jsonb not null,
  dimensions jsonb default '[]'::jsonb not null,
  warnings jsonb default '[]'::jsonb not null,
  risk_details jsonb default '[]'::jsonb not null,
  unusual_activity text,
  updated_at timestamp with time zone default now() not null,
  risk_score integer,
  data_quality text default 'insufficient'::text not null,
  evidence_count integer default 0 not null,
  last_observed_at timestamp with time zone
);

create table public.situasi_rss_ingestion_runs (
  id uuid default gen_random_uuid() not null,
  started_at timestamp with time zone default now() not null,
  finished_at timestamp with time zone,
  status text default 'running'::text not null,
  feeds_checked integer default 0 not null,
  articles_seen integer default 0 not null,
  observations_inserted integer default 0 not null,
  duplicates_skipped integer default 0 not null,
  unmatched_articles integer default 0 not null,
  errors jsonb default '[]'::jsonb not null,
  metadata jsonb default '{}'::jsonb not null
);

create table public.situasi_sentiment_metrics (
  id uuid default gen_random_uuid() not null,
  topic_slug text,
  period_date date default CURRENT_DATE not null,
  platform text,
  sentiment text not null,
  item_count bigint default 0 not null,
  percentage numeric(5,2),
  created_at timestamp with time zone default now() not null
);

create table public.situasi_system_findings (
  slug text not null,
  name text not null,
  risk text,
  status text default 'Baru'::text not null,
  volume bigint default 0 not null,
  actor_count bigint default 0 not null,
  narrative_count bigint default 0 not null,
  since_label text default ''::text not null,
  description text default ''::text not null,
  platforms text[] default '{}'::text[] not null,
  region_scope text default 'Nasional'::text not null,
  keywords text[] default '{}'::text[] not null,
  detected_reason text,
  triggers text[] default '{}'::text[] not null,
  growth text,
  regions_growing text,
  dominant_narrative text,
  warning_status text,
  metadata jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  risk_score integer,
  data_quality text default 'insufficient'::text not null,
  evidence_count integer default 0 not null,
  last_observed_at timestamp with time zone
);

create table public.situasi_topic_monitoring (
  id uuid default gen_random_uuid() not null,
  finding_slug text not null,
  monitored_by text,
  monitored_at timestamp with time zone default now() not null,
  notes text
);

create table public.situasi_topics (
  slug text not null,
  name text not null,
  source text default 'Topik Pantauan'::text not null,
  risk text,
  status text default 'Baru'::text not null,
  volume bigint default 0 not null,
  actor_count bigint default 0 not null,
  narrative_count bigint default 0 not null,
  since_at timestamp with time zone,
  description text default ''::text not null,
  platforms text[] default '{}'::text[] not null,
  region_scope text default 'Nasional'::text not null,
  keywords text[] default '{}'::text[] not null,
  metadata jsonb default '{}'::jsonb not null,
  created_by text,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table public.situasi_trend_points (
  id uuid default gen_random_uuid() not null,
  topic_slug text,
  period_date date not null,
  volume bigint default 0 not null,
  actual_volume bigint,
  forecast_volume bigint,
  metadata jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null
);

-- Constraints captured from pg_constraint.

alter table public.situasi_account_profiles add constraint situasi_account_profiles_pkey PRIMARY KEY (username);
alter table public.situasi_account_relations add constraint situasi_account_relations_pkey PRIMARY KEY (id);
alter table public.situasi_account_relations add constraint situasi_account_relations_username_fkey FOREIGN KEY (username) REFERENCES situasi_account_profiles(username) ON DELETE CASCADE;
alter table public.situasi_account_relations add constraint situasi_account_relations_username_related_username_relatio_key UNIQUE (username, related_username, relation_type);
alter table public.situasi_account_uploads add constraint situasi_account_uploads_pkey PRIMARY KEY (id);
alter table public.situasi_account_uploads add constraint situasi_account_uploads_username_fkey FOREIGN KEY (username) REFERENCES situasi_account_profiles(username) ON DELETE CASCADE;
alter table public.situasi_actors add constraint situasi_actors_pkey PRIMARY KEY (id);
alter table public.situasi_apify_ingestion_runs add constraint situasi_apify_ingestion_runs_pkey PRIMARY KEY (id);
alter table public.situasi_apify_ingestion_runs add constraint situasi_apify_ingestion_runs_source_category_check CHECK ((source_category = ANY (ARRAY['news'::text, 'social'::text, 'government'::text])));
alter table public.situasi_apify_ingestion_runs add constraint situasi_apify_ingestion_runs_status_check CHECK ((status = ANY (ARRAY['running'::text, 'success'::text, 'partial'::text, 'failed'::text])));
alter table public.situasi_apify_items add constraint situasi_apify_items_item_hash_key UNIQUE (item_hash);
alter table public.situasi_apify_items add constraint situasi_apify_items_match_status_check CHECK ((match_status = ANY (ARRAY['unmatched'::text, 'matched'::text, 'missing_timestamp'::text, 'missing_source_url'::text])));
alter table public.situasi_apify_items add constraint situasi_apify_items_pkey PRIMARY KEY (id);
alter table public.situasi_apify_items add constraint situasi_apify_items_run_id_fkey FOREIGN KEY (run_id) REFERENCES situasi_apify_ingestion_runs(id) ON DELETE SET NULL;
alter table public.situasi_apify_items add constraint situasi_apify_items_source_category_check CHECK ((source_category = ANY (ARRAY['news'::text, 'social'::text, 'government'::text])));
alter table public.situasi_apify_items add constraint situasi_apify_items_topic_slug_fkey FOREIGN KEY (topic_slug) REFERENCES situasi_system_findings(slug) ON DELETE SET NULL;
alter table public.situasi_clusters add constraint situasi_clusters_pkey PRIMARY KEY (id);
alter table public.situasi_comments add constraint situasi_comments_pkey PRIMARY KEY (id);
alter table public.situasi_ews add constraint situasi_ews_data_quality_check CHECK ((data_quality = ANY (ARRAY['sufficient'::text, 'insufficient'::text])));
alter table public.situasi_ews add constraint situasi_ews_level_check CHECK ((level = ANY (ARRAY['Rendah'::text, 'Sedang'::text, 'Tinggi'::text, 'Kritis'::text])));
alter table public.situasi_ews add constraint situasi_ews_pkey PRIMARY KEY (slug);
alter table public.situasi_ews add constraint situasi_ews_risk_score_check CHECK (((risk_score IS NULL) OR ((risk_score >= 0) AND (risk_score <= 100))));
alter table public.situasi_ews add constraint situasi_ews_topic_slug_fkey FOREIGN KEY (topic_slug) REFERENCES situasi_system_findings(slug) ON DELETE CASCADE;
alter table public.situasi_ews_history add constraint situasi_ews_history_ews_slug_fkey FOREIGN KEY (ews_slug) REFERENCES situasi_ews(slug) ON DELETE CASCADE;
alter table public.situasi_ews_history add constraint situasi_ews_history_pkey PRIMARY KEY (id);
alter table public.situasi_ews_history add constraint situasi_ews_history_status_check CHECK ((status = ANY (ARRAY['Baru'::text, 'Diterima'::text, 'Dalam Penanganan'::text, 'Dalam Pemantauan'::text, 'Selesai'::text])));
alter table public.situasi_manipulation_contents add constraint situasi_manipulation_contents_pattern_id_fkey FOREIGN KEY (pattern_id) REFERENCES situasi_manipulation_patterns(id) ON DELETE CASCADE;
alter table public.situasi_manipulation_contents add constraint situasi_manipulation_contents_pkey PRIMARY KEY (id);
alter table public.situasi_manipulation_patterns add constraint situasi_manipulation_patterns_pkey PRIMARY KEY (id);
alter table public.situasi_narratives add constraint situasi_narratives_pkey PRIMARY KEY (id);
alter table public.situasi_observations add constraint situasi_observations_pkey PRIMARY KEY (id);
alter table public.situasi_region_metrics add constraint situasi_region_metrics_pkey PRIMARY KEY (id);
alter table public.situasi_risk_profiles add constraint situasi_risk_details_array CHECK ((jsonb_typeof(risk_details) = 'array'::text));
alter table public.situasi_risk_profiles add constraint situasi_risk_dimensions_array CHECK ((jsonb_typeof(dimensions) = 'array'::text));
alter table public.situasi_risk_profiles add constraint situasi_risk_factors_array CHECK ((jsonb_typeof(factors) = 'array'::text));
alter table public.situasi_risk_profiles add constraint situasi_risk_profiles_pkey PRIMARY KEY (topic_slug);
alter table public.situasi_risk_profiles add constraint situasi_risk_profiles_quality_check CHECK ((data_quality = ANY (ARRAY['sufficient'::text, 'insufficient'::text])));
alter table public.situasi_risk_profiles add constraint situasi_risk_profiles_score_check CHECK (((risk_score IS NULL) OR ((risk_score >= 0) AND (risk_score <= 100))));
alter table public.situasi_risk_profiles add constraint situasi_risk_profiles_topic_slug_fkey FOREIGN KEY (topic_slug) REFERENCES situasi_system_findings(slug) ON DELETE CASCADE;
alter table public.situasi_risk_profiles add constraint situasi_risk_warnings_array CHECK ((jsonb_typeof(warnings) = 'array'::text));
alter table public.situasi_rss_ingestion_runs add constraint situasi_rss_ingestion_runs_pkey PRIMARY KEY (id);
alter table public.situasi_rss_ingestion_runs add constraint situasi_rss_ingestion_runs_status_check CHECK ((status = ANY (ARRAY['running'::text, 'success'::text, 'partial'::text, 'failed'::text])));
alter table public.situasi_sentiment_metrics add constraint situasi_sentiment_metrics_pkey PRIMARY KEY (id);
alter table public.situasi_sentiment_metrics add constraint situasi_sentiment_percentage_check CHECK (((percentage IS NULL) OR ((percentage >= (0)::numeric) AND (percentage <= (100)::numeric))));
alter table public.situasi_sentiment_metrics add constraint situasi_sentiment_value_check CHECK ((sentiment = ANY (ARRAY['Negatif'::text, 'Netral'::text, 'Positif'::text])));
alter table public.situasi_system_findings add constraint situasi_findings_data_quality_check CHECK ((data_quality = ANY (ARRAY['sufficient'::text, 'insufficient'::text])));
alter table public.situasi_system_findings add constraint situasi_system_findings_actor_count_check CHECK ((actor_count >= 0));
alter table public.situasi_system_findings add constraint situasi_system_findings_metadata_check CHECK ((jsonb_typeof(metadata) = 'object'::text));
alter table public.situasi_system_findings add constraint situasi_system_findings_narrative_count_check CHECK ((narrative_count >= 0));
alter table public.situasi_system_findings add constraint situasi_system_findings_pkey PRIMARY KEY (slug);
alter table public.situasi_system_findings add constraint situasi_system_findings_risk_check CHECK (((risk IS NULL) OR (risk = ANY (ARRAY['Rendah'::text, 'Sedang'::text, 'Tinggi'::text, 'Kritis'::text]))));
alter table public.situasi_system_findings add constraint situasi_system_findings_volume_check CHECK ((volume >= 0));
alter table public.situasi_topic_monitoring add constraint situasi_topic_monitoring_finding_slug_fkey FOREIGN KEY (finding_slug) REFERENCES situasi_system_findings(slug) ON UPDATE CASCADE ON DELETE CASCADE;
alter table public.situasi_topic_monitoring add constraint situasi_topic_monitoring_finding_slug_key UNIQUE (finding_slug);
alter table public.situasi_topic_monitoring add constraint situasi_topic_monitoring_pkey PRIMARY KEY (id);
alter table public.situasi_topics add constraint situasi_topics_metadata_object CHECK ((jsonb_typeof(metadata) = 'object'::text));
alter table public.situasi_topics add constraint situasi_topics_pkey PRIMARY KEY (slug);
alter table public.situasi_topics add constraint situasi_topics_source_check CHECK ((source = ANY (ARRAY['Temuan Sistem'::text, 'Topik Pantauan'::text])));
alter table public.situasi_trend_points add constraint situasi_trend_points_pkey PRIMARY KEY (id);
alter table public.situasi_trend_points add constraint situasi_trend_points_topic_slug_period_date_key UNIQUE (topic_slug, period_date);

-- Non-constraint indexes from pg_indexes.

CREATE INDEX idx_situasi_account_profiles_updated ON public.situasi_account_profiles USING btree (updated_at DESC);
CREATE INDEX idx_situasi_account_relations_related_username ON public.situasi_account_relations USING btree (related_username);
CREATE INDEX idx_situasi_actors_topic ON public.situasi_actors USING btree (topic_slug);
CREATE INDEX situasi_apify_runs_started_idx ON public.situasi_apify_ingestion_runs USING btree (started_at DESC);
CREATE INDEX situasi_apify_runs_status_idx ON public.situasi_apify_ingestion_runs USING btree (status, source_category);
CREATE INDEX situasi_apify_items_category_created_idx ON public.situasi_apify_items USING btree (source_category, created_at DESC);
CREATE INDEX situasi_apify_items_province_published_idx ON public.situasi_apify_items USING btree (province, published_at DESC);
CREATE INDEX situasi_apify_items_topic_published_idx ON public.situasi_apify_items USING btree (topic_slug, published_at DESC);
CREATE INDEX idx_situasi_clusters_topic ON public.situasi_clusters USING btree (topic_slug);
CREATE INDEX idx_situasi_comments_topic_time ON public.situasi_comments USING btree (topic_slug, observed_at DESC);
CREATE INDEX idx_situasi_ews_level ON public.situasi_ews USING btree (level);
CREATE INDEX idx_situasi_ews_topic ON public.situasi_ews USING btree (topic_slug);
CREATE INDEX situasi_ews_quality_level_idx ON public.situasi_ews USING btree (data_quality, level);
CREATE INDEX idx_situasi_ews_history_slug_time ON public.situasi_ews_history USING btree (ews_slug, event_at DESC);
CREATE INDEX idx_situasi_manipulation_contents_pattern ON public.situasi_manipulation_contents USING btree (pattern_id);
CREATE INDEX idx_situasi_manipulation_patterns_topic ON public.situasi_manipulation_patterns USING btree (topic_slug);
CREATE INDEX idx_situasi_narratives_topic ON public.situasi_narratives USING btree (topic_slug);
CREATE INDEX idx_situasi_observations_time ON public.situasi_observations USING btree (observed_at DESC);
CREATE INDEX idx_situasi_observations_topic ON public.situasi_observations USING btree (topic_slug);
CREATE INDEX idx_situasi_observations_topic_time ON public.situasi_observations USING btree (topic_slug, observed_at DESC);
CREATE UNIQUE INDEX situasi_observations_apify_source_url_uidx ON public.situasi_observations USING btree (source_url) WHERE (((metadata ->> 'ingestion_source'::text) = 'apify'::text) AND (source_url IS NOT NULL));
CREATE UNIQUE INDEX situasi_observations_rss_source_url_uidx ON public.situasi_observations USING btree (source_url) WHERE ((platform = 'RSS'::text) AND (source_url IS NOT NULL));
CREATE INDEX situasi_observations_topic_observed_idx ON public.situasi_observations USING btree (topic_slug, observed_at DESC);
CREATE INDEX idx_situasi_regions_topic_date ON public.situasi_region_metrics USING btree (topic_slug, period_date DESC);
CREATE INDEX idx_situasi_sentiment_topic_date ON public.situasi_sentiment_metrics USING btree (topic_slug, period_date DESC);
CREATE INDEX situasi_system_findings_risk_idx ON public.situasi_system_findings USING btree (risk);
CREATE INDEX situasi_system_findings_status_idx ON public.situasi_system_findings USING btree (status);
CREATE INDEX idx_situasi_topic_monitoring_finding_slug ON public.situasi_topic_monitoring USING btree (finding_slug);
CREATE INDEX idx_situasi_trend_topic_date ON public.situasi_trend_points USING btree (topic_slug, period_date);
CREATE INDEX idx_situasi_trends_topic_date ON public.situasi_trend_points USING btree (topic_slug, period_date DESC);

-- RLS and canonicalized policies.

alter table public.situasi_account_profiles enable row level security;
create policy situasi_account_profiles_authenticated_all on public.situasi_account_profiles for all to authenticated using (true) with check (true);
alter table public.situasi_account_relations enable row level security;
create policy situasi_account_relations_authenticated_all on public.situasi_account_relations for all to authenticated using (true) with check (true);
alter table public.situasi_account_uploads enable row level security;
create policy situasi_account_uploads_authenticated_all on public.situasi_account_uploads for all to authenticated using (true) with check (true);
alter table public.situasi_actors enable row level security;
create policy situasi_actors_authenticated_all on public.situasi_actors for all to authenticated using (true) with check (true);
alter table public.situasi_apify_ingestion_runs enable row level security;
create policy situasi_apify_runs_read_authenticated on public.situasi_apify_ingestion_runs for select to authenticated using (true);
alter table public.situasi_apify_items enable row level security;
create policy situasi_apify_items_read_authenticated on public.situasi_apify_items for select to authenticated using (true);
alter table public.situasi_clusters enable row level security;
create policy situasi_clusters_authenticated_all on public.situasi_clusters for all to authenticated using (true) with check (true);
alter table public.situasi_comments enable row level security;
create policy situasi_comments_authenticated_all on public.situasi_comments for all to authenticated using (true) with check (true);
alter table public.situasi_ews enable row level security;
create policy situasi_ews_read_authenticated on public.situasi_ews for select to authenticated using (true);
alter table public.situasi_ews_history enable row level security;
create policy situasi_ews_history_read_authenticated on public.situasi_ews_history for select to authenticated using (true);
alter table public.situasi_manipulation_contents enable row level security;
create policy situasi_manipulation_contents_authenticated_all on public.situasi_manipulation_contents for all to authenticated using (true) with check (true);
alter table public.situasi_manipulation_patterns enable row level security;
create policy situasi_manipulation_patterns_authenticated_all on public.situasi_manipulation_patterns for all to authenticated using (true) with check (true);
alter table public.situasi_narratives enable row level security;
create policy situasi_narratives_authenticated_all on public.situasi_narratives for all to authenticated using (true) with check (true);
alter table public.situasi_observations enable row level security;
create policy situasi_observations_read_authenticated on public.situasi_observations for select to authenticated using (true);
alter table public.situasi_region_metrics enable row level security;
create policy situasi_region_metrics_authenticated_all on public.situasi_region_metrics for all to authenticated using (true) with check (true);
alter table public.situasi_risk_profiles enable row level security;
create policy situasi_risk_profiles_read_authenticated on public.situasi_risk_profiles for select to authenticated using (true);
alter table public.situasi_rss_ingestion_runs enable row level security;
create policy situasi_rss_runs_read_authenticated on public.situasi_rss_ingestion_runs for select to authenticated using (true);
alter table public.situasi_sentiment_metrics enable row level security;
create policy situasi_sentiment_metrics_authenticated_all on public.situasi_sentiment_metrics for all to authenticated using (true) with check (true);
alter table public.situasi_system_findings enable row level security;
create policy situasi_findings_read_authenticated on public.situasi_system_findings for select to authenticated using (true);
alter table public.situasi_topic_monitoring enable row level security;
create policy situasi_topic_monitoring_authenticated_all on public.situasi_topic_monitoring for all to authenticated using (true) with check (true);
alter table public.situasi_topics enable row level security;
create policy situasi_topics_authenticated_all on public.situasi_topics for all to authenticated using (true) with check (true);
alter table public.situasi_trend_points enable row level security;
create policy situasi_trend_points_authenticated_all on public.situasi_trend_points for all to authenticated using (true) with check (true);

-- Rebuild ACLs to the observed effective grants deterministically; RLS policies are defined above.
revoke all privileges on table public.situasi_account_profiles, public.situasi_account_relations, public.situasi_account_uploads, public.situasi_actors, public.situasi_apify_ingestion_runs, public.situasi_apify_items, public.situasi_clusters, public.situasi_comments, public.situasi_ews, public.situasi_ews_history, public.situasi_manipulation_contents, public.situasi_manipulation_patterns, public.situasi_narratives, public.situasi_observations, public.situasi_region_metrics, public.situasi_risk_profiles, public.situasi_rss_ingestion_runs, public.situasi_sentiment_metrics, public.situasi_system_findings, public.situasi_topic_monitoring, public.situasi_topics, public.situasi_trend_points from anon, authenticated, public;
grant all privileges on table public.situasi_account_profiles, public.situasi_account_relations, public.situasi_account_uploads, public.situasi_actors, public.situasi_apify_ingestion_runs, public.situasi_apify_items, public.situasi_clusters, public.situasi_comments, public.situasi_ews, public.situasi_ews_history, public.situasi_manipulation_contents, public.situasi_manipulation_patterns, public.situasi_narratives, public.situasi_observations, public.situasi_region_metrics, public.situasi_risk_profiles, public.situasi_rss_ingestion_runs, public.situasi_sentiment_metrics, public.situasi_system_findings, public.situasi_topic_monitoring, public.situasi_topics, public.situasi_trend_points to service_role;

grant all privileges on table public.situasi_account_profiles, public.situasi_account_relations, public.situasi_account_uploads, public.situasi_actors, public.situasi_clusters, public.situasi_comments, public.situasi_ews, public.situasi_ews_history, public.situasi_manipulation_contents, public.situasi_manipulation_patterns, public.situasi_narratives, public.situasi_observations, public.situasi_region_metrics, public.situasi_risk_profiles, public.situasi_rss_ingestion_runs, public.situasi_sentiment_metrics, public.situasi_system_findings, public.situasi_topic_monitoring, public.situasi_topics, public.situasi_trend_points to authenticated;
grant select, references, trigger, truncate, maintain on table public.situasi_apify_ingestion_runs, public.situasi_apify_items to authenticated;

-- Legacy anon ACLs observed in production; no anon RLS policies exist for these tables.
grant all privileges on table public.situasi_rss_ingestion_runs, public.situasi_topic_monitoring, public.situasi_topics to anon;
grant select, references, trigger, truncate, maintain on table public.situasi_apify_ingestion_runs, public.situasi_apify_items to anon;

-- Exact current function definitions from pg_get_functiondef.

CREATE OR REPLACE FUNCTION public.clear_stale_situasi_finding_risk()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if new.data_quality='insufficient' then
    new.risk := null;
    new.warning_status := 'Data belum cukup';
    new.risk_score := null;
  end if;
  return new;
end $function$

CREATE OR REPLACE FUNCTION public.handle_situasi_observation_ews()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if tg_op='DELETE' then
    perform public.refresh_situasi_ews_for_topic(old.topic_slug);
    return old;
  elsif tg_op='UPDATE' then
    if old.topic_slug is distinct from new.topic_slug then
      perform public.refresh_situasi_ews_for_topic(old.topic_slug);
    end if;
    perform public.refresh_situasi_ews_for_topic(new.topic_slug);
    return new;
  else
    perform public.refresh_situasi_ews_for_topic(new.topic_slug);
    return new;
  end if;
end;
$function$

CREATE OR REPLACE FUNCTION public.ingest_situasi_apify_observation(p_topic_slug text, p_platform text, p_actor text, p_content text, p_narrative text, p_observed_at timestamp with time zone, p_source_url text, p_region text DEFAULT NULL::text, p_metadata jsonb DEFAULT '{}'::jsonb)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v_inserted integer;
begin
  if p_topic_slug is null or p_content is null or length(trim(p_content)) = 0
     or p_source_url is null or p_observed_at is null then
    raise exception 'topic, content, source URL, and observed_at are required';
  end if;
  if not exists (select 1 from public.situasi_system_findings where slug = p_topic_slug) then
    raise exception 'unknown system finding topic';
  end if;

  insert into public.situasi_observations(
    topic_slug, actor, platform, content, narrative, region, observed_at, source_url, metadata
  ) values (
    p_topic_slug, nullif(left(trim(coalesce(p_actor,'')),300),''),
    left(coalesce(nullif(trim(p_platform),''),'Apify'),80),
    left(p_content,12000), left(coalesce(p_narrative,''),1000),
    nullif(left(trim(coalesce(p_region,'')),160),''),
    p_observed_at, p_source_url,
    coalesce(p_metadata,'{}'::jsonb) || jsonb_build_object('ingestion_source','apify')
  )
  on conflict (source_url)
    where (metadata ->> 'ingestion_source') = 'apify' and source_url is not null
  do nothing;

  get diagnostics v_inserted = row_count;
  return v_inserted = 1;
end;
$function$

CREATE OR REPLACE FUNCTION public.ingest_situasi_rss_observation(p_topic_slug text, p_actor text, p_content text, p_narrative text, p_observed_at timestamp with time zone, p_source_url text, p_metadata jsonb DEFAULT '{}'::jsonb)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v_inserted integer;
begin
  if p_topic_slug is null or p_content is null or length(trim(p_content)) = 0
     or p_source_url is null then
    raise exception 'topic, content, and source URL are required';
  end if;

  insert into public.situasi_observations(
    topic_slug, actor, platform, content, narrative, observed_at, source_url, metadata
  ) values (
    p_topic_slug, p_actor, 'RSS', left(p_content, 12000), left(p_narrative, 1000),
    p_observed_at, p_source_url, coalesce(p_metadata, '{}'::jsonb) || jsonb_build_object('ingestion_source','rss')
  )
  on conflict (source_url) where platform = 'RSS' and source_url is not null do nothing;

  get diagnostics v_inserted = row_count;
  return v_inserted = 1;
end;
$function$

CREATE OR REPLACE FUNCTION public.refresh_situasi_ews_for_topic(p_topic_slug text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_name text; v_recent integer:=0; v_previous integer:=0; v_actors integer:=0;
  v_regions integer:=0; v_negative numeric:=0; v_growth numeric:=0;
  v_narrative text; v_regions_label text;
  v_score integer; v_level text; v_previous_level text; v_last timestamptz;
  v_quality text:='insufficient'; v_triggers text[]:='{}';
begin
  select name into v_name from public.situasi_system_findings where slug=p_topic_slug;
  if v_name is null then return; end if;

  select count(*) filter(where observed_at>=now()-interval '7 days')::integer,
         count(*) filter(where observed_at>=now()-interval '14 days' and observed_at<now()-interval '7 days')::integer,
         count(distinct actor) filter(where observed_at>=now()-interval '7 days')::integer,
         count(distinct region) filter(where observed_at>=now()-interval '7 days')::integer,
         coalesce(100.0*count(*) filter(where observed_at>=now()-interval '7 days' and sentiment='Negatif')
           / nullif(count(*) filter(where observed_at>=now()-interval '7 days'),0),0),
         max(observed_at)
    into v_recent,v_previous,v_actors,v_regions,v_negative,v_last
    from public.situasi_observations
   where topic_slug=p_topic_slug;

  if v_last>=now()-interval '7 days' and v_recent>=5 then v_quality:='sufficient'; end if;

  select narrative into v_narrative from public.situasi_observations
   where topic_slug=p_topic_slug and observed_at>=now()-interval '7 days' and narrative is not null
   group by narrative order by count(*) desc limit 1;
  select string_agg(region, ', ' order by n desc) into v_regions_label from (
    select region,count(*) as n from public.situasi_observations
    where topic_slug=p_topic_slug and observed_at>=now()-interval '7 days' and region is not null
    group by region order by n desc limit 5
  ) region_summary;

  if v_quality='insufficient' then
    update public.situasi_system_findings set risk=null,warning_status='Data belum cukup',risk_score=null,data_quality='insufficient',
      evidence_count=v_recent,last_observed_at=v_last,updated_at=now() where slug=p_topic_slug;
    update public.situasi_ews set risk_score=null,data_quality='insufficient',evidence_count=v_recent,
      last_observed_at=v_last,last_calculated_at=now(),updated_at=now(),
      metadata=coalesce(metadata,'{}'::jsonb)||jsonb_build_object('calculation_status','insufficient_data','minimum_evidence',5,'window_days',7)
      where topic_slug=p_topic_slug;
    insert into public.situasi_risk_profiles(topic_slug,active_regions,warning_count,new_actors,
      negative_sentiment,spread_potential,growing_regions,driving_narrative,factors,dimensions,
      warnings,risk_details,unusual_activity,risk_score,data_quality,evidence_count,last_observed_at,updated_at)
    values(p_topic_slug,v_regions,0,null,null,null,null,null,'[]','[]','[]','[]',
      'Belum cukup observasi aktual terbaru untuk menghitung risiko. Diperlukan minimal 5 observasi dalam 7 hari terakhir.',
      null,'insufficient',v_recent,v_last,now())
    on conflict(topic_slug) do update set active_regions=excluded.active_regions,warning_count=0,
      new_actors=null,negative_sentiment=null,spread_potential=null,growing_regions=null,
      driving_narrative=null,factors='[]',dimensions='[]',warnings='[]',risk_details='[]',
      unusual_activity=excluded.unusual_activity,risk_score=null,data_quality='insufficient',
      evidence_count=excluded.evidence_count,last_observed_at=excluded.last_observed_at,updated_at=now();
    return;
  end if;

  v_growth:=case when v_previous>0 then 100.0*(v_recent-v_previous)::numeric/v_previous
                 else 0 end;
  v_score:=round(least(100,greatest(0,v_growth))*0.35
      + least(100,v_actors*10)*0.20 + least(100,v_regions*20)*0.20 + v_negative*0.25)::integer;
  v_level:=case when v_score>=75 then 'Kritis' when v_score>=55 then 'Tinggi'
                when v_score>=30 then 'Sedang' else 'Rendah' end;
  if v_growth>=25 then v_triggers:=array_append(v_triggers,format('Pertumbuhan observasi %.1f%% dalam 7 hari',v_growth)); end if;
  if v_actors>=5 then v_triggers:=array_append(v_triggers,format('%s aktor teramati dalam 7 hari',v_actors)); end if;
  if v_regions>=2 then v_triggers:=array_append(v_triggers,format('Aktivitas teramati di %s wilayah',v_regions)); end if;
  if v_negative>=40 then v_triggers:=array_append(v_triggers,format('Sentimen negatif %.1f%%',v_negative)); end if;
  if v_previous=0 then v_triggers:=array_append(v_triggers,'Baseline 7 hari sebelumnya belum tersedia; pertumbuhan volume tidak dihitung'); end if;
  if cardinality(v_triggers)=0 then v_triggers:=array['Indikator berada dalam pemantauan rutin']; end if;
  select level into v_previous_level from public.situasi_ews where slug=p_topic_slug;

  update public.situasi_system_findings set risk=v_level,risk_score=v_score,data_quality='sufficient',
    evidence_count=v_recent,last_observed_at=v_last,
    warning_status=case when v_score>=55 then 'Early warning aktif' else 'Dalam pemantauan' end,
    updated_at=now() where slug=p_topic_slug;

  insert into public.situasi_ews(slug,topic_slug,name,level,first_detected_at,triggers,
    handling_status,reason,metadata,risk_score,data_quality,evidence_count,last_observed_at,last_calculated_at,updated_at)
  values(p_topic_slug,p_topic_slug,v_name,v_level,now(),v_triggers,'Baru',
    'Dihitung dari observasi aktual 7 hari terakhir.',
    jsonb_build_object('calculation_status','calculated','window_days',7,
      'volume_growth_percent',round(v_growth,2),'negative_sentiment_percent',round(v_negative,2)),
    v_score,'sufficient',v_recent,v_last,now(),now())
  on conflict(slug) do update set topic_slug=excluded.topic_slug,name=excluded.name,level=excluded.level,
    triggers=excluded.triggers,reason=excluded.reason,metadata=excluded.metadata,
    risk_score=excluded.risk_score,data_quality='sufficient',evidence_count=excluded.evidence_count,
    last_observed_at=excluded.last_observed_at,last_calculated_at=now(),updated_at=now();

  insert into public.situasi_risk_profiles(topic_slug,active_regions,warning_count,new_actors,
    negative_sentiment,spread_potential,growing_regions,driving_narrative,factors,dimensions,
    warnings,risk_details,unusual_activity,risk_score,data_quality,evidence_count,last_observed_at,updated_at)
  values(p_topic_slug,v_regions,case when v_score>=55 then 1 else 0 end,v_actors::text,
    round(v_negative,1)::text||'%',v_level,coalesce(v_regions_label,v_regions::text||' wilayah'),v_narrative,
    jsonb_build_array(
      jsonb_build_object('factor','Pertumbuhan observasi','condition',round(v_growth,1)::text||'%','change',round(v_growth,1)::text||'%'),
      jsonb_build_object('factor','Aktor teramati','condition',v_actors::text,'change',v_actors::text),
      jsonb_build_object('factor','Cakupan wilayah','condition',v_regions::text,'change',v_regions::text),
      jsonb_build_object('factor','Sentimen negatif','condition',round(v_negative,1)::text||'%','change',round(v_negative,1)::text||'%')
    ),
    jsonb_build_array(
      jsonb_build_object('name','Pertumbuhan volume','impact',case when v_growth>=50 then 'Tinggi' when v_growth>=25 then 'Sedang' else 'Rendah' end,'momentum',round(v_growth,1)::text||'%'),
      jsonb_build_object('name','Aktor teramati','impact',case when v_actors>=10 then 'Tinggi' when v_actors>=5 then 'Sedang' else 'Rendah' end,'momentum',v_actors::text),
      jsonb_build_object('name','Cakupan wilayah','impact',case when v_regions>=4 then 'Tinggi' when v_regions>=2 then 'Sedang' else 'Rendah' end,'momentum',v_regions::text),
      jsonb_build_object('name','Sentimen negatif','impact',case when v_negative>=60 then 'Tinggi' when v_negative>=40 then 'Sedang' else 'Rendah' end,'momentum',round(v_negative,1)::text||'%')
    ),
    case when v_score>=55 then jsonb_build_array(jsonb_build_object('level',v_level,'title','Early warning berdasarkan observasi','meta',v_recent||' observasi / 7 hari')) else '[]' end,
    jsonb_build_array(jsonb_build_object('indicator','Observasi aktual 7 hari','level',v_level,'volume',v_recent::text,'growth',round(v_growth,1)::text||'%','actors',v_actors::text,'region',coalesce(v_regions_label,v_regions::text||' wilayah'),'status',case when v_score>=55 then 'Meningkat' else 'Dipantau' end)),
    'Skor: pertumbuhan 35%, aktor 20%, cakupan wilayah 20%, sentimen negatif 25%.',
    v_score,'sufficient',v_recent,v_last,now())
  on conflict(topic_slug) do update set active_regions=excluded.active_regions,
    warning_count=excluded.warning_count,new_actors=excluded.new_actors,
    negative_sentiment=excluded.negative_sentiment,spread_potential=excluded.spread_potential,
    growing_regions=excluded.growing_regions,factors=excluded.factors,dimensions=excluded.dimensions,
    warnings=excluded.warnings,risk_details=excluded.risk_details,unusual_activity=excluded.unusual_activity,
    risk_score=excluded.risk_score,data_quality='sufficient',evidence_count=excluded.evidence_count,
    last_observed_at=excluded.last_observed_at,updated_at=now();

  if v_previous_level is distinct from v_level then
    insert into public.situasi_ews_history(ews_slug,event_at,event,status,actor,notes)
    values(p_topic_slug,now(),
      case when v_previous_level is null then 'Early warning dibuat oleh mesin deteksi'
           else 'Level risiko berubah dari '||v_previous_level||' menjadi '||v_level end,
      'Baru','Mesin EWS',format('Skor %s/100 dari %s observasi aktual dalam 7 hari.',v_score,v_recent));
  end if;
end $function$

revoke all on function public.refresh_situasi_ews_for_topic(text) from public, anon, authenticated;
revoke all on function public.handle_situasi_observation_ews() from public, anon, authenticated;
revoke all on function public.clear_stale_situasi_finding_risk() from public, anon, authenticated;
revoke all on function public.ingest_situasi_rss_observation(text,text,text,text,timestamptz,text,jsonb) from public, anon, authenticated;
grant execute on function public.ingest_situasi_rss_observation(text,text,text,text,timestamptz,text,jsonb) to service_role;
revoke all on function public.ingest_situasi_apify_observation(text,text,text,text,text,timestamptz,text,text,jsonb) from public, anon, authenticated;
grant execute on function public.ingest_situasi_apify_observation(text,text,text,text,text,timestamptz,text,text,jsonb) to service_role;
-- Triggers verified against production trigger catalog and checked-in migration source.
create trigger situasi_findings_clear_stale_risk
before insert or update of data_quality on public.situasi_system_findings
for each row execute function public.clear_stale_situasi_finding_risk();

create trigger situasi_observations_refresh_ews
after insert or update of topic_slug, observed_at, actor, sentiment, region or delete
on public.situasi_observations
for each row execute function public.handle_situasi_observation_ews();
-- Six tables currently in the Supabase Realtime publication.
do $$
declare t text;
begin
 foreach t in array array['situasi_apify_ingestion_runs','situasi_apify_items','situasi_ews','situasi_ews_history','situasi_risk_profiles','situasi_system_findings'] loop
  if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename=t) then
   execute format('alter publication supabase_realtime add table public.%I',t);
  end if;
 end loop;
end $$;
