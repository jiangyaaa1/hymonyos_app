import { Theme } from '../common/Theme';
import { projectProgress } from '../common/TaskRules';
import { ProjectRecord, TaskRecord } from '../model/Models';
import { PageHeading, SectionTitle, EmptyState, Tag, TaskRow } from '../components/Shared';

@Component
export struct GroupView {
  @Prop projects: ProjectRecord[] = [];
  @Prop tasks: TaskRecord[] = [];
  @State selectedId: string = '';
  onAddProject: () => void = () => {};
  onAddTask: (projectId: string) => void = () => {};
  onToggle: (task: TaskRecord) => void = () => {};
  onOpen: (task: TaskRecord) => void = () => {};
  onFocus: (task: TaskRecord) => void = () => {};
  onInvite: () => void = () => {};
  onAI: () => void = () => {};
  private projectTasks(id: string): TaskRecord[] { return this.tasks.filter((t: TaskRecord) => t.projectId === id); }
  private progress(id: string): number {
    return projectProgress(this.tasks, id);
  }
  build() {
    Scroll() {
      Column() {
        PageHeading({ title: '一起，做成一件事', subtitle: '共同的目标，让每一份努力都有回响。', onAction: this.onAddProject })
        Row({ space: 16 }) {
          Image($r('app.media.icon_group')).width(38).height(38)
          Column({ space: 6 }) {
            Text('碰一碰，邀请同行的人').fontSize(17).fontWeight(FontWeight.Bold).fontColor(Theme.green)
            Text('对方确认后加入，共享选中的内容').fontSize(11).fontColor('#70836D')
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          Text('↗').fontSize(24).fontColor(Theme.green)
        }.width('100%').padding(20).backgroundColor(Theme.greenSoft).borderRadius(24)
          .margin({ bottom: 15 }).onClick(() => this.onInvite())
        Text('本机项目空间 · 多人同步尚未连接').fontSize(10).fontColor(Theme.muted).width('100%').margin({ bottom: 22 })
        SectionTitle({ title: '我的项目', caption: `${this.projects.length} 个进行中的约定` })
        if (this.projects.length === 0) {
          EmptyState({ title: '从一个共同目标开始', detail: '课程报告、竞赛作品，或一次班级活动。', action: '创建项目', onAction: this.onAddProject })
        }
        ForEach(this.projects, (project: ProjectRecord) => {
          Column({ space: 15 }) {
            Row() {
              Tag({ text: '本地项目', background: Theme.lavender })
              Blank()
              Text(`${project.deadline.slice(5)} 截止`).fontSize(10).fontColor(Theme.muted)
            }.width('100%')
            Text(project.title).fontSize(20).fontWeight(FontWeight.Bold).fontColor(Theme.ink).width('100%')
            Text(project.detail || '把大目标，拆成可以完成的小步骤。').fontSize(12).fontColor(Theme.muted).width('100%').maxLines(2)
            Progress({ value: this.progress(project.id), total: 100, type: ProgressType.Linear })
              .color(Theme.green).backgroundColor('#F0F0E9').style({ strokeWidth: 5 }).width('100%')
            Row() {
              Text(`${this.projectTasks(project.id).filter((t: TaskRecord) => t.done).length} / ${this.projectTasks(project.id).length} 项已完成`)
                .fontSize(11).fontColor(Theme.muted).layoutWeight(1)
              Text(`${this.progress(project.id)}%`).fontSize(12).fontWeight(FontWeight.Bold).fontColor(Theme.green)
            }.width('100%')
            Row({ space: 10 }) {
              Button(this.selectedId === project.id ? '收起任务' : '查看任务').fontSize(12).height(35)
                .fontColor(Theme.green).backgroundColor(Theme.greenSoft)
                .onClick(() => this.selectedId = this.selectedId === project.id ? '' : project.id)
              Button('＋ 添加任务').fontSize(12).height(35).backgroundColor(Theme.green).onClick(() => this.onAddTask(project.id))
            }
          }.alignItems(HorizontalAlign.Start).width('100%').padding(22).backgroundColor(Theme.paper).borderRadius(24).margin({ bottom: 12 })
          if (this.selectedId === project.id) {
            ForEach(this.projectTasks(project.id), (task: TaskRecord) => {
              TaskRow({ task: task, onToggle: this.onToggle, onOpen: this.onOpen, onFocus: this.onFocus })
            }, (task: TaskRecord) => JSON.stringify(task))
            if (this.projectTasks(project.id).length === 0) {
              Text('还没有任务，先把目标拆成第一步。').fontSize(12).fontColor(Theme.muted).margin({ top: 8, bottom: 20 })
            }
          }
        }, (project: ProjectRecord) => `${project.id}-${this.progress(project.id)}-${this.projectTasks(project.id).length}`)
        Row() {
          Column({ space: 7 }) {
            Text('让 AI 帮忙理清思路').fontSize(15).fontWeight(FontWeight.Medium).fontColor(Theme.ink)
            Text('任务拆解 · 会议纪要 · 分工建议').fontSize(11).fontColor(Theme.muted)
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          Text('✦').fontSize(27).fontColor(Theme.orange)
        }.width('100%').padding(20).backgroundColor(Theme.orangeSoft).borderRadius(20).margin({ top: 15, bottom: 20 })
          .onClick(() => this.onAI())
      }.width('100%').padding({ left: 22, right: 22, top: 28, bottom: 22 })
    }.height('100%').width('100%').scrollBar(BarState.Off)
  }
}
