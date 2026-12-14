export type PromptVersion = {
  id: string;
  stage_key: string;
  stage_title: string;
  version_no: number;
  prompt_text: string;
  metadata: Record<string, unknown>;
  created_by: string;
  created_at: string;
};
export type PromptApproval = {
  id: string;
  version_id: string;
  decision: "approved" | "rejected";
  reviewer_id: string;
  note: string | null;
  reviewed_at: string;
};
export type PromptStage = {
  id: string;
  title: string;
  group: string;
  purpose: string;
  inputs: string[];
  outputs: string[];
  guardrails: string[];
  prompt: string;
};
