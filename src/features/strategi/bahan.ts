// Revisi 8 — Paket Bahan Tanggapan (Requirement S51)
// Pure, deterministic builder: tidak ada randomness, tidak ada keputusan final AI (mis. juru bicara).

export type PesanTanggapan = { kind: "Utama" | "Klarifikasi" | "Pendukung"; text: string };
export type FaktaPendukung = {
  pesan: "Utama" | "Klarifikasi" | "Pendukung";
  fakta: string;
  sumber: string;
};
export type FaqItem = { question: string; answer: string };
export type JuruBicara = {
  nama: string;
  jabatan: string;
  unit: string;
  statusPenetapan: string;
  materi: string[];
};

export type BahanTanggapan = {
  pesan: PesanTanggapan[];
  talkingPoints: string[];
  fakta: FaktaPendukung[];
  faq: FaqItem[];
  juruBicara: JuruBicara;
};

export type BahanInput = {
  title: string;
  narrative: string;
  growth: string;
  regions: string;
  verifiedFacts: string[];
  unverifiedFacts: string[];
  sources: Array<{ statement: string; source: string; status: string }>;
};

/** Belum ada juru bicara yang ditetapkan secara default — AI tidak menetapkan keputusan ini. */
export const BELUM_DITETAPKAN_SPOKESPERSON: JuruBicara = {
  nama: "Belum Ditetapkan",
  jabatan: "Belum Ditetapkan",
  unit: "Belum Ditetapkan",
  statusPenetapan: "Belum Ditetapkan",
  materi: [],
};

/**
 * Menyusun Paket Bahan Tanggapan secara otomatis dari Kajian, Pesan Utama, dan data Situasi.
 * Fungsi ini murni (deterministik) agar dapat diuji dan "Generate Ulang" menghasilkan bahan yang konsisten
 * dengan data sumber yang sama.
 */
export function buildBahanTanggapan(input: BahanInput): BahanTanggapan {
  const verified = input.verifiedFacts[0] ?? "belum ada fakta yang terverifikasi secara independen";
  const pesan: PesanTanggapan[] = [
    {
      kind: "Utama",
      text: `Materi komunikasi mengenai ${input.title} perlu merujuk pada sumber yang dapat ditelusuri dan diverifikasi sebelum dipublikasikan.`,
    },
    {
      kind: "Klarifikasi",
      text: `Narasi "${input.narrative}" tercatat dalam observasi, tetapi belum diverifikasi secara independen. Hindari menyatakan benar atau salah sebelum tersedia konfirmasi dari sumber primer.`,
    },
    {
      kind: "Pendukung",
      text: `Cantumkan pembaruan resmi dan wilayah terdampak hanya setelah dikonfirmasi oleh instansi atau sumber berwenang. Wilayah target strategi (${input.regions}) tidak otomatis merupakan wilayah terdampak.`,
    },
  ];

  const talkingPoints = [
    `Data pertumbuhan percakapan: ${input.growth} (belum dihitung tanpa data pembanding periode).`,
    `Narasi dominan saat ini: "${input.narrative}".`,
    `${verified}.`,
    `Jangan mengubah observasi atau klaim menjadi fakta sebelum verifikasi independen tersedia.`,
    `Tambahkan tautan kanal resmi dan waktu pembaruan setelah sumber tersebut tersedia.`,
  ].slice(0, 5);

  const fakta: FaktaPendukung[] = input.sources.slice(0, 3).map((s, i) => ({
    pesan: (i === 0 ? "Utama" : i === 1 ? "Klarifikasi" : "Pendukung") as FaktaPendukung["pesan"],
    fakta: s.statement,
    sumber: `${s.source} (${s.status})`,
  }));

  const faq: FaqItem[] = [
    {
      question: `Apakah ${input.title} akan meluas ke wilayah lain?`,
      answer: `Perluasan belum dapat disimpulkan dari observasi yang tersedia. Wilayah target strategi (${input.regions}) bukan bukti persebaran aktual.`,
    },
    {
      question: "Apakah informasi yang beredar di media sosial dapat dipastikan kebenarannya?",
      answer:
        "Setiap item perlu diperiksa terhadap sumber primer atau konfirmasi resmi; data observasi saja tidak cukup untuk memastikan kebenarannya.",
    },
    {
      question: "Apa langkah yang sedang dilakukan pemerintah?",
      answer:
        "Langkah instansi terkait harus dikonfirmasi melalui pernyataan atau kanal resmi sebelum dicantumkan sebagai tindakan yang telah dilakukan.",
    },
  ];

  return { pesan, talkingPoints, fakta, faq, juruBicara: { ...BELUM_DITETAPKAN_SPOKESPERSON } };
}
