# SINTESA — Inventaris Action-Level Aplikasi

Status: **audit tahap 1 — inventaris route dan penelusuran statis awal**  
Basis audit: `main` pada commit `1e6cab578450f82f411ad41beddaf0365cc9ae72`  
Metode: pembacaan source GitHub; tidak menjalankan aplikasi, tidak mengubah Supabase, tidak mengubah secrets, dan tidak melakukan deployment.

> Dokumen ini adalah baseline audit, bukan pernyataan bahwa seluruh alur telah lolos uji runtime. Status yang belum dibuktikan diberi label **Belum terverifikasi**.

## 1. Ringkasan cakupan

- Ditemukan **35 file route** di `src/routes/` pada tree commit basis.
- Route mencakup autentikasi, Beranda, Situasi, Strategi, Aksi, Arsip, Dampak, dan Administrasi.
- Ada **5 kelompok feature domain** utama: `aksi`, `arsip`, `dampak`, `situasi`, `strategi`.
- Backend server functions yang teridentifikasi pada pemeriksaan awal terutama berada di `src/features/aksi/*.functions.ts`.
- Edge Functions Supabase yang ditemukan: `situasi-apify-ingest` dan `situasi-rss-ingest`.
- Matriks AI final **belum disahkan**. Provider/prompt baru tidak boleh ditambahkan sebelum seluruh aksi dan dependensinya terverifikasi.

## 2. Daftar seluruh 35 route

| # | Route file | Area / fungsi yang tampak | Kategori aksi awal | Status bukti |
|---:|---|---|---|---|
| 1 | `src/routes/__root.tsx` | Root router/document shell | Layout | Belum verifikasi detail |
| 2 | `src/routes/auth.tsx` | Login/auth route | Autentikasi | Belum verifikasi alur penuh |
| 3 | `src/routes/_authenticated/route.tsx` | Guard autentikasi dan provider domain | Proteksi/layout | Source menunjukkan getUser + redirect |
| 4 | `src/routes/_authenticated/index.tsx` | Beranda/dashboard | Baca ringkasan lintas domain | Data dari hooks; filter periode perlu diuji |
| 5 | `src/routes/_authenticated/situasi.tsx` | Layout Situasi | Layout | Outlet |
| 6 | `src/routes/_authenticated/situasi.index.tsx` | Katalog temuan/topik pantauan | Buat topik, pantau temuan, filter | DB + provider; detail persist perlu uji |
| 7 | `src/routes/_authenticated/situasi.$slug.tsx` | Layout detail situasi | Layout | Outlet |
| 8 | `src/routes/_authenticated/situasi.$slug.index.tsx` | Ringkasan situasi | Filter, lihat metrik, detail observasi | Query tabel Situasi teridentifikasi |
| 9 | `src/routes/_authenticated/situasi.$slug.eksplorasi.tsx` | Eksplorasi aktor/narasi/tren/sentimen/pola | Filter, drill-down | Query tabel Situasi teridentifikasi |
| 10 | `src/routes/_authenticated/situasi.$slug.risiko-prediksi.tsx` | Risiko dan prediksi | Filter rentang/indikator, baca proyeksi | Membaca risk profile, trend, EWS history; validitas model belum terverifikasi |
| 11 | `src/routes/_authenticated/situasi.sumber-data.tsx` | Status ingest Apify dan item sumber | Refresh/baca run dan item | Query `situasi_apify_ingestion_runs`, `situasi_apify_items` |
| 12 | `src/routes/_authenticated/strategi.tsx` | Layout Strategi | Layout | Outlet |
| 13 | `src/routes/_authenticated/strategi.index.tsx` | Daftar dan pembuatan strategi | Buat strategi, buka detail | `useStrategies`, `addStrategy` |
| 14 | `src/routes/_authenticated/strategi.$slug.tsx` | Detail strategi | Edit, simpan, handoff ke Aksi (perlu rincian handler) | Repository RPC ditemukan; audit UI detail dilanjutkan |
| 15 | `src/routes/_authenticated/aksi.tsx` | Layout Aksi | Layout | Outlet |
| 16 | `src/routes/_authenticated/aksi.index.tsx` | Redirect indeks Aksi | Navigasi | Redirect ke kalender tugas |
| 17 | `src/routes/_authenticated/aksi.produksi.tsx` | Layout Produksi | Layout | Outlet |
| 18 | `src/routes/_authenticated/aksi.produksi.index.tsx` | Daftar/buat produksi | Brief, pilih output, verifikasi provider, generate, prompt manager | Server functions AI teridentifikasi; alur E2E perlu uji |
| 19 | `src/routes/_authenticated/aksi.produksi.$id.tsx` | Detail produksi | Edit/review, ajukan persetujuan | `useAksi`, quality checks, submit |
| 20 | `src/routes/_authenticated/aksi.persetujuan.tsx` | Layout persetujuan | Layout | Outlet |
| 21 | `src/routes/_authenticated/aksi.persetujuan.index.tsx` | Antrean persetujuan | Filter, buka item | Antrean dari `useAksi` |
| 22 | `src/routes/_authenticated/aksi.persetujuan.$kind.$id.tsx` | Detail keputusan | Setujui, minta revisi, tolak, catat alasan | `decide` pada context; persistensi perlu ditelusuri |
| 23 | `src/routes/_authenticated/aksi.distribusi-news.tsx` | Layout distribusi berita | Layout | Outlet |
| 24 | `src/routes/_authenticated/aksi.distribusi-news.index.tsx` | Daftar/order distribusi berita | Buat order, pilih kanal, jadwal rekomendasi | `createOrder`; kanal 1 nasional + 38 regional |
| 25 | `src/routes/_authenticated/aksi.distribusi-news.$id.tsx` | Detail order berita | Ajukan approval, kirim order, verifikasi kanal, minta revisi | `submitOrder`, `sendOrder`, `setChannel`; pengiriman eksternal belum terbukti |
| 26 | `src/routes/_authenticated/aksi.distribusi-sosial.tsx` | Layout distribusi sosial | Layout | Outlet |
| 27 | `src/routes/_authenticated/aksi.distribusi-sosial.index.tsx` | Daftar kampanye sosial | Filter, buka kampanye | `useAksi` |
| 28 | `src/routes/_authenticated/aksi.distribusi-sosial.baru.tsx` | Wizard kampanye sosial | Susun rencana/target/paket, generate caption, simpan/ajukan | AI caption server function; alur publikasi belum terverifikasi |
| 29 | `src/routes/_authenticated/aksi.distribusi-sosial.$id.tsx` | Detail kampanye | Edit post, ajukan, proses, retry, cancel | Tombol secara eksplisit menandai proses posting sebagai simulasi |
| 30 | `src/routes/_authenticated/aksi.kalender-tugas.tsx` | Kalender tugas | Filter, tambah tugas, buka/detail tugas, catatan/status | `TugasProvider` memakai state lokal turunan; persistensi lintas reload belum terbukti |
| 31 | `src/routes/_authenticated/arsip.tsx` | Pencarian dan arsip | Cari/filter, analisis laporan, unggah/tambah item | Repository Supabase untuk `arsip_items`; analisis yang bernama AI ternyata fungsi heuristik lokal |
| 32 | `src/routes/_authenticated/dampak.tsx` | Dashboard dampak | Filter/perbandingan/periode/laporan (perlu inspeksi penuh) | Data module berisi angka dan seri statis; sumber metrik belum terhubung |
| 33 | `src/routes/_authenticated/administrasi.tsx` | Layout Administrasi | Layout | Outlet |
| 34 | `src/routes/_authenticated/administrasi.index.tsx` | Kartu pengguna/akses/sumber/konfigurasi | Navigasi/konfigurasi | Komponen menyatakan **Skeleton POC** |
| 35 | `src/routes/_authenticated/administrasi.akun-sosial.tsx` | Pengelolaan akun sosial | Detail, ubah grup/label/peran, sambungkan ulang | Menggunakan `useAksi`; tombol sambung ulang mengubah status UI menjadi Ready, koneksi OAuth nyata belum terbukti |

## 3. Peta domain → backend / penyimpanan yang teridentifikasi

### 3.1 Autentikasi dan shell aplikasi
- `src/routes/_authenticated/route.tsx` memanggil Supabase Auth `getUser()`; pengguna tanpa sesi diarahkan ke `/auth`.
- Provider yang dipasang pada shell mencakup Situasi, Strategi, Aksi, Tugas, dan Arsip.
- **Belum terverifikasi:** kebijakan akses per peran, seluruh server function auth enforcement, dan pengujian refresh/session pada semua route.

### 3.2 Situasi
- `src/features/situasi/context.tsx`: membaca/menulis `situasi_topics`, `situasi_topic_monitoring`, `situasi_system_findings`, dan observasi.
- Route ringkasan/eksplorasi membaca tabel antara lain:
  - `situasi_trend_points`
  - `situasi_actors`
  - `situasi_narratives`
  - `situasi_region_metrics`
  - `situasi_sentiment_metrics`
  - `situasi_observations`
  - `situasi_manipulation_patterns`
  - `situasi_risk_profiles`
  - `situasi_ews` dan `situasi_ews_history`
- Sumber data membaca `situasi_apify_ingestion_runs` dan `situasi_apify_items`.
- Edge Functions: `supabase/functions/situasi-apify-ingest`, `supabase/functions/situasi-rss-ingest`.
- **Risiko data:** `src/features/situasi/data.ts` juga menyediakan banyak konstanta contoh/demonstrasi (temuan, topik, tren, aktor, narasi, wilayah, sentimen, records, EWS). Setiap metrik UI harus dipastikan berasal dari query produksi dan bukan fallback statis.
- **AI need awal:** analisis klasifikasi/narasi/risk bisa memerlukan AI atau model statistik, tetapi ingestion, filtering, dedup, agregasi, dan perhitungan metrik tidak otomatis membutuhkan LLM. Keputusan final menunggu trace pipeline dan kualitas data.

### 3.3 Strategi
- `src/features/strategi/context.tsx` menggunakan `loadStrategies`, `saveStrategy`, `saveStrategyHandoff`, `loadStrategyHandoffs`.
- `src/features/strategi/repository.ts` membaca `strategi_strategies`, `strategi_action_handoffs`; memanggil RPC:
  - `persist_strategi_strategy`
  - `persist_strategi_handoff`
- **Belum terverifikasi:** seluruh field detail strategi, version history, idempotency/rollback di runtime dan jalur kembali dari Aksi ke Strategi.

### 3.4 Aksi / Produksi / AI
- `src/features/aksi/context.tsx` menjadi orkestrator utama state produksi, kampanye sosial, order berita, akun, approval dan log.
- Data cloud utama menggunakan `useCloudState("aksi", ...)`; ada pembacaan relational `production_items`.
- Persistensi produksi: `production_save_item` melalui `src/features/aksi/production.functions.ts`.
- Kampanye sosial: `social_campaigns` dan RPC `persist_social_campaign_atomic`.
- AI Model Hub: `getAiProviderStatus`, `verifyAiProvider` pada `ai-model-hub.functions.ts`; provider yang tercantum: Gemini, Luma, OpenAI, Anthropic, Grok.
- Generate konten: `generateProductionContent` pada `ai-writer.functions.ts`; implementasi yang terlihat memanggil Gemini API.
- Caption sosial: `generateSocialCaption`; implementasi yang terlihat memanggil Gemini API.
- Infografis: `startLumaInfographic` dan `getLumaInfographicStatus`; memanggil Luma API.
- Prompt workspace: `production_prompt_templates` melalui `prompt-store.server.ts`, dengan fallback katalog `prompt-templates.ts`.
- **Temuan penting:** keberadaan provider pada Model Hub tidak membuktikan provider tersebut dipakai oleh jalur generasi. Berdasarkan source yang diperiksa, generasi teks dan caption langsung memakai Gemini; Luma untuk infografis. Rute pemilihan provider → generator perlu dibuktikan sebelum matriks AI menyebut provider sebagai aktif.
- **Belum terverifikasi:** persistensi hasil tiap tipe output, seluruh versi prompt, timeout/retry/cost limits, output validation, dan E2E reload.

### 3.5 Distribusi sosial dan akun
- Repository `social-campaigns.repository.ts` membaca `social_campaigns` dan memanggil `persist_social_campaign_atomic`.
- State akun dan kampanye juga dipegang context Aksi.
- Detail kampanye memiliki aksi retry/cancel/advance; UI menandai proses posting sebagai **simulasi**.
- Aksi “Sambungkan Ulang” pada akun sosial yang terlihat hanya mengubah status koneksi menjadi `Ready`; OAuth/token refresh/API platform belum ditemukan pada jalur tersebut.
- **Kesimpulan sementara:** manajemen workflow internal ada; publikasi ke platform eksternal belum terbukti.

### 3.6 Distribusi News
- Order dikelola melalui context Aksi.
- Ada daftar kanal nasional dan 38 provinsi.
- Detail memiliki aksi ajukan approval, kirim order, verifikasi kanal, minta revisi.
- **Belum terverifikasi:** endpoint/connector pengiriman nyata ke media/kanal. Jangan menyamakan status order `Dikirim` dengan publikasi eksternal yang terkonfirmasi.

### 3.7 Arsip
- `src/features/arsip/repository.ts` membaca dan upsert `arsip_items` setelah pemeriksaan pengguna terautentikasi.
- Search `score()`, `suggestForUpload()`, dan `analyzeFieldReport()` pada `data.ts` adalah fungsi heuristik/keyword lokal, bukan panggilan model AI pada source yang diperiksa.
- **AI need awal:** tidak perlu LLM untuk pencarian/filter dan heuristik sederhana; OCR, ekstraksi dokumen, klasifikasi semantik, ringkasan, atau verifikasi silang baru dipertimbangkan setelah kebutuhan dan data sumber dipetakan.

### 3.8 Dampak
- `src/features/dampak/data.ts` memuat konstanta ringkasan, metrik sosial/news, timeline, sample records, dan laporan terjadwal.
- Source yang diperiksa belum menunjukkan repository atau query Supabase untuk dashboard Dampak.
- **Status:** data dashboard tampak statis pada data module; seluruh angka dan tombol/aksi route harus diverifikasi sebelum dianggap data operasional.

### 3.9 Administrasi
- Halaman indeks menyebut keempat area sebagai **Skeleton POC**.
- Halaman akun sosial menggunakan mutasi state Aksi; belum ada bukti pengelolaan kredensial/OAuth nyata.
- **Status:** belum dapat dianggap sebagai modul administrasi akses atau koneksi akun yang operasional.

## 4. Inventaris aksi yang sudah tampak dari source

| ID | Area | Aksi pengguna | Input/validasi yang terlihat | Output/efek yang diharapkan | Dependency | AI |
|---|---|---|---|---|---|---|
| SIT-01 | Situasi katalog | Buat topik pantauan | Nama, deskripsi wajib; keyword opsional; platform dipilih | Topik tersimpan dan muncul pada daftar | SituationProvider, tabel topik/monitoring | Tidak |
| SIT-02 | Situasi katalog | Pantau temuan sistem | Pilih temuan | Temuan ditambahkan ke monitoring | `situasi_system_findings`, `situasi_topic_monitoring` | Tidak |
| SIT-03 | Situasi detail | Filter/drill-down observasi | Filter platform/waktu/indikator | Daftar/diagram berubah | tabel observasi, aktor, narasi, tren | Tidak |
| SIT-04 | Risiko | Pilih rentang/indikator | Filter UI | Grafik/label risiko berubah | risk profile, trend, EWS history | Tidak untuk filter; model risiko belum terverifikasi |
| SIT-05 | Sumber data | Refresh tampilan ingest | Trigger load | Run dan item terbaru ditampilkan | Apify ingestion tables | Tidak |
| STR-01 | Strategi | Buat strategi | Field strategi (detail perlu audit lanjutan) | Strategi tersimpan | `persist_strategi_strategy` | Opsional; belum ditetapkan |
| STR-02 | Strategi | Edit strategi | Patch field | Versi strategi tersimpan | RPC strategi | Opsional |
| STR-03 | Strategi → Aksi | Handoff task | Strategi dan daftar task | Handoff versi + daftar tugas | `persist_strategi_handoff`, Aksi | Tidak untuk transfer; AI opsional untuk bantu drafting |
| AKS-01 | Produksi | Verifikasi provider/model | Provider, family, output type, model | Hasil status verifikasi | server function + provider API | Tidak; tes koneksi |
| AKS-02 | Produksi | Generate konten | Brief + output type | Konten terstruktur | Gemini server function, prompt store | **Wajib** untuk jalur generasi saat ini |
| AKS-03 | Produksi | Generate infografis | Tema, pesan, fakta/format | Job dan asset image | Luma server function | **Wajib** untuk image generation |
| AKS-04 | Produksi | Edit/ajukan konten | Isi output, quality checks | Approval request | Aksi context + storage | Tidak |
| APR-01 | Persetujuan | Setujui | Ref item | Keputusan approval | `decide` Aksi context | Tidak |
| APR-02 | Persetujuan | Minta revisi/tolak | Catatan wajib untuk submit keputusan | Keputusan + alasan | Aksi context | Tidak |
| NEWS-01 | Distribusi News | Buat order | Konten, kanal, jadwal, catatan | Order distribusi | Aksi context | Tidak |
| NEWS-02 | Distribusi News | Ajukan approval/kirim | Status approval dan readiness | Perubahan status order | Aksi context | Tidak |
| NEWS-03 | Distribusi News | Verifikasi/minta revisi kanal | Kanal dan keputusan | Status kanal diperbarui | Aksi context | Tidak |
| SOC-01 | Distribusi Sosial | Buat kampanye | Tujuan, target, post, platform, timing | Kampanye tersimpan | `social_campaigns`, RPC | Opsional untuk caption |
| SOC-02 | Distribusi Sosial | Generate caption | Brief post dan platform | Caption sesuai batas platform | Gemini server function | **Wajib** bila pengguna meminta generasi |
| SOC-03 | Distribusi Sosial | Proses/retry/cancel | Kampanye dan status post | Perubahan status internal | Aksi context | Tidak; UI menyebut simulasi |
| TSK-01 | Kalender tugas | Filter dan navigasi kalender | Periode, status, tim, sumber, query | Daftar tugas tersaring | deriveTasks + state | Tidak |
| TSK-02 | Kalender tugas | Tambah tugas/catatan/status | Form tugas dan detail | Tugas/catatan diperbarui | TugasProvider local state | Tidak |
| ARS-01 | Arsip | Cari dan filter | Query, jenis, modul, klasifikasi, owner | Hasil berperingkat | `search()` lokal | Tidak |
| ARS-02 | Arsip | Analisis laporan lapangan | Judul, konten, lokasi, tanggal | Tags/isu/situasi rekomendasi | `analyzeFieldReport()` heuristik | Tidak pada implementasi saat ini |
| ARS-03 | Arsip | Simpan item laporan | Field laporan dan klasifikasi | Upsert arsip | `arsip_items` | Tidak |
| DMP-01 | Dampak | Baca/filter metrik | Periode/filter (detail perlu audit) | Perbandingan dampak | Data constants | Tidak; sumber data belum ada |
| ADM-01 | Administrasi | Buka Pengguna/Peran/Sumber/Konfigurasi | Navigasi kartu | Saat ini hanya POC | Belum ada backend terbukti | Tidak |
| ADM-02 | Akun Sosial | Ubah peran/grup/label | Role/group/label | Mutasi state akun | Aksi context | Tidak |
| ADM-03 | Akun Sosial | Sambungkan ulang | Akun terpilih | UI status menjadi Ready | Aksi context | Tidak; koneksi nyata belum terbukti |

## 5. Risiko dan gap prioritas

1. **Data statis bercampur dengan data operasional.** Situasi dan Dampak memiliki data module berisi fixture/konstanta. Harus dibuat pemetaan per widget/angka ke query atau diberi status demo yang jelas.
2. **Simulasi distribusi sosial.** Tombol advance menyebut simulasi. Belum ada bukti API posting eksternal atau konfirmasi platform.
3. **Akun sosial belum terkoneksi secara teknis.** Aksi reconnect yang tampak hanya mengubah status lokal.
4. **Kebutuhan AI tidak boleh disimpulkan dari daftar provider.** Model Hub memverifikasi provider, tetapi jalur generator yang terlihat menggunakan Gemini untuk teks/caption dan Luma untuk infografis.
5. **Dampak belum memiliki sumber data terverifikasi.** Angka yang ditampilkan dari konstanta tidak boleh dipakai sebagai KPI operasional.
6. **Tugas berpotensi tidak persisten.** `TugasProvider` menyimpan manual tasks, PIC, notes, activity, dan statuses di `useState`; persistensi reload belum terlihat.
7. **Administrasi masih POC.** Jangan menganggap role/access/configuration management telah tersedia.
8. **Belum ada browser E2E lintas menu.** Audit source tidak membuktikan hasil runtime, transaksi database, atau reload.

## 6. Matriks kebutuhan AI — status awal, bukan keputusan implementasi

| Area / aksi | AI | Alasan | Batasan / alternatif non-AI | Status |
|---|---|---|---|---|
| Situasi ingest, dedup, filter, agregasi | Tidak | Deterministik dan dapat diuji | Rule engine + SQL | Disarankan tanpa LLM |
| Situasi klasifikasi/narasi | Opsional/kemungkinan perlu | Klasifikasi teks multi-sumber | Rules/ML classifier; human review | Belum verifikasi pipeline saat ini |
| Situasi prediksi risiko | Belum ditentukan | Perlu tahu rumus/model dan data historis | Statistical model / rules | Belum terverifikasi |
| Strategi drafting | Opsional | Membantu sintesis temuan menjadi opsi strategi | Template + analisis manusia | Belum terverifikasi kebutuhan pengguna |
| Handoff Strategi → Aksi | Tidak | Mapping dan transfer data deterministik | RPC + validation | Tidak perlu LLM |
| Produksi artikel/teks | Ya | Generasi konten terstruktur | Template manual sebagai fallback | Implementasi Gemini ditemukan |
| Produksi infografis | Ya | Image generation | Editor manual / upload asset | Implementasi Luma ditemukan |
| Caption sosial | Ya, opsional per permintaan | Generasi caption per platform | Editor manual | Implementasi Gemini ditemukan |
| Approval | Tidak | Keputusan akuntabilitas manusia | Workflow + audit trail | Human-in-the-loop |
| Distribusi news/sosial | Tidak | Pengiriman/status deterministik | API publisher/connector | Integrasi eksternal belum terbukti |
| Arsip search/filter | Tidak | Pencarian kata dan filter | Full-text search | Implementasi heuristik ditemukan |
| Arsip analisis laporan | Tidak pada kode saat ini | Analisis keyword deterministik | Rule-based extraction | Bukan AI meski nama fungsi mengandung analyze |
| Dampak metrik | Tidak | Agregasi/perbandingan angka | SQL/analytics | Data source belum ada/terverifikasi |
| Administrasi | Tidak | Pengaturan akses dan konfigurasi | RBAC/config service | POC |

## 7. Pekerjaan verifikasi berikutnya (wajib sebelum menyebut inventaris selesai)

### A. Lengkapi aksi UI per route
- Baca seluruh handler JSX dan dialog tiap route, bukan hanya imports/signature.
- Cocokkan tombol, form, menu, filter, upload, download, navigasi, dan bulk action dengan daftar aksi.
- Pastikan setiap aksi memiliki ID stabil, input, validasi, success/error state, dan kriteria sukses.

### B. Lengkapi trace context → repository → server function → DB
- Telusuri semua mutator dalam `src/features/aksi/context.tsx` dan semua pemanggilnya.
- Telusuri seluruh route detail Strategi, Produksi, Arsip, Dampak, dan Kalender.
- Petakan semua tabel/RPC pada migration SQL dan Supabase types; cocokkan dengan pemanggilan aktual.
- Telusuri server functions selain yang sudah ditemukan dan semua environment/provider usage tanpa membuka nilai secret.

### C. Cocokkan Edge Functions dan scheduled workflows
- Audit trigger, auth secret, actor config, cron schedule, retry, idempotency, logging, dan destination table untuk Apify/RSS.
- Pastikan tiap metrik Situasi menyebut provenance run/source/item.

### D. Uji runtime dan regresi
- Unit/integration tests per domain.
- Uji pengguna tanpa sesi dan dengan sesi.
- Uji create/edit/approval/handoff/generate/save/reload.
- Uji distribusi dalam mode simulasi; jangan mengirim ke akun eksternal.
- Uji empty/error/loading state dan stale data.
- Tidak menjalankan test yang menulis ke production Supabase.

### E. Finalisasi
- Tutup seluruh 35 route dengan status aksi dan evidence.
- Buat diagram dependency antar-menu.
- Terbitkan matriks AI final hanya setelah gap di atas tertutup atau secara eksplisit dikecualikan.


## 8. Temuan action-level tambahan setelah inspeksi handler detail

### Arsip
- Pencarian dan filter berjalan di sisi client melalui `search(items, query, filters)`.
- Tombol Download pada item arsip menampilkan toast “Unduhan ... disimulasikan”; bukan bukti file storage/download nyata.
- Tombol “Gunakan sebagai Referensi Strategi / Sumber Produksi / Laporan” perlu ditelusuri apakah benar meneruskan payload ke modul tujuan atau hanya menampilkan state lokal.
- `suggestForUpload` dan `analyzeFieldReport` adalah pencocokan keyword/heuristik lokal. Istilah “AI” pada UI/tipe data tidak membuktikan adanya inferensi model.

### Kalender & Tugas
- Pengguna dapat berpindah Bulan/Minggu/Hari, lompat ke hari ini, mengurutkan tenggat, mencari, dan memfilter tugas.
- Form tambah tugas meminta judul dan tenggat; PIC, situasi, catatan tersedia sebagai field.
- Detail tugas mendukung catatan dan aksi status/PIC (perlu dicocokkan penuh terhadap fungsi provider).
- `TugasProvider` menyimpan manual tasks, PIC, notes, activity, dan statuses di React `useState`; tidak ada repository/database call di provider yang diperiksa. Karena itu data manual ini **belum terbukti persisten lintas reload**. Tugas turunan dari produksi/kampanye/order dapat muncul kembali karena dihitung dari state Aksi.

### Strategi detail
- Tujuan strategi dapat diedit dan disimpan lewat `updateStrategy`.
- Tombol “Lanjutkan ke Aksi” memanggil `sendToAction(strategy.slug)`, lalu navigasi ke Produksi.
- Halaman detail membaca `situasi_observations` untuk bahan/observasi terkait.
- Dependency utama: Situasi observations → Strategi objective/tasks → strategy handoff RPC → Aksi Produksi.

### Dampak
- Komponen menyediakan pilihan situasi dan konfigurasi laporan (jenis, format, frekuensi, penerima), serta chart drill-down.
- Source data `src/features/dampak/data.ts` masih berupa konstanta; belum ditemukan query Supabase/repository untuk metrik pada source yang diperiksa.
- **Belum terverifikasi:** apakah tombol “Buat Laporan” menghasilkan berkas sungguhan, apakah penjadwalan menyimpan konfigurasi, dan apakah angka dashboard dihitung dari sumber data aktual. Jangan gunakan angka ini sebagai KPI operasional sampai sumbernya dibuktikan.

### Beranda
- Dashboard menggabungkan hook Situasi, Strategi, dan Aksi.
- Teks sapaan “Selamat malam, Dimas” terlihat hard-coded pada route.
- Pilihan periode 24 jam/7 hari/30 hari perlu dibuktikan mempengaruhi query dan agregasi; jangan menganggap filter tersebut fungsional hanya karena tampil.

### Akun Sosial
- Route menyediakan detail akun, pengaturan grup/label/peran, dan tombol sambungkan ulang.
- Handler reconnect yang diperiksa memanggil `setAccountConnection(id, "Ready")`; belum ditemukan OAuth handshake, token exchange, refresh token, atau pemeriksaan akun melalui API platform pada handler tersebut.
- **Klasifikasi sementara:** status koneksi administratif/UI, bukan koneksi akun platform yang terbukti.

## 9. Status kematangan inventaris

| Area | Route tercakup | Action-level statis | Backend trace | Runtime/E2E |
|---|---:|---|---|---|
| Autentikasi/shell | 3 | Parsial | Supabase Auth guard terlihat | Belum dijalankan |
| Beranda | 1 | Parsial | Hook lintas domain | Belum dijalankan |
| Situasi | 6 | Parsial | Tabel dan Edge Functions sebagian terpetakan | Belum dijalankan |
| Strategi | 3 | Parsial | Repository + RPC teridentifikasi | Belum dijalankan |
| Produksi/Persetujuan | 6 | Parsial | Context, server functions, tabel/RPC sebagian terpetakan | Belum dijalankan |
| Distribusi News | 3 | Parsial | State Aksi; pengiriman eksternal belum terbukti | Belum dijalankan |
| Distribusi Sosial/Akun | 4 | Parsial | Campaign repository; koneksi eksternal belum terbukti | Belum dijalankan |
| Kalender & Tugas | 1 | Parsial | State lokal; persistensi manual belum terbukti | Belum dijalankan |
| Arsip | 1 | Parsial | Repository `arsip_items` | Belum dijalankan |
| Dampak | 1 | Parsial | Belum ditemukan repository/query | Belum dijalankan |
| Administrasi | 2 | Parsial | Skeleton POC + state Aksi akun | Belum dijalankan |

**Kesimpulan tahap ini:** jumlah route sudah direkonsiliasi (35/35), dan peta awal alur serta titik backend sudah dicatat. Namun inventaris action-level belum boleh dinyatakan final karena seluruh handler mutasi Aksi, Strategi, Distribusi, Situasi, serta seluruh tabel/RPC/migration dan workflow belum ditelusuri satu per satu. Tidak ada perubahan aplikasi/DB/provider yang dilakukan dalam tahap ini.


## 10. Konfirmasi lanjutan pada aksi yang berisiko disalahartikan sebagai operasional

- **Arsip / Download:** toast menyatakan unduhan disimulasikan. Status: simulasi UI, bukan download file.
- **Arsip / reuse:** tiga tombol reuse ada, tetapi implementasi callback `reuse()` perlu ditelusuri penuh untuk memastikan payload benar-benar dikirim ke modul tujuan. Status: Belum terverifikasi.
- **Akun Sosial / reconnect:** mengubah status menjadi `Ready` melalui context; belum ada bukti OAuth/API. Status: simulasi status koneksi sampai dibuktikan sebaliknya.
- **Distribusi Sosial / advance:** label tombol secara eksplisit menyatakan simulasi; tidak boleh dilaporkan sebagai publikasi.
- **Distribusi News / send:** status order berubah melalui context; belum ada bukti integrasi endpoint eksternal. Status: Belum terverifikasi.
- **Dampak / laporan dan jadwal:** route memegang konfigurasi report, state generating, dan schedule; belum ada bukti server function, penyimpanan jadwal, atau file PDF yang dihasilkan. Status: Belum terverifikasi (potensi simulasi).
- **Beranda / periode:** opsi rentang tanggal ditemukan; query yang memakai pilihan tersebut belum dibuktikan. Status: Belum terverifikasi.
- **Strategi / observasi:** detail strategi membaca `situasi_observations`; jalur ini merupakan dependency nyata Situasi → Strategi, tetapi relevansi/validasi observasi belum diuji.
