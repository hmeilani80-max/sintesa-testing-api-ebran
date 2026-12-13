import type { StrategyTask } from "@/features/strategi/data";
import type { OutputType } from "./data";

export type StrategyTaskGroup = { outputType: OutputType; taskIds: string[]; taskTitles: string[]; tasks: StrategyTask[] };

const TASK_OUTPUT: Record<string, OutputType> = {
  "News Article": "News Article", "Press Release": "News Article", FAQ: "News Article", "Source Article": "News Article",
  "Vertical Video": "Video Pendek", Carousel: "Carousel", Visual: "Infografis", "Visual Explainer": "Infografis",
  "Visual Card": "Infografis", "Visual Summary": "Carousel",
};

export function mapStrategyTasksToOutputs(tasks: StrategyTask[]): { groups: StrategyTaskGroup[]; unsupported: StrategyTask[] } {
  const grouped = new Map<OutputType, StrategyTask[]>();
  const unsupported: StrategyTask[] = [];
  for (const task of tasks) {
    const outputType = TASK_OUTPUT[task.type];
    if (!outputType) { unsupported.push(task); continue; }
    grouped.set(outputType, [...(grouped.get(outputType) ?? []), task]);
  }
  return {
    groups: [...grouped].map(([outputType, groupedTasks]) => ({
      outputType, taskIds: groupedTasks.map((task) => task.id), taskTitles: groupedTasks.map((task) => task.title), tasks: groupedTasks,
    })),
    unsupported,
  };
}

export function buildBriefFromStrategyTasks(
  brief: { theme: string; message: string; points: string[]; style: string[]; audience?: string; region?: string; channels?: string[] },
  tasks: StrategyTask[],
) {
  return {
    ...brief,
    points: [...brief.points, ...tasks.map((task) => "Tugas " + task.title + " (" + task.type + "; " + task.count + "; prioritas " + task.priority + "): " + task.focus)],
    channels: [...new Set([...(brief.channels ?? []), ...tasks.flatMap((task) => task.platforms)])],
  };
}