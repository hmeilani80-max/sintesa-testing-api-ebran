// Kalender & Tugas: pure rules. Tasks are DERIVED from Produksi, Persetujuan,
// Distribusi Sosial and Distribusi News objects so their status always follows the
// source object (one status per job). Only manual tasks own their status.
import type { NewsOrder, NewsStatus, ProductionItem } from "./data";
import type { Campaign } from "./sosial";

export type TaskSource =
  "Produksi" | "Persetujuan" | "Distribusi Sosial" | "Distribusi News" | "Manual";
export type BaseStatus =
  "Belum Dimulai" | "Dalam Proses" | "Menunggu" | "Perlu Tindakan" | "Selesai";
export type TaskStatus = BaseStatus | "Terlambat";
export type Priority = "Normal" | "Tinggi" | "Mendesak";
export type Team =
  | "Pimpinan"
  | "Tim Editorial"
  | "Tim Kreatif"
  | "Tim Digital"
  | "Tim Distribusi"
  | "Supervisor"
  | "Belum Ditentukan";
export type TaskLink =
  | { to: "/aksi/produksi/$id"; params: { id: string } }
  | { to: "/aksi/persetujuan/$kind/$id"; params: { kind: string; id: string } }
  | { to: "/aksi/distribusi-sosial/$id"; params: { id: string } }
  | { to: "/aksi/distribusi-news/$id"; params: { id: string } }
  | {
      to:
        | "/aksi/produksi"
        | "/aksi/persetujuan"
        | "/aksi/distribusi-sosial"
        | "/aksi/distribusi-news";
    };
export type Note = { at: string; author: string; text: string; origin?: "Persetujuan" | undefined };
export type Activity = { at: string; text: string };
export type Task = {
  id: string;
  title: string;
  source: TaskSource;
  kind: string;
  situation: string;
  strategy?: string | undefined;
  pic: string;
  support: string[];
  due: string | null;
  priority: Priority;
  base: BaseStatus;
  sourceStatus?: string | undefined;
  description: string;
  link?: TaskLink | undefined;
  notes: Note[];
  activity: Activity[];
};

export const PEOPLE: { name: string; team: Team }[] = [
  { name: "Pimpinan", team: "Pimpinan" },
  { name: "Tim Editorial", team: "Tim Editorial" },
  { name: "Tim Kreatif", team: "Tim Kreatif" },
  { name: "Tim Digital", team: "Tim Digital" },
  { name: "Tim Distribusi", team: "Tim Distribusi" },
  { name: "Supervisor", team: "Supervisor" },
  { name: "Belum Ditentukan", team: "Belum Ditentukan" },
];
export const TEAMS: Team[] = [
  "Pimpinan",
  "Tim Editorial",
  "Tim Kreatif",
  "Tim Digital",
  "Tim Distribusi",
  "Supervisor",
  "Belum Ditentukan",
];
export const teamOf = (pic: string): Team =>
  PEOPLE.find((p) => p.name === pic)?.team ?? "Belum Ditentukan";
export const SOURCES: TaskSource[] = [
  "Produksi",
  "Persetujuan",
  "Distribusi Sosial",
  "Distribusi News",
  "Manual",
];
export const STATUS_FILTERS: TaskStatus[] = [
  "Belum Dimulai",
  "Dalam Proses",
  "Menunggu",
  "Perlu Tindakan",
  "Selesai",
  "Terlambat",
];

/** Returns the current local date/time in datetime-local format. */
export function currentDateTime(date = new Date()): string {
  const pad = (value: number) => String(value).padStart(2, "0");
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}T${pad(date.getHours())}:${pad(date.getMinutes())}`;
}

// ---- Status mapping (brief §11) ----
export function productionStatus(p: Pick<ProductionItem, "status" | "approval">): BaseStatus {
  if (p.approval === "Disetujui") return "Selesai";
  if (p.approval === "Menunggu") return "Menunggu";
  if (p.approval === "Perlu Revisi" || p.approval === "Ditolak") return "Perlu Tindakan";
  if (p.status === "Generating") return "Dalam Proses";
  if (p.status === "Generated") return "Dalam Proses"; // selesai produksi, belum diajukan
  return "Belum Dimulai";
}
/** Review task: the approver's job ends once a decision is made; follow-up moves to the source task. */
export function reviewStatus(approval: string | null): BaseStatus {
  return approval === "Menunggu" ? "Menunggu" : "Selesai";
}
export function campaignStatus(s: Campaign["status"]): BaseStatus {
  if (s === "Draft") return "Belum Dimulai";
  if (s === "Menunggu Persetujuan") return "Menunggu";
  if (s === "Perlu Perubahan") return "Perlu Tindakan";
  if (s === "Selesai" || s === "Ditolak" || s === "Dibatalkan") return "Selesai";
  return "Dalam Proses";
}
export function orderStatus(s: NewsStatus): BaseStatus {
  if (s === "Draft Order") return "Belum Dimulai";
  if (s === "Menunggu Approval") return "Menunggu";
  if (s === "Selesai" || s === "Ditolak") return "Selesai";
  if (s === "Perlu Revisi") return "Perlu Tindakan";
  return "Dalam Proses";
}
export function workOrderStatus(s: NewsStatus): BaseStatus {
  if (s === "Dikirim" || s === "Approved" || s === "Draft Order") return "Belum Dimulai";
  if (s === "Diterima Kanal" || s === "Dalam Pengerjaan") return "Dalam Proses";
  if (s === "Tayang" || s === "Menunggu Verifikasi") return "Menunggu";
  if (s === "Perlu Revisi") return "Perlu Tindakan";
  return "Selesai";
}

export function effectiveStatus(
  t: Pick<Task, "base" | "due">,
  now = currentDateTime(),
): TaskStatus {
  return t.base !== "Selesai" && t.due !== null && t.due < now ? "Terlambat" : t.base;
}

const PIC_BY_TYPE: Record<string, string> = {
  "News Article": "Belum Ditentukan",
  "Audio / Podcast": "Belum Ditentukan",
};
export const channelManager = (channel: string) => `Pengelola Kanal ${channel}`;

type Sources = { productions: ProductionItem[]; campaigns: Campaign[]; orders: NewsOrder[] };

/** Build the cross-module task list from the live workflow objects. */
export function deriveTasks({ productions, campaigns, orders }: Sources): Task[] {
  const out: Task[] = [];
  const titleOf = (id: string) => productions.find((p) => p.id === id)?.title ?? id;
  for (const p of productions) {
    const k = `prod:${p.id}`;
    const approvalNotes: Note[] = p.approvals
      .filter((a) => a.note)
      .map((a) => ({ at: a.at, author: a.actor, text: a.note!, origin: "Persetujuan" as const }));
    const situation = p.situationName ?? "Tanpa situasi";
    // While approval is pending the job IS the review: one row, one status.
    if (p.approval !== "Menunggu")
      out.push({
        id: k,
        title: `Produksi ${p.title}`,
        source: "Produksi",
        kind: `Produksi ${p.type}`,
        situation,
        strategy: p.strategyTitle,
        pic: PIC_BY_TYPE[p.type] ?? "Belum Ditentukan",
        support: p.approval ? ["Supervisor"] : [],
        due: null,
        priority: "Normal",
        base: productionStatus(p),
        sourceStatus: p.approval ? `${p.status} · ${p.approval}` : p.status,
        description: `Menyiapkan ${p.type} "${p.title}" sesuai brief${p.strategyTitle ? ` dari strategi ${p.strategyTitle}` : ""}.`,
        link: { to: "/aksi/produksi/$id", params: { id: p.id } },
        notes: approvalNotes,
        activity: p.history.map((h) => ({ at: h.at, text: `${h.label} (v${h.version})` })),
      });
    if (p.approval) {
      const rk = `rev:konten:${p.id}`;
      out.push({
        id: rk,
        title: `Review ${p.title}`,
        source: "Persetujuan",
        kind: "Review Konten",
        situation,
        strategy: p.strategyTitle,
        pic: "Supervisor",
        support: [p.submittedBy ?? "Tim Produksi"],
        due: null,
        priority: "Normal",
        base: reviewStatus(p.approval),
        sourceStatus: p.approval,
        description: `Memberi keputusan persetujuan untuk "${p.title}" versi ${p.version}.`,
        link: { to: "/aksi/persetujuan/$kind/$id", params: { kind: "konten", id: p.id } },
        notes: approvalNotes,
        activity: p.approvals.map((a) => ({
          at: a.at,
          text: `${a.decision} oleh ${a.actor}${a.version ? ` (v${a.version})` : ""}`,
        })),
      });
    }
  }
  for (const c of campaigns) {
    const k = `cmp:${c.id}`;
    if (c.status !== "Menunggu Persetujuan")
      out.push({
        id: k,
        title: `Distribusi Sosial ${c.name}`,
        source: "Distribusi Sosial",
        kind: "Distribusi Sosial (tingkat campaign)",
        situation: "Tanpa situasi",
        strategy: c.name,
        pic: "Belum Ditentukan",
        support: [],
        due: null,
        priority: "Normal",
        base: campaignStatus(c.status),
        sourceStatus: c.status,
        description: `Persiapan paket publikasi, kesiapan distribusi, dan pelaksanaan ${c.posts.length} posting. Rincian posting tersedia di modul Distribusi Sosial.`,
        link: { to: "/aksi/distribusi-sosial/$id", params: { id: c.id } },
        notes: (c.approvals ?? [])
          .filter((a) => a.note)
          .map((a) => ({ at: a.at, author: a.actor, text: a.note!, origin: "Persetujuan" })),
        activity: c.history.map((h) => ({ at: h.at, text: h.text })),
      });
    if (c.approval) {
      const rk = `rev:sosial:${c.id}`;
      out.push({
        id: rk,
        title: `Review Distribusi ${c.name}`,
        source: "Persetujuan",
        kind: "Review Distribusi Sosial",
        situation: "Tanpa situasi",
        strategy: c.name,
        pic: "Supervisor",
        support: [],
        due: null,
        priority: "Normal",
        base: reviewStatus(c.approval),
        sourceStatus: c.approval,
        description: `Keputusan persetujuan rencana distribusi "${c.name}".`,
        link: { to: "/aksi/persetujuan/$kind/$id", params: { kind: "sosial", id: c.id } },
        notes: [],
        activity: (c.approvals ?? []).map((a) => ({
          at: a.at,
          text: `${a.decision} oleh ${a.actor}`,
        })),
      });
    }
  }
  for (const o of orders) {
    const name = o.title ?? `Order ${o.id}`;
    const situation = "Tanpa situasi";
    const k = `ord:${o.id}`;
    if (o.status !== "Menunggu Approval")
      out.push({
        id: k,
        title: name,
        source: "Distribusi News",
        kind: "Order Distribusi News",
        situation,
        pic: "Belum Ditentukan",
        support: [],
        due: null,
        priority: "Normal",
        base: orderStatus(o.status),
        sourceStatus: o.status,
        description: `Order "${name}" untuk ${o.channels.length} kanal NusaKanal berbasis ${titleOf(o.productionId)}.`,
        link: { to: "/aksi/distribusi-news/$id", params: { id: o.id } },
        notes: o.notes
          ? [{ at: o.submittedAt ?? "-", author: o.submittedBy ?? "Tim Media", text: o.notes }]
          : [],
        activity: (o.approvals ?? []).map((a) => ({
          at: a.at,
          text: `${a.decision} oleh ${a.actor}`,
        })),
      });
    if (o.approval) {
      const rk = `rev:news:${o.id}`;
      out.push({
        id: rk,
        title: `Review ${name}`,
        source: "Persetujuan",
        kind: "Review Distribusi News",
        situation,
        pic: "Supervisor",
        support: [],
        due: null,
        priority: "Normal",
        base: reviewStatus(o.approval),
        sourceStatus: o.approval,
        description: `Keputusan persetujuan order "${name}".`,
        link: { to: "/aksi/persetujuan/$kind/$id", params: { kind: "news", id: o.id } },
        notes: [],
        activity: (o.approvals ?? []).map((a) => ({
          at: a.at,
          text: `${a.decision} oleh ${a.actor}`,
        })),
      });
    }
    const sent = !["Draft Order", "Menunggu Approval", "Approved", "Ditolak"].includes(o.status);
    if (!sent) continue;
    for (const ch of o.channels) {
      // Published URLs awaiting verification are tracked by the single verification task.
      if (ch.status === "Menunggu Verifikasi" || ch.status === "Tayang") continue;
      const wk = `wo:${o.id}:${ch.channel}`;
      out.push({
        id: wk,
        title: `Publikasi NusaKanal ${ch.channel}`,
        source: "Distribusi News",
        kind: "Work Order Kanal",
        situation,
        pic: channelManager(ch.channel),
        support: [],
        due: null,
        priority: "Normal",
        base: workOrderStatus(ch.status),
        sourceStatus: ch.status,
        description: `Work order ${name} untuk kanal ${ch.channel}.${ch.url ? ` URL tayang: ${ch.url}` : ""}`,
        link: { to: "/aksi/distribusi-news/$id", params: { id: o.id } },
        notes: [],
        activity: [],
      });
    }
    const pending = o.channels.filter(
      (c) => c.status === "Menunggu Verifikasi" || c.status === "Tayang",
    ).length;
    const done = o.channels.every((c) => c.status === "Selesai");
    if (pending || done) {
      const vk = `ver:${o.id}`;
      out.push({
        id: vk,
        title: `Verifikasi Publikasi ${name}`,
        source: "Distribusi News",
        kind: "Verifikasi Publikasi",
        situation,
        pic: "Belum Ditentukan",
        support: [],
        due: null,
        priority: "Normal",
        base: done ? "Selesai" : "Belum Dimulai",
        sourceStatus: `${pending} URL menunggu verifikasi`,
        description: `Verifikasi ${pending} URL tayang dari pengelola kanal.`,
        link: { to: "/aksi/distribusi-news/$id", params: { id: o.id } },
        notes: [],
        activity: [],
      });
    }
  }
  return out;
}

export type Summary = {
  active: number;
  todo: number;
  progress: number;
  waiting: number;
  late: number;
};
export function summarize(tasks: Pick<Task, "base" | "due">[], now = currentDateTime()): Summary {
  const st = tasks.map((t) => effectiveStatus(t, now));
  return {
    active: st.filter((x) => x !== "Selesai").length,
    todo: st.filter((x) => x === "Belum Dimulai" || x === "Perlu Tindakan").length,
    progress: st.filter((x) => x === "Dalam Proses").length,
    waiting: st.filter((x) => x === "Menunggu").length,
    late: st.filter((x) => x === "Terlambat").length,
  };
}

export type Filters = {
  situation: string;
  sources: TaskSource[];
  team: string;
  statuses: TaskStatus[];
  q: string;
};
export function filterTasks(tasks: Task[], f: Filters, now = currentDateTime()) {
  const q = f.q.trim().toLowerCase();
  return tasks.filter(
    (t) =>
      (f.situation === "Semua" || t.situation === f.situation) &&
      (!f.sources.length || f.sources.includes(t.source)) &&
      (f.team === "Semua" ||
        teamOf(t.pic) === f.team ||
        (t.pic.startsWith("Pengelola Kanal") && f.team === "Tim Distribusi")) &&
      (!f.statuses.length || f.statuses.includes(effectiveStatus(t, now))) &&
      (!q || `${t.title} ${t.pic} ${t.kind} ${t.situation}`.toLowerCase().includes(q)),
  );
}

const MONTHS = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"];
export const fmtDue = (iso: string | null) => {
  if (!iso) return "Belum dijadwalkan";
  const [d, t] = iso.split("T");
  const [, m, day] = d!.split("-");
  return `${Number(day)} ${MONTHS[Number(m) - 1]} ${t}`;
};

/** Workflow-derived and user-created task notifications for the global bell. */
export function taskNotifications(tasks: Task[], now = currentDateTime()) {
  const out: { id: string; text: string; title: string }[] = [];
  for (const t of tasks) {
    const st = effectiveStatus(t, now);
    if (st === "Terlambat")
      out.push({
        id: t.id,
        text:
          t.source === "Distribusi News"
            ? "Pekerjaan News melewati tenggat"
            : "Tugas melewati tenggat",
        title: t.title,
      });
    else if (st === "Menunggu" && t.source === "Persetujuan")
      out.push({ id: t.id, text: "Persetujuan menunggu keputusan", title: t.title });
    else if (st === "Perlu Tindakan")
      out.push({ id: t.id, text: "Pekerjaan membutuhkan revisi", title: t.title });
    else if (t.source === "Manual" && t.id.startsWith("man:new"))
      out.push({ id: t.id, text: "Anda mendapat tugas baru", title: t.title });
  }
  return out.slice(0, 6);
}
