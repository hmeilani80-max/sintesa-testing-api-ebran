# SINTESA — Matriks Kebutuhan AI per Aksi

Status: **Matriks final berdasarkan implementasi yang dapat dibuktikan pada source dan katalog database produksi, bukan backlog provider baru.**  
Basis source: branch `main` pada commit `1e6cab578450f82f411ad41beddaf0365cc9ae72`.  
Database: Supabase `kaafosgeoxcqeidtzblq`, pemeriksaan katalog read-only.

## Prinsip keputusan
- AI hanya digunakan bila tugas membutuhkan generasi atau interpretasi konten yang tidak deterministik.
- CRUD, validasi, deduplikasi, workflow, approval, pemetaan, pengiriman, agregasi dan perhitungan skor harus deterministik.
- Human approval tetap wajib untuk keputusan editorial, risiko publik, dan publikasi.
- Status provider “configured/verified” bukan bukti adapter produksi end-to-end.
- Tidak ada provider atau prompt baru yang disetujui oleh matriks ini.

## Matriks

| Domain | Aksi | Kebutuhan AI | Implementasi yang terbukti sekarang | Keputusan |
|---|---|---|---|---|
| Situasi | Mengumpulkan berita/RSS/Apify | Tidak | HTTP fetch + parser + normalisasi | Deterministik |
| Situasi | Dedup item | Tidak | SHA-256 + unique `item_hash` / unique source URL | Deterministik |
| Situasi | Mencocokkan item ke kategori | Tidak untuk tahap awal | Substring keyword/topic matching | Rule-based; evaluasi precision/recall |
| Situasi | Ekstraksi lokasi kejadian | Belum boleh AI dulu | Field generik `location` berpotensi lokasi profil | Perbaiki schema/source provenance; pisahkan event vs profile location |
| Situasi | Klasifikasi sentimen | Opsional, belum terpasang | RSS diset `unclassified`; Apify tidak mengklasifikasikan | Kebutuhan bisa ada setelah data berkualitas dan label ground truth tersedia |
| Situasi | Analisis aktor/narasi/cluster | Opsional | Ada tabel model, pipeline populasi belum terbukti | Jangan menambah LLM sebelum kebutuhan, sumber, dan validasi terdefinisi |
| Situasi | Skor EWS | Tidak | SQL deterministic formula 35/20/20/25; min 5 observations/7 days | Rule/statistical score, bukan LLM; kalibrasi dan backtest terpisah |
| Situasi | Prediksi risiko | Belum ditetapkan | Tidak ditemukan model prediktif tervalidasi | Jangan sebut prediksi AI; tentukan target, horizon, baseline, backtest dulu |
| Strategi | Membuat strategi dari konteks | Opsional | Form, helper rules, no AI generation call | Human-led + template cukup untuk versi saat ini |
| Strategi | Edit/simpan/versioning | Tidak | RPC yang direncanakan deterministic; RPC belum terpasang di DB produksi | Database workflow first |
| Strategi → Aksi | Mapping task/output + handoff | Tidak | `strategy-task-mapping` dan handoff RPC | Deterministic; idempotency/provenance wajib |
| Produksi | Generate News/Carousel/Video/Audio text content | Ya | `generateProductionContent` → Gemini API | Gemini adalah adapter aktif yang terlihat; output validation Zod + save |
| Produksi | Generate Infografis | Ya | Luma async generation + polling status | Luma adapter aktif; asset hanya dianggap selesai setelah URL tersedia dan disimpan |
| Produksi | Edit, version, approval | Tidak | State/version/RPC database | Human/editorial workflow |
| Produksi | Quality checks | Tidak pada kode yang diperiksa | Rule checks / `canSubmit` | Deterministic; jangan mengirim teks ke model untuk keputusan kelayakan dasar |
| Persetujuan | Approve/revise/reject | Tidak | Human action + status/history | Wajib human-in-the-loop |
| Distribusi News | Membuat order/kanal/jadwal | Tidak | State workflow | Deterministic |
| Distribusi News | Kirim ke kanal media | Tidak | Handler hanya mengubah status; publisher API belum ditemukan | Integrasi pengiriman eksternal, bukan kebutuhan LLM |
| Distribusi News | Verifikasi URL tayang | Tidak | Validasi string sederhana | URL/domain verification deterministik diperlukan |
| Distribusi Sosial | Membuat paket posting/jadwal | Tidak | `buildPosts`, rekomendasi platform/time windows | Rule-based |
| Distribusi Sosial | Generate caption | Ya, opsional per permintaan | `generateSocialCaption` → Gemini | Gemini adapter aktif; editor harus review |
| Distribusi Sosial | Posting/retry/cancel | Tidak | Simulasi state; tidak ada API publisher | Publisher integration, bukan AI |
| Akun Sosial | OAuth/reconnect/status | Tidak | Status lokal `Ready`; OAuth belum ada | OAuth/API platform |
| Kalender Tugas | Buat/edit/PIC/catatan/status | Tidak | Derived tasks + React state | CRUD/workflow; perlu persistence |
| Arsip | Search/filter | Tidak | Keyword score di client | Full-text search/database index |
| Arsip | Analisis laporan lapangan | Tidak pada implementasi saat ini | Keyword heuristics | Rule-based; OCR/semantic extraction bisa dievaluasi terpisah setelah tabel tersedia |
| Arsip | Download/reference reuse | Tidak | Download simulasi; reuse perlu validasi end-to-end | Storage/action wiring |
| Dampak | KPI, tren, perbandingan, laporan | Tidak | Data constants/static samples | SQL/analytics; AI tidak menggantikan metric provenance |
| Administrasi | Users/roles/config/source | Tidak | Skeleton POC | RBAC/admin APIs |
| Model Hub | Verify credentials/capabilities | Tidak | API connectivity/model list probes | Connectivity check, bukan generasi |
| Model Hub | OpenAI/Anthropic/Grok output production | Belum didukung | Provider config ada, `capabilities: []`, tidak ada adapter output | Tidak boleh ditandai aktif |

## Pemetaan provider aktual

| Provider | Secret/config yang dibaca server | Kemampuan pada allowlist | Jalur produksi yang terhubung | Status |
|---|---|---|---|---|
| Gemini | `GEMINI_API_KEY`, `GEMINI_MODEL` | News Article, Carousel, Video Pendek, Audio/Podcast | `generateProductionContent`, `generateSocialCaption` | **Terhubung** pada jalur generasi teks/caption |
| Luma | `LUMA_API_KEY`, `LUMA_IMAGE_MODEL` | Infografis | `startLumaInfographic`, `getLumaInfographicStatus` | **Terhubung** untuk image generation |
| OpenAI | `OPENAI_API_KEY` | Tidak ada capability | Hanya probe `/v1/models` | **Belum adapter produksi** |
| Anthropic | `ANTHROPIC_API_KEY` | Tidak ada capability | Hanya probe `/v1/models` | **Belum adapter produksi** |
| Grok | `XAI_API_KEY` | Tidak ada capability | Hanya probe `/v1/models` | **Belum adapter produksi** |

## Batasan dan acceptance criteria AI

1. Provider disebut **aktif** hanya bila brief valid → generation berhasil → output tervalidasi → tersimpan di Supabase → reload menampilkan hasil yang sama.
2. Kegagalan provider tidak boleh menghasilkan konten dummy atau status Generated palsu.
3. Prompt harus memiliki versi, owner, output schema, batas token/biaya, timeout/retry, dan regression fixture sebelum diubah.
4. Konten berita/risiko wajib menyertakan provenance sumber dan peninjauan manusia.
5. Sentimen/klasifikasi harus diuji terhadap dataset berlabel; jangan gunakan persentase hasil model sebagai KPI tanpa confidence/coverage.
6. EWS rule score perlu backtest terhadap historis dan definisi outcome sebelum disebut predictive.
7. Model Hub tidak boleh menampilkan OpenAI/Anthropic/Grok sebagai “siap digunakan” sebelum adapter dan E2E proof tersedia.
8. Handoff, approval, publikasi, schedule, dedup, metric aggregation, dan task CRUD tidak memerlukan LLM.

## Urutan implementasi yang disarankan setelah audit diterima
1. Pulihkan kompatibilitas database untuk Strategi dan Arsip melalui jalur migration yang tervalidasi; jangan menerapkan baseline fresh-install ke produksi.
2. Tentukan satu model akses shared workspace vs per-user untuk Social Campaign.
3. Lengkapi provenance lokasi dan data quality Situasi; pastikan run/item/observation dapat dilacak.
4. Uji end-to-end Gemini/Luma sampai reload; catat prompt/version dan output.
5. Baru evaluasi kebutuhan sentimen/narasi AI dari data berlabel dan hasil backtest.
6. Tambahkan provider lain hanya jika ada kebutuhan output spesifik dan acceptance test penuh.



## Klarifikasi tambahan hasil inspeksi UI
- Ringkasan “Evaluasi AI” pada Dampak adalah teks hard-coded, bukan model response.
- “Bantuan AI (simulasi)” Arsip menggunakan heuristik lokal, bukan provider.
- Tombol “Generate Laporan Dampak” memakai timer dan state lokal; penjadwalan menampilkan toast simulasi. Keduanya bukan kebutuhan AI dan belum merupakan report engine.
- Tombol reuse Arsip hanya menampilkan toast, tidak melakukan handoff data ke Strategi/Produksi.
- Upload Arsip hanya menyimpan nama file dalam snapshot; file bytes belum disimpan ke object storage.
- Dengan demikian, label UI “AI” pada Arsip/Dampak tidak boleh dihitung sebagai penggunaan AI aktif atau dijadikan metrik penggunaan provider.
