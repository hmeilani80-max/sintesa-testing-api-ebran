import { describe, expect, it } from "vitest";
import type { StrategyTask } from "@/features/strategi/data";
import { buildBriefFromStrategyTasks, mapStrategyTasksToOutputs } from "./strategy-task-mapping";

const task = (id: string, type: string): StrategyTask => ({ id, title: "Task " + id, type, platforms: ["News"], count: "1 item", focus: "Berbasis fakta.", priority: "Sedang" });

describe("Strategi → Aksi task mapping", () => {
  it.each([
    ["News Article", "News Article"], ["Press Release", "News Article"], ["FAQ", "News Article"], ["Source Article", "News Article"],
    ["Vertical Video", "Video Pendek"], ["Carousel", "Carousel"], ["Visual", "Infografis"], ["Visual Explainer", "Infografis"],
    ["Visual Card", "Infografis"], ["Visual Summary", "Carousel"],
  ])("maps %s to %s", (type, expected) => {
    const result = mapStrategyTasksToOutputs([task("1", type)]);
    expect(result.groups).toHaveLength(1); expect(result.groups[0]?.outputType).toBe(expected); expect(result.unsupported).toHaveLength(0);
  });
  it("retains unsupported tasks instead of silently dropping them", () => {
    const result = mapStrategyTasksToOutputs([task("1", "Social Post"), task("2", "Rapid Update"), task("3", "Thread")]);
    expect(result.groups).toHaveLength(0); expect(result.unsupported.map((item) => item.id)).toEqual(["1", "2", "3"]);
  });
  it("groups News tasks and preserves every source task id", () => {
    const result = mapStrategyTasksToOutputs([task("1", "News Article"), task("2", "Press Release"), task("3", "FAQ")]);
    expect(result.groups).toHaveLength(1); expect(result.groups[0]?.taskIds).toEqual(["1", "2", "3"]);
  });
  it("adds task focus, count, priority and channels to the production brief", () => {
    const result = buildBriefFromStrategyTasks({ theme: "Tema", message: "Pesan", points: [], style: [], channels: ["X"] },
      [{ ...task("1", "Vertical Video"), platforms: ["TikTok"], count: "2 video", priority: "Tinggi", focus: "Klarifikasi" }]);
    expect(result.points[0]).toContain("2 video"); expect(result.points[0]).toContain("prioritas Tinggi");
    expect(result.points[0]).toContain("Klarifikasi"); expect(result.channels).toEqual(["X", "TikTok"]);
  });
});