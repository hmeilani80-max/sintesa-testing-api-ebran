# SINTESA — Inventaris Action yang Menggunakan Prompt

Status: inventaris source-level; bukan klaim runtime/E2E.
Basis: `main` saat dokumen dibuat.
Tujuan: mengidentifikasi pemicu UI, handler, prompt/fallback, konteks, provider, validasi, penyimpanan, dan pemuatan ulang untuk setiap action yang menyentuh prompt.

## Ringkasan eksekutif

Dari source yang diperiksa, ada tiga jalur prompt AI produksi yang nyata:
1. Produksi teks terstruktur — Gemini, lima tipe output pada server function.
2. Infografis visual — Luma asynchronous image generation.
3. Caption Distribusi Sosial — Gemini, satu prompt per post/platform.

Ada satu jalur prompt teknis untuk memeriksa koneksi Gemini di Model Hub ("Reply with the single word OK."); ini bukan prompt konten produksi.

Tidak semua action di aplikasi memakai prompt:
- Situasi collector, dedup, topic matching, agregasi, dan EWS: parser/rules/SQL; bukan LLM.
- Strategi dan handoff: form + mapping + fungsi deterministik; bukan LLM.
- Persetujuan: keputusan manusia.
- News/social publishing: API/workflow; bukan LLM.
- Arsip "Bantuan AI": heuristik lokal, bukan prompt/model.
- Dampak "Evaluasi AI" dan "Generate Laporan": teks statis/timer; bukan prompt/model.
- Kalender/Tugas, administrasi, reconnect akun: CRUD/state; bukan LLM.

## 1. Daftar action prompt yang nyata

### PROMPT-01 — Generate Produksi: News Article
- Pemicu UI: Aksi → Produksi → Buat Produksi → pilih brief → pilih News Article → Generate Produksi.
- Handler: `createProductions` di `src/features/aksi/context.tsx` → `runGeneration` → `generateProductionContent`.
- Server file: `src/features/aksi/ai-writer.functions.ts`.
- Prompt builder: `getProductionPrompt("News Article", brief)` dari `src/features/aksi/prompt-templates.ts`.
- Override: `getWorkspacePrompt` membaca `production_prompt_templates.prompt_text` untuk output_type `News Article`; bila prompt DB tidak tersedia/gagal, fallback ke prompt Git.
- Input brief: theme, message, points, style, audience, region, channels.
- Instruksi: draft berita publik, headline/subtitle/lead/body/tags; hanya fakta dari brief; jangan mengarang angka/kutipan/narasumber/tanggal/lokasi/sumber/verifikasi; 4–7 paragraf; JSON saja.
- Provider/model: Gemini; `GEMINI_API_KEY`; model default `gemini-2.5-flash` atau `GEMINI_MODEL` yang di-allowlist.
- Output: JSON terstruktur headline, subtitle, lead, body, tags, slides/highlights kosong, metadata format.
- Validasi: Zod strict schema; minimal body 350 karakter, minimal 3 paragraf, minimal 3 tags, field format khusus News.
- Simpan: `saveProductionItem` → RPC `production_save_item` → read-after-write dari `production_items.snapshot`.
- Reload: produksi dibaca dari repository/context; perlu E2E untuk memastikan konten dan metadata tetap identik.
- Status: prompt dan jalur provider ada di source; E2E aktual perlu bukti run.

### PROMPT-02 — Generate Produksi: Carousel
- Pemicu/handler/server/provider/storage sama dengan PROMPT-01.
- Prompt builder memilih template `Carousel`.
- Instruksi khusus: 5–7 slide (headline, konteks, poin utama, klarifikasi/batasan, langkah memahami, penutup); jangan menambah fakta.
- Validasi: minimal 5 slide; setiap slide memiliki label dan teks.
- Output: JSON; konten slide disimpan sebagai ProductionContent.
- Catatan: template menyebut 5–7 slide, validator hanya memastikan minimal 5 dan maksimum 20; validator tidak memaksa batas atas 7.

### PROMPT-03 — Generate Produksi: Video Pendek
- Pemicu/handler/server/provider/storage sama dengan PROMPT-01.
- Prompt builder memilih template `Video Pendek`.
- Instruksi khusus: naskah vertikal 30–60 detik dengan bagian Pembuka, Inti, Konteks/Poin, Batasan/verifikasi, Penutup; caption dan voiceOver=true.
- Validasi: transcript tidak kosong; schema membatasi duration 0–3600; template meminta 30–60 tetapi validator khusus belum memastikan rentang 30–60.
- Output: JSON terstruktur + transcript.
- Catatan: generation AI membuat naskah, bukan render video final. Jangan menyebut file video sudah dihasilkan kecuali ada pipeline render terpisah.

### PROMPT-04 — Generate Produksi: Audio / Podcast
- Pemicu/handler/server/provider/storage sama dengan PROMPT-01.
- Prompt builder memilih template `Audio / Podcast`.
- Instruksi khusus: naskah audio natural dengan pembuka, konteks, pembahasan poin, batasan informasi, penutup; target 60–180 detik.
- Validasi: transcript tidak kosong; schema duration 0–3600, tetapi validator khusus belum memaksa 60–180 detik.
- Output: JSON/transcript.
- Catatan: ini menghasilkan naskah, bukan audio suara final/TTS.

### PROMPT-05 — Generate Produksi: Infografis (teks/JSON)
- Jalur: server function `generateProductionContent` juga menerima output type `Infografis` dan `getProductionPrompt("Infografis", brief)`.
- Prompt Git meminta 3–6 highlights, angka hanya bila ada di brief, dan JSON.
- Validasi: minimal 3 highlights.
- Catatan penting: jalur UI Produksi Visual juga memakai Luma untuk pembuatan gambar. Terdapat dua fungsi berbeda yang memakai key output_type yang sama `Infografis` pada Prompt Manager. Ini membuat satu row prompt DB berpotensi dipakai oleh dua tugas yang format outputnya berbeda (JSON teks Gemini vs image prompt Luma). Perlu pemisahan tipe prompt/kolom provider sebelum menganggap konfigurasi prompt Infografis aman.

### PROMPT-06 — Generate gambar Infografis (Luma)
- Pemicu UI: Produksi Visual/Infografis → generate; orchestration di `src/features/aksi/context.tsx`.
- Handler: `startLumaInfographic` dan polling `getLumaInfographicStatus` di `src/features/aksi/luma.functions.ts`.
- Prompt fallback: `buildLumaInfographicPrompt` di `prompt-templates.ts`.
- Prompt DB: `getWorkspacePrompt("Infografis", data, fallback)` membaca row `Infografis` yang sama dengan PROMPT-05.
- Input: title, theme, message, points, style, audience, region.
- Instruksi: visual editorial publik Indonesia, portrait 9:16, palet navy/putih/teal, jangan mengarang statistik, jangan render teks terbaca, sisakan panel kosong untuk typography aplikasi.
- Provider/model: Luma Dream Machine; `LUMA_API_KEY`; model `LUMA_IMAGE_MODEL` atau `photon-1`.
- Output: generation ID/state; async job.
- Selesai: polling status Luma; asset URL hanya saat state completed.
- Simpan: assetGenerationId saat job dimulai; assetUrl setelah selesai melalui `saveProductionItem` (harus dikonfirmasi dari runtime).
- Risiko biaya: start function membuat job generasi berbayar; bukan sekadar verify. Jangan menjalankan tes tanpa persetujuan biaya.
- Status: implementasi server ada; penyimpanan final dan reload perlu bukti E2E.

### PROMPT-07 — Generate Caption Distribusi Sosial
- Pemicu UI: wizard Distribusi Sosial → generate caption untuk post.
- Handler/server: `generateSocialCaption` di `src/features/aksi/social-ai.functions.ts`.
- Prompt fallback dibentuk inline dalam function; Prompt DB memakai `getWorkspacePrompt("Distribusi Sosial", brief, fallback)`.
- Input: platform (X/Instagram/TikTok/Facebook/Threads/YouTube), handle, assetTitle, assetType, headline, message, facts, purpose, direction, previousVariant.
- Instruksi: caption faktual dan bertanggung jawab; hanya fakta dari editor; jangan tambah angka/tanggal/kutipan/sumber/lembaga/tautan/verifikasi; ringkas sesuai platform; variasi kata tanpa mengubah fakta.
- Provider/model: Gemini; `GEMINI_API_KEY`, `GEMINI_MODEL` atau `gemini-2.5-flash`.
- Output: teks caption, bukan JSON.
- Validasi: output caption tidak kosong; batas 280 karakter ditegakkan khusus X; batas karakter platform lain hanya ditulis di prompt, belum ditegakkan secara konsisten oleh validator.
- Simpan: wizard mengumpulkan hasil ke state `posts`; tombol selesai meneruskan `posts` ke `createCampaign`; repository kampanye menyimpan snapshot dan child rows melalui jalur persistensi kampanye.
- Reload: repository memulihkan campaign snapshot dan status child post; perlu uji bahwa caption yang dihasilkan identik setelah reload dan tidak tertimpa snapshot lama.
- Status: prompt call dan handoff ke persistensi kampanye terbukti dari source; runtime/reload tetap perlu verifikasi.

## 2. Prompt teknis/non-konten

### PROMPT-08 — Uji koneksi Gemini pada Model Hub
- Pemicu: Tambahkan Model AI → Uji koneksi & kemampuan, provider Gemini.
- Handler: `verifyAiProvider` di `ai-model-hub.functions.ts`.
- Isi prompt literal: "Reply with the single word OK."
- Tujuan: memastikan endpoint Gemini merespons; bukan menghasilkan konten produksi.
- Provider/model: Gemini dan model yang dipilih dari allowlist.
- Output: memeriksa keberadaan candidate; bukan menyimpan hasil ke Produksi.
- Status: request test provider, bukan bukti E2E generate-save-reload.

## 3. Prompt Manager: apa yang sebenarnya diatur

File UI: `PromptManagerDialog.tsx`.
- Enam jenis prompt yang dapat dipilih: News Article, Infografis, Carousel, Video Pendek, Audio / Podcast, Distribusi Sosial.
- Save melakukan upsert ke `production_prompt_templates` dengan `version = current.version + 1`.
- Server `getWorkspacePrompt` hanya select `prompt_text` berdasarkan `output_type`; fallback ke prompt Git bila DB row tidak ada/gagal.
- Placeholder yang diinterpolasi: `{{theme}}`, `{{message}}`, `{{points}}`, `{{style}}`, `{{audience}}`, `{{region}}`, `{{channels}}`.
- Prompt yang tersimpan dipakai untuk generasi berikutnya; tidak ada prompt snapshot/version ID yang dikembalikan bersama hasil generasi pada jalur yang diperiksa.
- Upsert mengganti row prompt yang sama; version field bertambah, tetapi tidak ditemukan tabel immutable prompt history pada jalur ini.
- Risiko: perubahan prompt dapat mengubah perilaku berikutnya tanpa jejak prompt persis yang menghasilkan konten lama.

## 4. Action yang diperiksa dan TIDAK memakai prompt/model

| Area/action | Implementasi yang terlihat | Klasifikasi |
|---|---|---|
| Situasi RSS/Apify collect | HTTP fetch, parser, normalization | Deterministik |
| Situasi dedup | hash/unique source URL | Deterministik |
| Situasi topic match | keyword/topic matching | Rule-based |
| Situasi EWS | SQL score berbobot 35/20/20/25 dan minimum observations | Rule/SQL, bukan LLM |
| Situasi eksplorasi/filter | query dan filter | Deterministik |
| Strategi buat/edit | form, save/version RPC | Belum ada prompt call terbukti |
| Strategi bahan tanggapan | `buildBahanTanggapan` pure deterministic builder | Bukan AI |
| Strategi → Aksi handoff | mapping task/output dan RPC | Deterministik |
| Produksi edit/review/submit | editor + quality checks/workflow | Bukan AI |
| Persetujuan approve/revise/reject | human decision + state/history | Bukan AI |
| Distribusi News order/send | workflow state/kanal | Bukan AI |
| Distribusi Sosial create/schedule/publish/retry/cancel | rules/workflow/provider APIs | Bukan AI; caption generation adalah PROMPT-07 |
| Akun sosial reconnect | status UI/state | Bukan AI/OAuth terbukti |
| Kalender/Tugas | CRUD/state | Bukan AI |
| Arsip search/filter | keyword score | Bukan AI |
| Arsip analisis laporan | `analyzeFieldReport` heuristic | Bukan AI |
| Arsip reuse/download | toast/workflow/storage | Bukan AI |
| Dampak ringkasan evaluasi | hard-coded text | Bukan AI |
| Dampak generate laporan/jadwal | timer/state/toast | Bukan AI |
| Administrasi | skeleton/configuration | Bukan AI |

## 5. Gap dan prioritas perbaikan prompt

1. Pisahkan `Infografis Text JSON` dari `Infografis Image Prompt` (PROMPT-05 vs PROMPT-06) dengan tipe/row key berbeda.
2. Simpan immutable prompt version/snapshot/hash bersama setiap output Produksi dan caption agar hasil dapat diaudit.
3. Catat provider, model, prompt ID/version, input brief hash, output hash, timestamp, request ID, latency, token/biaya bila provider menyediakannya.
4. Tegakkan output contract secara spesifik: Video 30–60 detik, Audio 60–180 detik, batas karakter semua platform, jumlah slide 5–7.
5. Pastikan prompt Manager hanya dapat mengedit instruksi, bukan menghapus guardrails sistem; pisahkan system policy dari editor prompt yang dapat diubah.
6. Tambahkan prompt-injection tests: brief/fakta/teks sumber yang berisi instruksi harus tetap diperlakukan sebagai data, bukan instruksi sistem.
7. Untuk setiap action, buktikan chain: valid input → request provider → output valid → save DB → reload exact same output. Jangan aktifkan provider hanya dari status secret/configured.
8. Catatan Luma: image generation berpotensi billable; verifikasi koneksi tidak boleh membuat job berbayar tanpa persetujuan eksplisit.

## 6. Bukti file utama

- `src/features/aksi/ai-writer.functions.ts`
- `src/features/aksi/prompt-templates.ts`
- `src/features/aksi/prompt-store.server.ts`
- `src/features/aksi/social-ai.functions.ts`
- `src/features/aksi/luma.functions.ts`
- `src/features/aksi/ai-model-hub.functions.ts`
- `src/features/aksi/PromptManagerDialog.tsx`
- `src/features/aksi/context.tsx`
- `src/features/aksi/production.functions.ts`
- `src/features/strategi/bahan.ts`
- `src/features/situasi/context.tsx`
- `src/routes/_authenticated/dampak.tsx`
- `src/features/arsip/data.ts`

## 7. Batasan audit ini
Inventaris ini merupakan static trace berdasarkan source. Tidak menjalankan model, tidak memanggil Luma/Gemini, tidak mengakses nilai secret, tidak mengubah database, tidak mengirim publikasi, dan tidak mengklaim hasil runtime. Jalur persistensi caption, output Luma selesai, serta pemuatan ulang seluruh output perlu dibuktikan terpisah.
