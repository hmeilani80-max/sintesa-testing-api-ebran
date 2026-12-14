import { createContext, useContext, useEffect, useMemo, useRef, useState, type ReactNode } from "react";
import { toast } from "sonner";

import { useAksi } from "./context";
import { deriveTasks, type Activity, type BaseStatus, type Note, type Task } from "./tugas";
import {
  emptyTaskWorkspaceState,
  loadTaskWorkspaceState,
  saveTaskWorkspaceState,
  type TaskWorkspaceState,
} from "./tugas.repository";

type Value = {
  tasks: Task[];
  addTask: (t: { title: string; pic: string; due: string; situation?: string | undefined; note?: string | undefined }) => string;
  setPic: (id: string, pic: string) => void;
  addNote: (id: string, text: string, author?: string) => void;
  setManualStatus: (id: string, status: BaseStatus) => void;
  persistenceReady: boolean;
};
const g = globalThis as unknown as { __sintesaTugasCtx?: React.Context<Value | undefined> };
const Ctx = g.__sintesaTugasCtx ?? (g.__sintesaTugasCtx = createContext<Value | undefined>(undefined));
const now = () => new Date().toLocaleString("id-ID", { dateStyle: "short", timeStyle: "short" });

/** Overlays durable workspace edits on tasks derived live from the Aksi workflow. */
export function TugasProvider({ children }: { children: ReactNode }) {
  const { productions, campaigns, orders } = useAksi();
  const [workspace, setWorkspace] = useState<TaskWorkspaceState>(emptyTaskWorkspaceState);
  const [persistenceReady, setPersistenceReady] = useState(false);
  const saveQueue = useRef<Promise<void>>(Promise.resolve());

  // Never write the empty client default before the existing workspace snapshot is loaded.
  useEffect(() => {
    let active = true;
    loadTaskWorkspaceState()
      .then((snapshot) => {
        if (!active) return;
        setWorkspace(snapshot);
        setPersistenceReady(true);
      })
      .catch((error: unknown) => {
        console.error("[Kalender & Tugas] Gagal memuat workspace:", error);
        toast.error("Data Kalender & Tugas gagal dimuat. Perubahan belum dapat disimpan.");
      });
    return () => { active = false; };
  }, []);

  // Serialize debounced snapshots so a slower earlier request cannot overwrite a newer one.
  useEffect(() => {
    if (!persistenceReady) return;
    const timer = window.setTimeout(() => {
      const snapshot = workspace;
      saveQueue.current = saveQueue.current
        .catch(() => undefined)
        .then(() => saveTaskWorkspaceState(snapshot))
        .catch((error: unknown) => {
          console.error("[Kalender & Tugas] Gagal menyimpan workspace:", error);
          toast.error("Perubahan Kalender & Tugas gagal disimpan. Periksa koneksi lalu coba lagi.");
        });
    }, 500);
    return () => window.clearTimeout(timer);
  }, [workspace, persistenceReady]);

  const tasks = useMemo(() => [...deriveTasks({ productions, campaigns, orders }), ...workspace.manual].map((task) => ({
    ...task,
    pic: workspace.pics[task.id] ?? task.pic,
    base: task.source === "Manual" ? workspace.statuses[task.id] ?? task.base : task.base,
    notes: [...task.notes, ...(workspace.notes[task.id] ?? [])],
    activity: [...task.activity, ...(workspace.acts[task.id] ?? [])],
  })), [productions, campaigns, orders, workspace]);

  const requireReady = () => {
    if (persistenceReady) return true;
    toast.error("Workspace belum berhasil dimuat. Muat ulang halaman sebelum mengubah tugas.");
    return false;
  };

  const value: Value = {
    tasks,
    persistenceReady,
    addTask: ({ title, pic, due, situation, note }) => {
      const id = `man:${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;
      if (!requireReady()) return id;
      const timestamp = now();
      const task: Task = {
        id, title, source: "Manual", kind: "Tugas Manual",
        situation: situation || "Tanpa situasi", pic, support: [], due,
        priority: "Normal", base: "Belum Dimulai",
        description: note || "Tugas manual di luar workflow sistem.",
        notes: note ? [{ at: timestamp, author: "Pengguna", text: note }] : [],
        activity: [{ at: timestamp, text: "Tugas manual dibuat oleh Pengguna" }],
      };
      setWorkspace((current) => ({ ...current, manual: [...current.manual, task] }));
      return id;
    },
    setPic: (id, pic) => {
      if (!requireReady()) return;
      const previous = tasks.find((task) => task.id === id)?.pic ?? "Belum Ditentukan";
      setWorkspace((current) => ({
        ...current,
        pics: { ...current.pics, [id]: pic },
        acts: { ...current.acts, [id]: [...(current.acts[id] ?? []), { at: now(), text: `PIC diubah dari ${previous} ke ${pic}` }] },
      }));
    },
    addNote: (id, text, author = "Pengguna") => {
      if (!requireReady()) return;
      setWorkspace((current) => ({
        ...current,
        notes: { ...current.notes, [id]: [...(current.notes[id] ?? []), { at: now(), author, text } satisfies Note] },
      }));
    },
    setManualStatus: (id, status) => {
      if (!requireReady()) return;
      setWorkspace((current) => ({
        ...current,
        statuses: { ...current.statuses, [id]: status },
        acts: { ...current.acts, [id]: [...(current.acts[id] ?? []), { at: now(), text: `Status diubah ke ${status}` } satisfies Activity] },
      }));
    },
  };

  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

export function useTugas() {
  const value = useContext(Ctx);
  if (!value) throw new Error("useTugas must be used within TugasProvider");
  return value;
}
