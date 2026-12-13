-- DEMO SEED ONLY — NOT PART OF CLEAN-INSTALL SCHEMA.
-- Historical illustrative records from Drizzle 0003 and 0004.
-- Do not run in production or in the clean-install CI database.
-- Retained only for provenance/audit; these are not operational observations.

INSERT INTO public.situasi_system_findings
  (slug, name, risk, status, volume, actor_count, narrative_count, since_label, description, platforms, region_scope, keywords, detected_reason, triggers, growth, regions_growing, dominant_narrative, warning_status, metadata)
VALUES
  ('demonstrasi-nasional', 'Demonstrasi Nasional', 'Tinggi', 'Aktif', 186420, 31870, 18, '5 Okt 2026, 09:40', 'Peningkatan percakapan dan mobilisasi terkait demonstrasi di sejumlah wilayah.', ARRAY['X','TikTok','Threads','News'], '6 wilayah meningkat', ARRAY['demonstrasi','aksi nasional','mobilisasi'], 'Lonjakan volume dan perluasan wilayah', ARRAY['Lonjakan volume +63%','Perluasan ke 6 wilayah','428 aktor baru dalam 24 jam'], '+63%', '6 wilayah meningkat', 'Aksi meluas ke sejumlah kota', 'Early warning aktif', '{"source":"Temuan Sistem"}'::jsonb),
  ('dugaan-serangan-siber', 'Dugaan Serangan Siber', 'Tinggi', 'Aktif', 94720, 18240, 11, '6 Okt 2026, 13:15', 'Pertumbuhan narasi tidak terverifikasi terkait dugaan kebocoran data.', ARRAY['X','TikTok','News'], 'Nasional', ARRAY['serangan siber','kebocoran data'], 'Pertumbuhan narasi tidak terverifikasi', ARRAY['Volume meningkat +48%','Penyebaran berskala nasional','214 aktor baru dalam 24 jam'], '+48%', 'Skala nasional', 'Dugaan kebocoran data', 'Early warning aktif', '{"source":"Temuan Sistem"}'::jsonb),
  ('gangguan-layanan-publik', 'Gangguan Layanan Publik', 'Sedang', 'Aktif', 58340, 10210, 8, '6 Okt 2026, 16:20', 'Peningkatan laporan gangguan layanan di beberapa kanal publik.', ARRAY['X','Instagram','News'], 'Jawa Barat', ARRAY['layanan publik','gangguan'], 'Perubahan pola laporan lintas kanal', ARRAY['Volume meningkat +21%','Tiga layanan disebut berulang','Aktivitas terkonsentrasi di Jawa Barat'], '+21%', '3 wilayah meningkat', 'Layanan belum kembali normal', 'Dalam pemantauan', '{"source":"Temuan Sistem"}'::jsonb),
  ('informasi-bencana', 'Informasi Tidak Terverifikasi terkait Bencana', 'Sedang', 'Baru', 41820, 7940, 6, '7 Okt 2026, 07:10', 'Informasi belum terverifikasi menyebar setelah kejadian bencana regional.', ARRAY['Facebook','TikTok','WhatsApp'], 'Sulawesi Selatan', ARRAY['bencana','informasi darurat'], 'Lonjakan konten dengan sumber tidak jelas', ARRAY['Volume meningkat +18%','Dua narasi baru dalam 6 jam','Sumber primer belum ditemukan'], '+18%', '2 wilayah meningkat', 'Informasi darurat belum terverifikasi', 'Perlu verifikasi', '{"source":"Temuan Sistem"}'::jsonb)
ON CONFLICT (slug) DO UPDATE SET
  name=EXCLUDED.name, risk=EXCLUDED.risk, status=EXCLUDED.status, volume=EXCLUDED.volume,
  actor_count=EXCLUDED.actor_count, narrative_count=EXCLUDED.narrative_count,
  since_label=EXCLUDED.since_label, description=EXCLUDED.description, platforms=EXCLUDED.platforms,
  region_scope=EXCLUDED.region_scope, keywords=EXCLUDED.keywords, detected_reason=EXCLUDED.detected_reason,
  triggers=EXCLUDED.triggers, growth=EXCLUDED.growth, regions_growing=EXCLUDED.regions_growing,
  dominant_narrative=EXCLUDED.dominant_narrative, warning_status=EXCLUDED.warning_status,
  metadata=EXCLUDED.metadata, updated_at=now();
 
-- Additional illustrative risk-profile and EWS rows from Drizzle 0004.
insert into public.situasi_risk_profiles(topic_slug,active_regions,warning_count,new_actors,negative_sentiment,spread_potential,growing_regions,driving_narrative,factors,dimensions,warnings,risk_details,unusual_activity)
values ('demonstrasi-nasional',6,7,'+428 / 24 jam','46%','Tinggi','Bandung, Surabaya','Aksi meluas ke sejumlah kota',
'[{"factor":"Kecepatan Penyebaran","condition":"Tinggi","change":"+42%"},{"factor":"Pertumbuhan Volume","condition":"Tinggi","change":"+63%"},{"factor":"Aktor Baru","condition":"Meningkat","change":"+428 / 24 jam"},{"factor":"Sentimen Negatif","condition":"Tinggi","change":"46%"}]'::jsonb,
'[{"name":"Aksi meluas","impact":"Tinggi","momentum":"+72%"},{"name":"Kericuhan","impact":"Tinggi","momentum":"+31%"},{"name":"Kondisi ekonomi","impact":"Sedang","momentum":"+44%"},{"name":"Aksi damai","impact":"Rendah","momentum":"+17%"}]'::jsonb,
'[{"level":"TINGGI","title":"Lonjakan percakapan di Bandung","meta":"+86% dalam 3 jam"},{"level":"TINGGI","title":"Narasi aksi meluas menyebar","meta":"Ke 3 platform tambahan"},{"level":"SEDANG","title":"Peningkatan akun baru dalam Cluster A","meta":"42 menit lalu"}]'::jsonb,
'[{"indicator":"Aksi meluas ke sejumlah kota","level":"Tinggi","volume":"38420","growth":"+72%","actors":"8240","region":"Jakarta, Bandung","status":"Meningkat"},{"indicator":"Informasi tidak terverifikasi terkait kericuhan","level":"Tinggi","volume":"12780","growth":"+31%","actors":"2870","region":"Jakarta","status":"Meningkat"}]'::jsonb,
'37 akun menunjukkan waktu unggah yang berdekatan dan menggunakan narasi serupa dalam periode dua jam.')
on conflict (topic_slug) do nothing;

insert into public.situasi_ews(slug,topic_slug,name,level,first_detected_at,triggers,handling_status,pic,reason,metadata)
values ('demonstrasi-nasional','demonstrasi-nasional','Demonstrasi Nasional','Tinggi','2026-10-03 08:00+07',
array['Lonjakan volume +63%','Meluasnya wilayah percakapan ke 6 wilayah'],'Dalam Pemantauan','Analis Siaga 1',
'Lonjakan volume dan meluasnya wilayah percakapan',jsonb_build_object('source','frontend_demo_seed'))
on conflict (slug) do nothing;