export class TaskRecord {
  id: string = '';
  title: string = '';
  detail: string = '';
  category: string = '学习';
  date: string = '';
  time: string = '18:00';
  duration: number = 25;
  done: boolean = false;
  projectId: string = '';
  courseId: string = '';
  owner: string = '我';
  createdAt: number = 0;
}
export class CourseRecord {
  id: string = '';
  title: string = '';
  detail: string = '';
  color: string = '#EAF0E6';
}
export class NoteRecord {
  id: string = '';
  courseId: string = '';
  title: string = '';
  content: string = '';
  kind: string = '笔记';
  nextReview: string = '';
  reviewLevel: number = 0;
  createdAt: number = 0;
}
export class ProjectRecord {
  id: string = '';
  title: string = '';
  detail: string = '';
  deadline: string = '';
  // 本地阶段仅有当前用户，不伪造其他在线成员。
  members: string[] = ['我'];
}
export class JournalRecord {
  id: string = '';
  title: string = '';
  content: string = '';
  mood: string = '平静';
  date: string = '';
  createdAt: number = 0;
  photoPath: string = '';
}
export class AttachmentRecord {
  id: string = '';
  courseId: string = '';
  title: string = '';
  path: string = '';
  mimeType: string = '';
  size: number = 0;
  createdAt: number = 0;
}
export class PlaceRecord {
  id: string = '';
  title: string = '';
  detail: string = '';
  visited: boolean = false;
}
export class FocusRecord {
  id: string = '';
  taskId: string = '';
  title: string = '';
  seconds: number = 0;
  date: string = '';
  completed: boolean = false;
}
export class FocusSession {
  id: string = '';
  taskId: string = '';
  title: string = '给自己一段专注时间';
  totalSeconds: number = 1500;
  remainingSeconds: number = 1500;
  endAt: number = 0;
  running: boolean = false;
}
export class FormRegistration {
  id: string = '';
}
export class CardSnapshot {
  title: string = '今天，慢慢来';
  subtitle: string = '打开轻笺，写下今天的第一件事';
  count: string = '0 项待办';
}
export class EditorResult {
  title: string = '';
  detail: string = '';
  date: string = '';
  time: string = '18:00';
  category: string = '学习';
  relatedId: string = '';
}
