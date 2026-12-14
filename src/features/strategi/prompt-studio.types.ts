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
export type StrategyPromptStageKey = "context" | "research" | "approach" | "messaging" | "response" | "action_plan";
export type StrategyAiRunRecord = {
  id: string; stage_key: StrategyPromptStageKey; prompt_version_id: string; provider: "Gemini"; model: "gemini-2.5-flash"; result: Record<string, unknown>; review_status: "needs_review" | "accepted" | "rejected"; created_at: string;
};
export type PromptStage = {
  id: StrategyPromptStageKey;
  title: string;
  group: string;
  purpose: string;
  inputs: string[];
  outputs: string[];
  guardrails: string[];
  prompt: string;
};
