import { Theme } from '../common/Theme';
import { TaskRecord } from '../model/Models';

@Component
export struct PageHeading {
  @Prop eyebrow: string = 'QINGJIAN / 每一天，都值得认真';
  @Prop title: string = '今天';
  @Prop subtitle: string = '';
  @Prop action: string = '+';
  onAction: () => void = () => {};
  build() {
    Column({ space: 8 }) {
      Text(this.eyebrow).fontSize(10).fontColor(Theme.muted).letterSpacing(1.5)
      Row() {
        Text(this.title).fontSize(32).fontWeight(FontWeight.Bold).fontColor(Theme.ink).layoutWeight(1)
        Button(this.action).fontSize(23).fontColor(Theme.ink).backgroundColor('#EEEDE5')
          .width(44).height(44).borderRadius(16).onClick(() => this.onAction())
          .accessibilityText(`新增${this.title}内容`)
      }.width('100%')
      Text(this.subtitle).fontSize(13).fontColor(Theme.muted)
    }.alignItems(HorizontalAlign.Start).width('100%').margin({ bottom: 24 })
  }
}

@Component
export struct SectionTitle {
  @Prop title: string = '';
  @Prop caption: string = '';
  build() {
    Row() {
      Text(this.title).fontSize(18).fontWeight(FontWeight.Bold).fontColor(Theme.ink).layoutWeight(1)
      Text(this.caption).fontSize(11).fontColor(Theme.muted)
    }.width('100%').margin({ top: 8, bottom: 14 })
  }
}

@Component
export struct Tag {
  @Prop text: string = '';
  @Prop color: string = Theme.green;
  @Prop background: string = Theme.greenSoft;
  build() {
    Text(this.text).fontSize(10).fontColor(this.color).maxLines(1)
      .padding({ left: 9, right: 9, top: 5, bottom: 5 }).backgroundColor(this.background).borderRadius(7)
  }
}

@Component
export struct EmptyState {
  @Prop title: string = '这里还没有内容';
  @Prop detail: string = '从一件小事开始，慢慢来。';
  @Prop action: string = '添加第一项';
  onAction: () => void = () => {};
  build() {
    Column({ space: 12 }) {
      Image($r('app.media.empty_note')).width(80).height(76).margin({ bottom: 4 })
      Text(this.title).fontSize(16).fontWeight(FontWeight.Medium).fontColor(Theme.ink)
      Text(this.detail).fontSize(12).fontColor(Theme.muted).textAlign(TextAlign.Center)
      Button(this.action).fontSize(12).height(36).fontColor(Theme.green).backgroundColor(Theme.greenSoft)
        .margin({ top: 6 }).onClick(() => this.onAction())
    }.width('100%').padding(28).backgroundColor(Theme.paper).borderRadius(Theme.radius)
  }
}

@Component
export struct TaskRow {
  @Prop task: TaskRecord = new TaskRecord();
  @Prop projectName: string = '';
  onToggle: (task: TaskRecord) => void = () => {};
  onOpen: (task: TaskRecord) => void = () => {};
  onFocus: (task: TaskRecord) => void = () => {};
  build() {
    Row({ space: 12 }) {
      Button(this.task.done ? '✓' : '').width(25).height(25).borderRadius(9)
        .fontSize(14).fontColor('#FFFFFF').backgroundColor(this.task.done ? Theme.green : '#FFFFFF')
        .border({ width: this.task.done ? 0 : 1.5, color: '#DCDDD3' })
        .onClick(() => this.onToggle(this.task)).accessibilityText(this.task.done ? '标记为未完成' : '完成任务')
      Column({ space: 9 }) {
        Text(this.task.title).fontSize(15).fontWeight(FontWeight.Medium)
          .fontColor(this.task.done ? Theme.muted : Theme.ink).maxLines(2)
          .decoration({ type: this.task.done ? TextDecorationType.LineThrough : TextDecorationType.None })
        Row({ space: 7 }) {
          Tag({ text: this.task.category, color: this.task.projectId ? Theme.orange : Theme.green,
            background: this.task.projectId ? Theme.orangeSoft : Theme.greenSoft })
          Text(this.projectName ? this.projectName : `${this.task.date.slice(5)} · ${this.task.time}`)
            .fontSize(10).fontColor(Theme.muted).maxLines(1).layoutWeight(1)
        }.width('100%')
      }.alignItems(HorizontalAlign.Start).layoutWeight(1).onClick(() => this.onOpen(this.task))
      if (!this.task.done) {
        Button('▶').fontSize(11).fontColor(Theme.orange).backgroundColor('#FAF1E9')
          .width(32).height(32).onClick(() => this.onFocus(this.task)).accessibilityText('为这项任务开始专注')
      }
    }.width('100%').padding(17).backgroundColor(Theme.paper).borderRadius(18).margin({ bottom: 10 })
  }
}
