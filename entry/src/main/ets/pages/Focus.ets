import { common } from '@kit.AbilityKit';
import { router, promptAction } from '@kit.ArkUI';
import { Theme } from '../common/Theme';
import { clock, dateKey, uid } from '../common/DateUtils';
import { remainingAt } from '../common/TaskRules';
import { Repository } from '../data/Repository';
import { FocusSession, FocusRecord } from '../model/Models';

class FocusParams { taskId: string = ''; title: string = ''; }

@Entry
@Component
struct Focus {
  @State session: FocusSession = new FocusSession();
  @State ready: boolean = false;
  @State saving: boolean = false;
  @State error: string = '';
  private timer: number = -1;

  aboutToAppear(): void { this.load(); }
  onPageShow(): void { if (this.ready) { this.startTicker(); } }
  onPageHide(): void { this.stopTicker(); }
  aboutToDisappear(): void { this.stopTicker(); }

  private async load(): Promise<void> {
    try {
      await Repository.shared().open(this.getUIContext().getHostContext() as common.UIAbilityContext);
      const stored = await Repository.shared().all<FocusSession>('focus_session');
      if (stored.length > 0) { this.session = stored[0]; }
      else {
        const params = router.getParams() as FocusParams;
        const session = new FocusSession(); session.id = uid();
        session.taskId = params?.taskId || ''; session.title = params?.title || session.title;
        this.session = session;
      }
      this.ready = true; this.startTicker();
    } catch { this.error = '无法读取专注记录，请返回重试。'; }
  }

  private startTicker(): void {
    this.stopTicker(); this.tick();
    this.timer = setInterval(() => this.tick(), 500);
  }
  private stopTicker(): void { if (this.timer !== -1) { clearInterval(this.timer); this.timer = -1; } }
  private tick(): void {
    if (!this.session.running || this.saving) { return; }
    this.session = this.copySession(remainingAt(this.session.endAt, Date.now()), true);
    if (this.session.remainingSeconds <= 0) { this.finish(true); }
  }
  private copySession(remaining: number, running: boolean): FocusSession {
    const next = new FocusSession();
    next.id = this.session.id; next.taskId = this.session.taskId; next.title = this.session.title;
    next.totalSeconds = this.session.totalSeconds; next.remainingSeconds = remaining;
    next.endAt = this.session.endAt; next.running = running;
    return next;
  }
  private async toggle(): Promise<void> {
    if (!this.ready || this.saving) { return; }
    this.saving = true;
    const previous = this.copySession(this.session.remainingSeconds, this.session.running);
    const remaining = this.session.running ? remainingAt(this.session.endAt, Date.now()) : this.session.remainingSeconds;
    const next = this.copySession(remaining, !this.session.running);
    if (next.running) { next.endAt = Date.now() + remaining * 1000; }
    try {
      await Repository.shared().put<FocusSession>('focus_session', 'current', next);
      this.session = next;
    } catch { this.session = previous; promptAction.showToast({ message: '专注状态保存失败，请重试' }); }
    finally { this.saving = false; }
  }
  private async finish(completed: boolean): Promise<void> {
    if (this.saving || !this.ready) { return; }
    this.saving = true; this.stopTicker();
    const remaining = this.session.running ? remainingAt(this.session.endAt, Date.now()) : this.session.remainingSeconds;
    try {
      const record = new FocusRecord(); record.id = this.session.id; record.taskId = this.session.taskId;
      record.title = this.session.title; record.date = dateKey(); record.completed = completed;
      record.seconds = completed ? this.session.totalSeconds : Math.max(0, this.session.totalSeconds - remaining);
      // 以 session.id 幂等写入，进程中断后重复恢复不会重复计入统计。
      if (record.seconds > 0) { await Repository.shared().put<FocusRecord>('focus', record.id, record); }
      await Repository.shared().remove('focus_session', 'current');
      this.ready = false;
      promptAction.showToast({ message: completed ? '又完成一段专注，给自己一点掌声。' : '这段专注已记录，休息一下吧。' });
      router.back();
    } catch {
      promptAction.showToast({ message: '记录保存失败，请重试' });
      this.saving = false; this.startTicker();
    }
  }
  private async endEarly(): Promise<void> {
    const result = await promptAction.showDialog({ title: '结束本次专注？', message: '已专注的时间会保留在统计中。',
      buttons: [{ text: '继续专注', color: Theme.green }, { text: '结束并记录', color: Theme.orange }] });
    if (result.index === 1) { await this.finish(false); }
  }
  private choose(minutes: number): void {
    if (this.session.running || this.session.remainingSeconds !== this.session.totalSeconds || this.saving) { return; }
    const next = this.copySession(minutes * 60, false); next.totalSeconds = minutes * 60; this.session = next;
  }
  build() {
    Column() {
      Row() {
        Button('‹ 返回').fontSize(13).fontColor(Theme.green).backgroundColor(Color.Transparent).onClick(() => router.back())
        Blank()
        Text('QINGJIAN / FOCUS').fontSize(10).fontColor(Theme.muted).letterSpacing(2)
      }.width('100%').margin({ bottom: 40 })
      Text('把这一刻，交给眼前的事').fontSize(25).fontWeight(FontWeight.Bold).fontColor(Theme.ink).textAlign(TextAlign.Center)
      Text(this.session.title).fontSize(14).fontColor(Theme.muted).margin({ top: 15, bottom: 35 }).maxLines(2)
      if (this.error !== '') {
        Text(this.error).fontSize(13).fontColor(Theme.orange)
      }
      Stack() {
        Progress({ value: this.session.totalSeconds - this.session.remainingSeconds, total: this.session.totalSeconds, type: ProgressType.Ring })
          .width(250).height(250).color(Theme.green).backgroundColor('#E6E8DC').style({ strokeWidth: 7 })
        Column({ space: 13 }) {
          Text(clock(this.session.remainingSeconds)).fontSize(53).fontColor(Theme.green).fontWeight(FontWeight.Light)
          Text(this.session.running ? '专注进行中' : '准备好，慢慢开始').fontSize(12).fontColor(Theme.muted)
        }
      }.margin({ bottom: 30 })
      Row({ space: 12 }) {
        ForEach([25, 45, 60], (minutes: number) => {
          Button(`${minutes} 分钟`).fontSize(12).height(35)
            .fontColor(this.session.totalSeconds === minutes * 60 ? '#FFFFFF' : Theme.green)
            .backgroundColor(this.session.totalSeconds === minutes * 60 ? Theme.green : '#EAF0E6')
            .enabled(!this.session.running && this.session.remainingSeconds === this.session.totalSeconds && !this.saving)
            .onClick(() => this.choose(minutes))
        }, (minutes: number) => String(minutes))
      }.margin({ bottom: 30 })
      Button(this.session.running ? '暂停一下' : '开始 / 继续专注').height(52).width('85%').fontSize(15)
        .backgroundColor(Theme.green).enabled(this.ready && !this.saving).onClick(() => this.toggle())
      Button('结束并记录').height(43).fontSize(12).fontColor(Theme.muted).backgroundColor(Color.Transparent)
        .margin({ top: 10 }).enabled(this.ready && !this.saving).onClick(() => this.endEarly())
      Blank()
      Text('离开后继续计时，返回时恢复进度。\n当前版本尚未提供系统结束提醒。').fontSize(10).fontColor(Theme.muted)
        .textAlign(TextAlign.Center).lineHeight(19).margin({ top: 20, bottom: 18 })
    }.width('100%').height('100%').padding({ top: 22, bottom: 20, left: 22, right: 22 }).backgroundColor(Theme.background)
  }
}
