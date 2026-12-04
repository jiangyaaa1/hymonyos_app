import { formBindingData, formProvider } from '@kit.FormKit';
import { Repository } from '../data/Repository';
import { CardSnapshot, FormRegistration, TaskRecord } from '../model/Models';
import { dateKey } from '../common/DateUtils';
import { selectTasks } from '../common/TaskRules';

export class CardService {
  static async snapshot(): Promise<CardSnapshot> {
    const tasks = await Repository.shared().all<TaskRecord>('task');
    const pending = selectTasks(tasks, '今天', dateKey()).filter((task: TaskRecord) => !task.done);
    const snapshot = new CardSnapshot();
    snapshot.count = `${pending.length} 项待办`;
    if (pending.length > 0) {
      snapshot.title = pending[0].title;
      snapshot.subtitle = `${pending[0].date.slice(5)} · ${pending[0].time}  /  点击查看今日安排`;
    } else {
      snapshot.title = '给今天，留一点期待';
      snapshot.subtitle = '写下一件小事，从容地开始。';
    }
    return snapshot;
  }

  static async refresh(): Promise<void> {
    const forms = await Repository.shared().all<FormRegistration>('form');
    if (forms.length === 0) { return; }
    const snapshot = await CardService.snapshot();
    for (const form of forms) {
      try { await formProvider.updateForm(form.id, formBindingData.createFormBindingData(snapshot)); }
      catch { console.warn('轻笺桌面卡片暂未刷新，将在下次更新重试'); }
    }
  }
}
