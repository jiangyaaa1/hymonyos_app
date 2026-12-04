import { Theme } from '../common/Theme';
import { dateKey, dateLabel } from '../common/DateUtils';
import { selectTasks } from '../common/TaskRules';
import { TaskRecord, FocusRecord, ProjectRecord } from '../model/Models';
import { PageHeading, SectionTitle, EmptyState, TaskRow } from '../components/Shared';

@Component
export struct TodayView {
  @Prop tasks: TaskRecord[] = [];
  @Prop projects: ProjectRecord[] = [];
  @Prop focuses: FocusRecord[] = [];
  @State filter: string = '今天';
  onAdd: () => void = () => {};
  onToggle: (task: TaskRecord) => void = () => {};
  onOpen: (task: TaskRecord) => void = () => {};
  onFocus: (task: TaskRecord) => void = () => {};
  onQuickFocus: () => void = () => {};
  onJournal: () => void = () => {};

  private visibleTasks(): TaskRecord[] {
    return selectTasks(this.tasks, this.filter, dateKey());
  }
  private done(): number { return this.tasks.filter((t: TaskRecord) => t.date === dateKey() && t.done).length; }
  private todayCount(): number { return this.tasks.filter((t: TaskRecord) => t.date === dateKey()).length; }
  private minutes(): number {
    return Math.floor(this.focuses.filter((f: FocusRecord) => f.date === dateKey())
      .reduce((total: number, f: FocusRecord) => total + f.seconds, 0) / 60);
  }
  private projectTitle(id: string): string {
    const project = this.projects.find((p: ProjectRecord) => p.id === id);
    return project === undefined ? '' : project.title;
  }
  build() {
    Scroll() {
      Column() {
        PageHeading({ title: '今天，也从容一点', subtitle: dateLabel(), onAction: this.onAdd })
        Row() {
          Column({ space: 13 }) {
            Text('把日子写成喜欢的样子').fontSize(21).fontWeight(FontWeight.Bold).fontColor(Theme.green).lineHeight(31)
            Text('一件件完成，一点点靠近。').fontSize(12).fontColor('#70836D')
            Row({ space: 5 }) {
              Text(`${this.done()}`).fontSize(26).fontWeight(FontWeight.Bold).fontColor(Theme.green)
              Text(`/ ${this.todayCount()} 项今日任务已完成`).fontSize(11).fontColor('#70836D').margin({ top: 7 })
            }
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          Image($r('app.media.hero_books')).width(106).height(122)
        }.width('100%').padding(22).backgroundColor('#EAF0E3').borderRadius(Theme.radius).margin({ bottom: 18 })
        Row({ space: 12 }) {
          Row({ space: 12 }) {
            Image($r('app.media.icon_focus')).width(28).height(28)
            Column({ space: 5 }) {
              Text('进入专注').fontSize(14).fontWeight(FontWeight.Medium).fontColor(Theme.ink)
              Text(`今天已专注 ${this.minutes()} 分钟`).fontSize(10).fontColor(Theme.muted)
            }.alignItems(HorizontalAlign.Start)
          }.layoutWeight(1).padding(17).backgroundColor(Theme.paper).borderRadius(18).onClick(() => this.onQuickFocus())
          Row({ space: 10 }) {
            Text('☀').fontSize(25).fontColor(Theme.orange)
            Column({ space: 5 }) {
              Text('记录心情').fontSize(14).fontWeight(FontWeight.Medium).fontColor(Theme.ink)
              Text('留住今天的小确幸').fontSize(10).fontColor(Theme.muted)
            }.alignItems(HorizontalAlign.Start)
          }.layoutWeight(1).padding(17).backgroundColor(Theme.paper).borderRadius(18).onClick(() => this.onJournal())
        }.margin({ bottom: 22 }).width('100%')
        SectionTitle({ title: '我的待办', caption: `${this.visibleTasks().filter((t: TaskRecord) => !t.done).length} 项未完成` })
        Row({ space: 10 }) {
          ForEach(['今天', '全部', '小组'], (name: string) => {
            Button(name).height(33).fontSize(12).fontColor(this.filter === name ? '#FFFFFF' : Theme.muted)
              .backgroundColor(this.filter === name ? Theme.green : '#EEEDE5').padding({ left: 19, right: 19 })
              .onClick(() => this.filter = name)
          }, (name: string) => name)
        }.width('100%').margin({ bottom: 16 })
        if (this.visibleTasks().length === 0) {
          EmptyState({ title: '给今天留一点期待', detail: '作业、复习，或是一件生活小事。', action: '写下第一件事', onAction: this.onAdd })
        }
        ForEach(this.visibleTasks(), (task: TaskRecord) => {
          TaskRow({ task: task, projectName: this.projectTitle(task.projectId), onToggle: this.onToggle,
            onOpen: this.onOpen, onFocus: this.onFocus })
        }, (task: TaskRecord) => JSON.stringify(task))
        Text('不用一下子做好所有事。\n今天的你，已经在向前了。').fontSize(11).fontColor(Theme.muted)
          .textAlign(TextAlign.Center).lineHeight(21).margin({ top: 26, bottom: 20 })
      }.width('100%').padding({ left: 22, right: 22, top: 28, bottom: 20 })
    }.scrollBar(BarState.Off).width('100%').height('100%')
  }
}
