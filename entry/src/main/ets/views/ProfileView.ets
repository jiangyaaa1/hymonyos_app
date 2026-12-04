import { Theme } from '../common/Theme';
import { TaskRecord, FocusRecord, JournalRecord } from '../model/Models';
import { PageHeading, SectionTitle } from '../components/Shared';

@Component
export struct ProfileView {
  @Prop tasks: TaskRecord[] = [];
  @Prop focuses: FocusRecord[] = [];
  @Prop journals: JournalRecord[] = [];
  onCards: () => void = () => {};
  onPrivacy: () => void = () => {};
  onBackup: () => void = () => {};
  onAbout: () => void = () => {};

  @Builder
  private Statistic(value: string, label: string) {
    Column({ space: 8 }) {
      Text(value).fontSize(25).fontWeight(FontWeight.Bold).fontColor(Theme.green)
      Text(label).fontSize(11).fontColor(Theme.muted)
    }.layoutWeight(1)
  }
  @Builder
  private Setting(title: string, detail: string, icon: Resource, action: () => void) {
    Row({ space: 13 }) {
      Image(icon).width(23).height(23)
      Column({ space: 6 }) {
        Text(title).fontSize(14).fontColor(Theme.ink)
        Text(detail).fontSize(10).fontColor(Theme.muted)
      }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      Text('›').fontSize(23).fontColor('#AEADA0')
    }.width('100%').padding({ top: 20, bottom: 20, left: 18, right: 18 }).onClick(action)
  }
  build() {
    Scroll() {
      Column() {
        PageHeading({ title: '和自己，好好相处', subtitle: '每一份小小的坚持，都算数。', action: 'i', onAction: this.onAbout })
        Row({ space: 17 }) {
          Image($r('app.media.app_icon')).width(64).height(64).borderRadius(21)
          Column({ space: 9 }) {
            Text('轻笺同学').fontSize(22).fontWeight(FontWeight.Bold).fontColor(Theme.ink)
            Text('我的日常，由自己慢慢书写。').fontSize(12).fontColor(Theme.muted)
            Text('本地个人空间').fontSize(10).fontColor(Theme.green)
          }.alignItems(HorizontalAlign.Start)
        }.width('100%').padding(22).backgroundColor(Theme.paper).borderRadius(24).margin({ bottom: 16 })
        Row() {
          this.Statistic(`${this.tasks.filter((t: TaskRecord) => t.done).length}`, '完成任务')
          this.Statistic(`${Math.floor(this.focuses.reduce((sum: number, f: FocusRecord) => sum + f.seconds, 0) / 60)}`, '专注分钟')
          this.Statistic(`${this.journals.length}`, '生活小笺')
        }.width('100%').padding({ top: 23, bottom: 23 }).backgroundColor(Theme.greenSoft).borderRadius(22).margin({ bottom: 25 })
        SectionTitle({ title: '我的偏好', caption: '安心，才自在' })
        Column() {
          this.Setting('桌面卡片', '把今日待办，放在看得见的地方', $r('app.media.icon_today'), this.onCards)
          Divider().color(Theme.line).margin({ left: 18, right: 18 })
          this.Setting('隐私与数据', '日记私密，资料按需分享', $r('app.media.icon_lock'), this.onPrivacy)
          Divider().color(Theme.line).margin({ left: 18, right: 18 })
          this.Setting('备份与恢复', '了解当前版本的数据保存方式', $r('app.media.icon_note'), this.onBackup)
        }.width('100%').backgroundColor(Theme.paper).borderRadius(22)
        Text('轻笺 QINGJIAN').fontSize(14).fontColor(Theme.green).letterSpacing(3).margin({ top: 42 })
        Text('让每一天，有条不紊。').fontSize(11).fontColor(Theme.muted).margin({ top: 9, bottom: 10 })
        Text('原生 HarmonyOS · 设计开发版 0.1.0').fontSize(10).fontColor('#AAA99D').margin({ bottom: 20 })
      }.width('100%').padding({ left: 22, right: 22, top: 28, bottom: 22 })
    }.width('100%').height('100%').scrollBar(BarState.Off)
  }
}
