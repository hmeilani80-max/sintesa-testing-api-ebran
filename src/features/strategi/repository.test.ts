import { beforeEach, describe, expect, it, vi } from "vitest";

const { getUserMock, rpcMock, orderMock } = vi.hoisted(() => ({
  getUserMock: vi.fn(),
  rpcMock: vi.fn(),
  orderMock: vi.fn(),
}));

vi.mock("@/integrations/supabase/client", () => ({
  supabase: {
    auth: { getUser: getUserMock },
    rpc: rpcMock,
    from: vi.fn(() => ({
      select: vi.fn(() => ({ order: orderMock })),
    })),
  },
}));

import { loadStrategyHandoffs, saveStrategyHandoff } from "./repository";
import type { Strategy, StrategyTask } from "./data";

const strategy: Strategy = {
  slug: "strategy-hof", title: "Strategy HOF", source: "Input Manual",
  status: "Dalam Penyusunan", updated: "Baru saja", objective: "Objective",
  platforms: ["News"],
};
const tasks: StrategyTask[] = [{
  id: "task-1", title: "Article", type: "News Article", platforms: ["News"],
  count: "1 article", focus: "Verified facts", priority: "Tinggi",
}];

describe("Strategi handoff repository", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    getUserMock.mockResolvedValue({ data: { user: { id: "user-1" } }, error: null });
    rpcMock.mockResolvedValue({
      data: [{ handoff_id: "handoff-1", strategy_version: 3, created: true }],
      error: null,
    });
    orderMock.mockResolvedValue({
      data: [{
        id: "handoff-1", strategy_version: 3, handoff_status: "Diteruskan",
        tasks, metadata: { strategy_slug: "strategy-hof", title: "Strategy HOF" },
        created_at: "2026-12-14T00:00:00.000Z",
      }],
      error: null,
    });
  });

  it("persists a handoff and returns the server-assigned id and strategy version", async () => {
    await expect(saveStrategyHandoff(strategy, tasks)).resolves.toEqual({
      handoffId: "handoff-1", strategyVersion: 3, created: true,
    });
    expect(rpcMock).toHaveBeenCalledWith("persist_strategi_handoff", expect.objectContaining({
      p_strategy_slug: "strategy-hof", p_tasks: tasks,
    }));
  });

  it("restores handoff identity, task payload and version after reload", async () => {
    await expect(loadStrategyHandoffs()).resolves.toEqual([{
      handoffId: "handoff-1", strategySlug: "strategy-hof", strategyVersion: 3,
      title: "Strategy HOF", situationName: undefined, tasks,
      createdAt: "2026-12-14T00:00:00.000Z", status: "Diteruskan",
    }]);
  });
});
