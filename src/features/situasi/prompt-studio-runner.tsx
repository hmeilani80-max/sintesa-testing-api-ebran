import { useState } from "react";
import { AlertCircle, Loader2, Play, ShieldCheck } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { supabase } from "@/integrations/supabase/client";

const DEFAULT_SOURCE = JSON.stringify({
  title: "",
  content: "",
  source_url: "",
  published_at: "",
  profile_location: "",
  topic_slug: "",
}, null, 2);

export function SituationExtractionRunner() {
  const [sourceJson, setSourceJson] = useState(DEFAULT_SOURCE);
  const [result, setResult] = useState<unknown>(null);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  async function run() {
    setBusy(true);
    setError(null);
    setResult(null);
    let source_data: unknown;
    try {
      source_data = JSON.parse(sourceJson);
    } catch {
      setError("JSON sumber tidak valid.");
      setBusy(false);
      return;
    }
    const { data, error: invokeError } = await supabase.functions.invoke("situasi-ai-extract", {
      body: { stage_key: "extract", source_data },
    });
    if (invokeError) setError(invokeError.message);
    else if (data?.error) setError(String(data.error));
    else setResult(data);
    setBusy(false);
  }

  return (
    <section className="space-y-3 rounded-lg border border-primary/25 p-3">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div>
          <h4 className="flex items-center gap-2 text-sm font-semibold"><Play className="size-4 text-primary" /> Uji backend · Ekstraksi fakta</h4>
          <p className="mt-1 text-[11px] text-muted-foreground">Memakai prompt versi aktif yang telah disetujui. Masukkan payload sumber aktual; fungsi tidak menyimpan hasil dan tidak mengubah EWS.</p>
        </div>
        <Badge variant="outline">Extract saja</Badge>
      </div>
      <div className="rounded-md bg-muted/30 p-2 text-[11px] text-muted-foreground"><ShieldCheck className="mr-1 inline size-3.5" /> Output hanya hasil ekstraksi + provenance. Tidak ada akses tulis ke skor, bobot, ambang, atau level EWS.</div>
      <div>
        <Label htmlFor="situasi-extract-source" className="text-xs">Source data JSON</Label>
        <Textarea id="situasi-extract-source" value={sourceJson} onChange={(event) => setSourceJson(event.target.value)} rows={8} className="mt-1 font-mono text-[11px]" />
      </div>
      <Button size="sm" onClick={() => void run()} disabled={busy}>
        {busy ? <Loader2 className="size-3.5 animate-spin" /> : <Play className="size-3.5" />}
        Jalankan ekstraksi dengan prompt aktif
      </Button>
      {error && <p role="alert" className="flex items-start gap-2 text-xs text-destructive"><AlertCircle className="mt-0.5 size-3.5 shrink-0" />{error}</p>}
      {result && <pre className="max-h-96 overflow-auto rounded-md border bg-muted/20 p-3 text-[11px] leading-5">{JSON.stringify(result, null, 2)}</pre>}
    </section>
  );
}
