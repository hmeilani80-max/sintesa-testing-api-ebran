import { createFileRoute } from "@tanstack/react-router";
import { Database, Settings2, ShieldCheck, Users } from "lucide-react";
import { PageShell } from "@/components/page-shell";
export const Route = createFileRoute("/_authenticated/administrasi/")({
  head: () => ({
    meta: [
      { title: "Administrasi — SINTESA" },
      {
        name: "description",
        content: "Kerangka pengelolaan pengguna, akses, sumber data, dan konfigurasi SINTESA.",
      },
      { property: "og:title", content: "Administrasi — SINTESA" },
      { property: "og:description", content: "Administrasi sistem SINTESA." },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
    ],
  }),
  component: Administrasi,
});
function Administrasi() {
  const items = [
    { icon: Users, title: "Pengguna", copy: "Kelola akun dan status pengguna." },
    {
      icon: ShieldCheck,
      title: "Peran & Hak Akses",
      copy: "Atur akses menu sesuai tanggung jawab.",
    },
    { icon: Database, title: "Sumber Data", copy: "Lihat sumber informasi yang terhubung." },
    { icon: Settings2, title: "Konfigurasi Sistem", copy: "Pengaturan dasar lingkungan SINTESA." },
  ];
  return (
    <PageShell
      eyebrow="Sistem"
      title="Administrasi"
      description="Pengaturan dasar pengguna, akses, sumber data, dan konfigurasi sistem untuk kebutuhan prototype."
    >
      <div className="grid gap-3 md:grid-cols-2">
        {items.map(({ icon: Icon, title, copy }) => (
          <div
            key={title}
            className="flex min-h-32 items-start gap-4 rounded-lg border border-border bg-card p-5"
          >
            <span className="grid size-10 shrink-0 place-items-center rounded-md bg-secondary text-primary">
              <Icon className="size-5" />
            </span>
            <div>
              <h2 className="text-sm font-semibold">{title}</h2>
              <p className="mt-2 text-sm text-muted-foreground">{copy}</p>
              <span className="mt-4 block text-[10px] font-semibold uppercase text-muted-foreground">
                Skeleton POC
              </span>
            </div>
          </div>
        ))}
      </div>
    </PageShell>
  );
}
