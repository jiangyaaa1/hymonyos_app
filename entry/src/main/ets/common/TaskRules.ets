import { TaskRecord } from '../model/Models';

export function selectTasks(tasks: TaskRecord[], filter: string, today: string): TaskRecord[] {
  return tasks.filter((task: TaskRecord) => {
    if (filter === '全部') { return true; }
    if (filter === '小组') { return task.projectId !== ''; }
    return task.date === today || (!task.done && task.date < today);
  }).sort((a: TaskRecord, b: TaskRecord) => {
    if (a.done !== b.done) { return a.done ? 1 : -1; }
    return `${a.date} ${a.time}`.localeCompare(`${b.date} ${b.time}`);
  });
}
export function projectProgress(tasks: TaskRecord[], projectId: string): number {
  const items = tasks.filter((task: TaskRecord) => task.projectId === projectId);
  return items.length === 0 ? 0 : Math.round(items.filter((task: TaskRecord) => task.done).length / items.length * 100);
}
export function remainingAt(endAt: number, now: number): number {
  return Math.max(0, Math.ceil((endAt - now) / 1000));
}
