-- OPT-IN BACKFILL ONLY — NOT PART OF CLEAN-INSTALL SCHEMA.
-- Historical data migration statements extracted from Drizzle 0006 and 0007.
-- Run only after a separately approved source-data preservation and idempotency review.

-- Strategi backfill from app_state (Drizzle 0006).
-- Backfill existing strategies from app_state without deleting or modifying the source JSON.
INSERT INTO public.strategi_strategies
  (slug, title, source, situation_slug, situation_name, status, objective, context, audience, region, platforms, approach, metadata, created_at, updated_at)
SELECT
  item->>'slug',
  item->>'title',
  item->>'source',
  NULLIF(item->>'situationSlug', ''),
  NULLIF(item->>'situationName', ''),
  CASE
    WHEN item->>'status' IN ('Draf', 'Dalam Penyusunan', 'Siap Dilaksanakan', 'Diteruskan ke Aksi', 'Arsip')
      THEN item->>'status'
    ELSE 'Dalam Penyusunan'
  END,
  COALESCE(item->>'objective', ''),
  NULLIF(item->>'context', ''),
  NULLIF(item->>'audience', ''),
  NULLIF(item->>'region', ''),
  COALESCE(item->'platforms', '[]'::jsonb),
  NULLIF(item->>'approach', ''),
  item,
  now(),
  now()
FROM public.app_state a
CROSS JOIN LATERAL jsonb_array_elements(COALESCE(a.data->'strategies', '[]'::jsonb)) AS item
WHERE a.key = 'strategi'
  AND item ? 'slug'
  AND item ? 'title'
ON CONFLICT (slug) DO NOTHING;

-- Initial immutable version snapshot for each migrated strategy.
INSERT INTO public.strategi_strategy_versions (strategy_id, version_number, snapshot, change_note)
SELECT id, 1, metadata, 'Baseline awal dari app_state.strategi; snapshot sumber dipertahankan.'
FROM public.strategi_strategies
ON CONFLICT (strategy_id, version_number) DO NOTHING;

-- Produksi backfill from app_state (Drizzle 0007).
-- Import the complete current frontend snapshot from app_state without modifying its source JSON.
INSERT INTO public.production_items (
  id, title, output_type, output_family, destinations, source, strategy_slug, strategy_title,
  situation_slug, situation_name, production_status, approval_status, active_version, variant,
  brief, content, review_note, submitted_by, submitted_at, submitted_day, snapshot, updated_at
)
SELECT
  item->>'id',
  coalesce(item->>'title', ''),
  coalesce(item->>'type', ''),
  coalesce(item->>'family', ''),
  coalesce(item->'dest', '[]'::jsonb),
  coalesce(item->>'source', 'Manual'),
  item->>'strategySlug',
  item->>'strategyTitle',
  item->>'situationSlug',
  item->>'situationName',
  coalesce(item->>'status', 'Draft'),
  item->>'approval',
  greatest(coalesce((item->>'version')::integer, 0), 0),
  greatest(coalesce((item->>'variant')::integer, 0), 0),
  coalesce(item->'brief', '{}'::jsonb),
  coalesce(item->'content', '{}'::jsonb),
  item->>'reviewNote',
  item->>'submittedBy',
  item->>'submittedAt',
  item->>'submittedDay',
  item,
  now()
FROM public.app_state s
CROSS JOIN LATERAL jsonb_array_elements(coalesce(s.data->'productions', '[]'::jsonb)) AS item
WHERE s.key = 'aksi'
  AND nullif(item->>'id', '') IS NOT NULL
ON CONFLICT (id) DO NOTHING;

-- Create a baseline version per imported item; original history is retained in snapshot JSON.
INSERT INTO public.production_item_versions (production_id, version_number, snapshot, change_label, created_by)
SELECT id, active_version, snapshot, 'Imported Snapshot', submitted_by
FROM public.production_items
WHERE active_version > 0
ON CONFLICT (production_id, version_number) DO NOTHING;

-- Import each approval decision as an append-only event, preserving source timestamps and notes.
INSERT INTO public.production_approval_events (
  production_id, version_number, decision, actor, note, occurred_at, event_key
)
SELECT
  p.id,
  nullif(event->>'version', '')::integer,
  event->>'decision',
  coalesce(event->>'actor', 'Tidak diketahui'),
  event->>'note',
  event->>'at',
  p.id || ':' || ordinality::text || ':' || md5(event::text)
FROM public.production_items p
CROSS JOIN LATERAL jsonb_array_elements(coalesce(p.snapshot->'approvals', '[]'::jsonb))
  WITH ORDINALITY AS events(event, ordinality)
WHERE event->>'decision' IN ('Diajukan', 'Diajukan Kembali', 'Disetujui', 'Perlu Revisi', 'Ditolak', 'Tidak Berlaku')
ON CONFLICT (event_key) DO NOTHING;