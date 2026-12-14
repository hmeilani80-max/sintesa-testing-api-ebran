import { useMemo, useState } from "react";
import { AlertCircle, ArrowDown, CheckCircle2, ChevronRight, Clipboard, Database, FileInput, GitBranch, Layers3, LockKeyhole, RotateCcw, Search, Sparkles, Workflow } from "lucide-react";

import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { cn } from "@/lib/utils";

type PromptStage = {
  id: string;
  name: string;
  group: string;
  status: "Aktif deterministik" | "Rancangan AI" | "Belum diimplementasikan";
  purpose: string;
  source: string[];
  inputs: string[];
  output: string[];
  rules: string[];
  next: string;
  prompt: string;
};

const STAGES: PromptStage[] = [
  {
    id: "ingest", name: "01 · Penerimaan sumber", group: "Akuisisi", status: "Aktif deterministik",
    purpose: "Mengambil item publik dari kolektor berita, media sosial, dan situs pemerintah. Tahap ini bukan prompt AI.",
    source: ["Google News / RSS berita", "Apify Actor dan dataset", "Portal pemerintah / URL resmi", "Metadata run kolektor Supabase"],
    inputs: ["source_category", "actor_id dan actor_run_id", "judul dan isi mentah", "source_url", "published_at", "platform dan source_name"],
    output: ["Item mentah di situasi_apify_items", "Status run dan jumlah item", "Metadata sumber untuk audit"],
    rules: ["Jangan mengarang metadata yang tidak diberikan sumber.", "Item mentah tidak otomatis menjadi observasi EWS.", "Simpan URL sumber untuk penelusuran."],
    next: "02 · Normalisasi dan deduplikasi",
    prompt: "TAHAP NON-AI\n\nTerima item dari kolektor yang dikonfigurasi. Pertahankan payload mentah dan metadata sumber. Jangan membuat ringkasan atau kesimpulan pada tahap akuisisi."
  },
  {
    id: "normalize", name: "02 · Normalisasi & deduplikasi", group: "Pemrosesan", status: "Aktif deterministik",
    purpose: "Membersihkan format dan mencegah satu konten yang sama dihitung berulang. Ini menggunakan aturan kode/hash, bukan prompt.",
    source: ["situasi_apify_items", "URL sumber", "judul dan konten mentah", "metadata platform dan waktu"],
    inputs: ["source_url", "title", "content", "published_at", "platform", "source_category"],
    output: ["Representasi item ternormalisasi", "Kunci deduplikasi", "Duplikat yang dilewati"],
    rules: ["Jangan mengubah substansi pernyataan sumber.", "Jangan menyamakan dua peristiwa hanya karena kata kuncinya sama.", "Simpan referensi ke item asli."],
    next: "03 · Klasifikasi relevansi",
    prompt: "TAHAP NON-AI\n\nNormalisasi whitespace dan metadata yang tersedia. Gunakan URL/hash untuk deduplikasi. Pertahankan teks asli agar hasil dapat diaudit."
  },
  {
    id: "relevance", name: "03 · Klasifikasi relevansi", group: "Analisis konten", status: "Aktif deterministik",
    purpose: "Mencocokkan item terhadap topik dan keyword pemantauan. Pencocokan saat ini berbasis aturan/keyword, bukan model bahasa.",
    source: ["Item ternormalisasi", "Daftar topik pantauan", "Keyword per kategori", "Konfigurasi cakupan nasional/provinsi"],
    inputs: ["title dan content", "topic_slug", "keywords", "source_category", "published_at"],
    output: ["match_status", "topic_slug yang cocok", "Item yang belum cocok untuk review"],
    rules: ["Keyword match bukan bukti kebenaran.", "Jangan menyimpulkan lokasi kejadian dari lokasi profil akun.", "Item tanpa kecocokan tidak boleh dipromosikan ke EWS."],
    next: "04 · Ekstraksi fakta dan lokasi",
    prompt: "TAHAP KLASIFIKASI BERBASIS ATURAN\n\nCocokkan kata/frasa yang ditemukan pada judul dan isi dengan keyword topik yang aktif. Keluarkan status cocok/tidak cocok dan alasan pencocokan. Jangan menambahkan fakta baru."
  },
  {
    id: "extract", name: "04 · Ekstraksi fakta & lokasi", group: "Analisis konten", status: "Rancangan AI",
    purpose: "Rancangan tahap AI untuk mengekstrak unsur peristiwa secara terstruktur. Belum menjadi pemanggilan prompt aktif di pipeline Situasi.",
    source: ["Item relevan yang sudah lolos filter", "Teks dan URL sumber asli", "Metadata waktu/platform", "Daftar wilayah administratif Indonesia"],
    inputs: ["source_item_id", "title", "content", "source_url", "published_at", "profile_location (jika ada)"],
    output: ["event_type", "event_date", "event_location", "province", "entities", "claims", "evidence_spans", "confidence"],
    rules: ["Pisahkan lokasi profil dari lokasi peristiwa.", "Gunakan null jika tidak disebutkan eksplisit.", "Setiap fakta harus menunjuk potongan teks sumber.", "Jangan menyimpulkan identitas, motif, atau pelaku."],
    next: "05 · Pengelompokan peristiwa dan narasi",
    prompt: "PERAN\nAnda adalah analis ekstraksi informasi untuk pemantauan isu publik Indonesia. Ekstrak fakta dari sumber, bukan membuat fakta baru.\n\nINPUT\n{{source_title}}\n{{source_content}}\n{{source_url}}\n{{published_at}}\n{{profile_location}}\n\nTUGAS\n1. Identifikasi apakah sumber menyebut peristiwa konkret.\n2. Ekstrak jenis peristiwa, tanggal kejadian, dan lokasi kejadian hanya jika tertulis eksplisit.\n3. Pisahkan lokasi profil akun dari lokasi kejadian.\n4. Sertakan kutipan pendek sebagai bukti setiap field.\n5. Jika tidak ada bukti, gunakan null dan jelaskan keterbatasannya.\n\nOUTPUT\nJSON valid: event_type, event_date, event_location, province, entities, claims, evidence_spans, confidence, limitations.\n\nLARANGAN\nJangan mengarang angka, tanggal, kutipan, lokasi, identitas, motif, atau hubungan sebab-akibat."
  },
  {
    id: "cluster", name: "05 · Klaster peristiwa & narasi", group: "Analisis konten", status: "Rancangan AI",
    purpose: "Membantu mengelompokkan laporan yang merujuk pada peristiwa sama dan membedakannya dari narasi yang hanya mirip. Belum terhubung ke provider AI.",
    source: ["Hasil ekstraksi terstruktur", "Item relevan dan URL", "Waktu kejadian/publikasi", "Lokasi kejadian terverifikasi"],
    inputs: ["event_type", "event_date", "event_location", "claims", "entities", "source_item_id"],
    output: ["cluster_id kandidat", "alasan pengelompokan", "perbedaan fakta", "daftar sumber pendukung"],
    rules: ["Kemiripan topik tidak otomatis berarti satu peristiwa.", "Jangan menggabungkan klaim yang bertentangan tanpa penanda.", "Tampilkan sumber yang mendukung dan berbeda."],
    next: "06 · Indikator risiko dan kualitas bukti",
    prompt: "PERAN\nBantu mengusulkan klaster peristiwa dari bukti yang diberikan.\n\nINPUT\n{{structured_observations}}\n\nTUGAS\nUsulkan kelompok hanya jika waktu, lokasi, jenis peristiwa, dan klaim memiliki kecocokan yang masuk akal. Jelaskan alasan dan bukti untuk setiap pasangan. Tandai konflik dan ketidakpastian.\n\nOUTPUT\nJSON valid berisi candidate_cluster, member_ids, matching_evidence, conflicting_evidence, confidence, limitations.\n\nBATASAN\nJangan menyatukan item hanya karena memakai hashtag/keyword yang sama. Jangan menghapus sumber yang berbeda."
  },
  {
    id: "risk", name: "06 · Indikator risiko & kualitas bukti", group: "Penilaian", status: "Aktif deterministik",
    purpose: "Skor EWS dihitung oleh aturan SQL/observasi dan ambang yang ditetapkan. AI tidak boleh mengubah skor atau status EWS.",
    source: ["situasi_observations", "situasi_ews", "waktu observasi", "indikator dan bobot SQL"],
    inputs: ["jumlah observasi", "indikator lonjakan/perubahan", "periode pengamatan", "ambang kualitas data"],
    output: ["risk_score", "level", "triggers", "data_quality", "handling_status"],
    rules: ["Skor dihitung oleh rumus database, bukan narasi AI.", "Jika bukti kurang, tampilkan insufficient.", "Jangan mengubah status penanganan tanpa tindakan pengguna berwenang."],
    next: "07 · Ringkasan dan penjelasan untuk operator",
    prompt: "TAHAP NON-AI\n\nSkor dan level EWS berasal dari perhitungan database yang telah ditetapkan. Jangan meminta AI menetapkan ulang skor, bobot, level, atau status penanganan. AI hanya boleh menjelaskan hasil yang sudah dihitung dengan menyebut keterbatasan bukti."
  },
  {
    id: "brief", name: "07 · Ringkasan operator", group: "Pelaporan", status: "Rancangan AI",
    purpose: "Rancangan ringkasan yang membantu operator memahami bukti, perubahan, dan hal yang masih belum diketahui. Belum terhubung sebagai prompt aktif.",
    source: ["EWS hasil database", "Observasi dan item sumber", "Klaster peristiwa", "Riwayat perubahan periode"],
    inputs: ["level dan risk_score dari DB", "triggers", "evidence_count", "source_urls", "data_quality", "last_observed_at"],
    output: ["ringkasan situasi", "fakta terkonfirmasi", "indikasi yang belum pasti", "kesenjangan data", "saran verifikasi manusia"],
    rules: ["Pisahkan fakta, indikasi, dan dugaan.", "Cantumkan sumber untuk setiap pernyataan faktual.", "Jangan memberi instruksi tindakan koersif atau menuduh pihak.", "Jangan mengubah hasil EWS."],
    next: "Operator melakukan verifikasi dan keputusan",
    prompt: "PERAN\nSusun ringkasan situasi untuk membantu operator membaca bukti.\n\nDATA TERSTRUKTUR\n{{ews_record}}\n{{supporting_observations}}\n\nFORMAT\n1. Ringkasan singkat.\n2. Fakta yang didukung sumber (sertakan URL/ID).\n3. Indikasi yang masih perlu verifikasi.\n4. Kesenjangan dan kualitas data.\n5. Pertanyaan verifikasi untuk operator.\n\nBATASAN\nJangan mengubah skor/level EWS. Jangan menambahkan fakta, angka, motif, atau atribusi yang tidak ada di data. Gunakan bahasa netral dan tidak menuduh."
  }
];

const sourceLegend = [
  { name: "Berita online", detail: "Google News / RSS dan URL artikel publik", icon: "NEWS" },
  { name: "Media sosial", detail: "Actor Apify dan posting publik yang dapat diakses", icon: "SOCIAL" },
  { name: "Situs pemerintah", detail: "Portal resmi dan kanal publik lembaga", icon: "GOV" },
  { name: "Supabase", detail: "situasi_apify_items, situasi_observations, situasi_ews", icon: "DB" },
];

export function SituationPromptStudio() {
  const [selectedId, setSelectedId] = useState("extract");
  const [query, setQuery] = useState("");
  const [drafts, setDrafts] = useState<Record<string, string>>({});
  const [copied, setCopied] = useState(false);
  const selected = STAGES.find((stage) => stage.id === selectedId) ?? STAGES[0];
  const visibleStages = useMemo(() => STAGES.filter((stage) => `${stage.name} ${stage.group} ${stage.status}`.toLowerCase().includes(query.toLowerCase())), [query]);
  const draft = drafts[selected.id] ?? selected.prompt;
  const changed = draft !== selected.prompt;

  async function copyPrompt() {
    try {
      await navigator.clipboard.writeText(draft);
      setCopied(true);
      window.setTimeout(() => setCopied(false), 1800);
    } catch {
      setCopied(false);
    }
  }

  return (
    <section className="space-y-4" aria-labelledby="situasi-prompt-studio-title">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <div className="mb-1 flex items-center gap-2 text-xs font-semibold uppercase tracking-wide text-primary"><Sparkles className="size-4" /> Situasi · AI Control Room</div>
          <h2 id="situasi-prompt-studio-title" className="text-xl font-semibold">Prompt Studio & Peta Pemrosesan</h2>
          <p className="mt-1 max-w-3xl text-sm leading-6 text-muted-foreground">Telusuri setiap tahap dari sumber data sampai ringkasan operator. Pilih tahap di kiri untuk melihat input, sumber, instruksi, keluaran, aturan, dan dependensinya.</p>
        </div>
        <Badge variant="outline" className="gap-1"><LockKeyhole className="size-3" /> Rancangan UI · belum terhubung ke penyimpanan prompt</Badge>
      </div>

      <div className="grid min-h-[760px] gap-0 overflow-hidden rounded-xl border border-border bg-card xl:grid-cols-[310px_minmax(0,1fr)]">
        <aside className="border-b border-border bg-muted/20 xl:border-b-0 xl:border-r">
          <div className="border-b border-border p-4">
            <p className="text-sm font-semibold">Pengelola Tahap</p>
            <p className="mt-1 text-xs text-muted-foreground">{STAGES.length} tahap · hulu ke hilir</p>
            <div className="relative mt-3"><Search className="absolute left-3 top-2.5 size-4 text-muted-foreground" /><Input value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Cari tahap / status…" className="pl-9" /></div>
          </div>
          <div className="max-h-[680px] space-y-1 overflow-y-auto p-2">
            {visibleStages.map((stage, index) => (
              <button key={stage.id} type="button" onClick={() => setSelectedId(stage.id)} className={cn("w-full rounded-lg border p-3 text-left transition-colors", selectedId === stage.id ? "border-primary bg-primary/5" : "border-transparent hover:border-border hover:bg-background")}>
                <div className="flex items-start justify-between gap-2"><span className="text-xs font-semibold leading-5">{stage.name}</span>{selectedId === stage.id && <ChevronRight className="mt-0.5 size-4 shrink-0 text-primary" />}</div>
                <div className="mt-2 flex flex-wrap items-center gap-1.5"><Badge variant="secondary" className="text-[10px]">{stage.group}</Badge><span className={cn("text-[10px]", stage.status === "Aktif deterministik" ? "text-emerald-600" : "text-amber-600")}>{stage.status}</span></div>
              </button>
            ))}
            {!visibleStages.length && <p className="p-4 text-xs text-muted-foreground">Tahap tidak ditemukan.</p>}
          </div>
          <div className="border-t border-border p-4">
            <p className="mb-2 text-[11px] font-semibold uppercase tracking-wide text-muted-foreground">Legenda sumber</p>
            <div className="space-y-2">{sourceLegend.map((source) => <div key={source.name} className="flex gap-2"><span className="mt-0.5 grid size-8 shrink-0 place-items-center rounded-md bg-background text-[9px] font-bold text-muted-foreground">{source.icon}</span><div><p className="text-xs font-medium">{source.name}</p><p className="text-[10px] leading-4 text-muted-foreground">{source.detail}</p></div></div>)}</div>
          </div>
        </aside>

        <div className="min-w-0">
          <header className="flex flex-wrap items-start justify-between gap-3 border-b border-border p-4 sm:p-5">
            <div><div className="flex flex-wrap items-center gap-2"><Badge variant="outline">{selected.group}</Badge><Badge variant={selected.status === "Aktif deterministik" ? "secondary" : "outline"}>{selected.status}</Badge></div><h3 className="mt-2 text-lg font-semibold">{selected.name}</h3><p className="mt-1 max-w-3xl text-xs leading-5 text-muted-foreground">{selected.purpose}</p></div>
            <div className="flex gap-2"><Button variant="outline" size="sm" onClick={() => setDrafts((prev) => ({ ...prev, [selected.id]: selected.prompt }))}><RotateCcw className="size-3.5" />Reset</Button><Button size="sm" variant="outline" onClick={() => void copyPrompt()}><Clipboard className="size-3.5" />{copied ? "Tersalin" : "Salin prompt"}</Button></div>
          </header>

          <div className="space-y-5 p-4 sm:p-5">
            <div className="grid gap-3 sm:grid-cols-2">
              <div className="rounded-lg border p-3"><div className="mb-2 flex items-center gap-2 text-xs font-semibold"><Database className="size-4 text-primary" /> Sumber data</div><ul className="space-y-1.5">{selected.source.map((item) => <li key={item} className="flex gap-2 text-xs leading-5 text-muted-foreground"><span className="text-primary">•</span>{item}</li>)}</ul></div>
              <div className="rounded-lg border p-3"><div className="mb-2 flex items-center gap-2 text-xs font-semibold"><FileInput className="size-4 text-primary" /> Input / variabel</div><ul className="space-y-1.5">{selected.inputs.map((item) => <li key={item} className="font-mono text-[11px] leading-5 text-muted-foreground">{item}</li>)}</ul></div>
            </div>

            <div className="grid gap-3 sm:grid-cols-2">
              <div className="rounded-lg border p-3"><div className="mb-2 flex items-center gap-2 text-xs font-semibold"><Layers3 className="size-4 text-primary" /> Keluaran yang diharapkan</div><ul className="space-y-1.5">{selected.output.map((item) => <li key={item} className="flex gap-2 text-xs leading-5"><CheckCircle2 className="mt-0.5 size-3.5 shrink-0 text-emerald-600" />{item}</li>)}</ul></div>
              <div className="rounded-lg border p-3"><div className="mb-2 flex items-center gap-2 text-xs font-semibold"><ShieldCheckIcon /> Guardrail / batasan</div><ul className="space-y-1.5">{selected.rules.map((item) => <li key={item} className="flex gap-2 text-xs leading-5 text-muted-foreground"><AlertCircle className="mt-0.5 size-3.5 shrink-0 text-amber-600" />{item}</li>)}</ul></div>
            </div>

            <div className="rounded-lg border border-border">
              <div className="flex flex-wrap items-center justify-between gap-2 border-b border-border p-3"><div><Label htmlFor="situasi-prompt-draft" className="text-sm font-semibold">Instruksi / Prompt tahap</Label><p className="mt-1 text-[11px] text-muted-foreground">Editor draft untuk merancang instruksi. Perubahan belum dikirim ke provider AI.</p></div><Badge variant={changed ? "outline" : "secondary"}>{changed ? "Draft berubah" : "Contoh awal"}</Badge></div>
              <div className="p-3"><Textarea id="situasi-prompt-draft" value={draft} onChange={(event) => setDrafts((prev) => ({ ...prev, [selected.id]: event.target.value }))} rows={14} className="min-h-72 resize-y font-mono text-xs leading-5" /><p className="mt-2 text-right text-[10px] text-muted-foreground">{draft.length.toLocaleString("id-ID")} karakter · hanya tersimpan di state halaman ini</p></div>
            </div>

            <div className="flex flex-wrap items-center gap-2 rounded-lg bg-muted/30 p-3 text-xs"><GitBranch className="size-4 shrink-0 text-primary" /><span className="font-medium">Tahap berikutnya:</span><span className="text-muted-foreground">{selected.next}</span><ArrowDown className="ml-auto size-4 text-muted-foreground" /></div>
            <div className="rounded-lg border border-amber-500/30 bg-amber-500/5 p-3 text-xs leading-5"><strong className="flex items-center gap-2 font-semibold"><AlertCircle className="size-4" /> Batas implementasi saat ini</strong><p className="mt-1 text-muted-foreground">Editor ini merupakan frontend perancangan dan dokumentasi alur. Prompt AI Situasi belum dipanggil oleh pipeline produksi; tahap yang berstatus aktif deterministik tetap berjalan melalui kode/SQL. Tombol salin dapat digunakan untuk memindahkan draft ke proses review, tetapi tidak menyimpan perubahan ke Supabase atau mengubah perilaku EWS.</p></div>
          </div>
        </div>
      </div>
      <div className="flex items-start gap-2 text-xs text-muted-foreground"><Workflow className="mt-0.5 size-4 shrink-0" /> Urutan tahap menggambarkan alur yang dirancang untuk ditelusuri. Status tiap tahap ditampilkan terpisah agar rancangan AI tidak tertukar dengan implementasi yang sudah aktif.</div>
    </section>
  );
}

function ShieldCheckIcon() {
  return <LockKeyhole className="size-4 text-primary" />;
}
