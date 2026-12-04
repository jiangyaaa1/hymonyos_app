import { common } from '@kit.AbilityKit';
import { promptAction, router } from '@kit.ArkUI';
import { Theme } from '../common/Theme';
import { dateKey, validDate, validTime, nextReviewDate, uid } from '../common/DateUtils';
import { Repository } from '../data/Repository';
import { AttachmentRecord, CourseRecord, FocusRecord, JournalRecord, NoteRecord, PlaceRecord, ProjectRecord, TaskRecord } from '../model/Models';
import { CardService } from '../services/CardService';
import { FileService } from '../services/FileService';
import { TodayView } from '../views/TodayView';
import { StudyView } from '../views/StudyView';
import { GroupView } from '../views/GroupView';
import { LifeView } from '../views/LifeView';
import { ProfileView } from '../views/ProfileView';

@Entry
@Component
struct Index {
  @State tab: number = 0;
  @State ready: boolean = false;
  @State loadError: string = '';
  @State tasks: TaskRecord[] = [];
  @State courses: CourseRecord[] = [];
  @State notes: NoteRecord[] = [];
  @State attachments: AttachmentRecord[] = [];
  @State projects: ProjectRecord[] = [];
  @State journals: JournalRecord[] = [];
  @State places: PlaceRecord[] = [];
  @State focuses: FocusRecord[] = [];
  @State showEditor: boolean = false;
  @State saving: boolean = false;
  @State editor: string = 'task';
  @State editingId: string = '';
  @State formTitle: string = '';
  @State formDetail: string = '';
  @State formDate: string = dateKey();
  @State formTime: string = '18:00';
  @State formCategory: string = '学习';
  @State formRelation: string = '';
  @State formCourse: string = '';
  @State formPhoto: string = '';
  @State editorError: string = '';

  aboutToAppear(): void { this.initialize(); }
  onPageShow(): void { if (this.ready) { this.reload().catch(() => console.error('页面数据刷新失败')); } }

  private context(): common.UIAbilityContext { return this.getUIContext().getHostContext() as common.UIAbilityContext; }
  private async initialize(): Promise<void> {
    this.loadError = '';
    try { await Repository.shared().open(this.context()); await this.reload(); this.ready = true; }
    catch { this.loadError = '本地数据暂时无法打开，请重试。'; }
  }
  private async reload(): Promise<void> {
    try {
      this.tasks = await Repository.shared().all<TaskRecord>('task');
      this.courses = await Repository.shared().all<CourseRecord>('course');
      this.notes = await Repository.shared().all<NoteRecord>('note');
      this.attachments = await Repository.shared().all<AttachmentRecord>('attachment');
      this.projects = await Repository.shared().all<ProjectRecord>('project');
      this.journals = await Repository.shared().all<JournalRecord>('journal');
      this.places = await Repository.shared().all<PlaceRecord>('place');
      this.focuses = await Repository.shared().all<FocusRecord>('focus');
    } catch (error) { this.loadError = '读取数据失败，请重试。'; throw error; }
  }

  private openEditor(kind: string, relatedId: string = ''): void {
    this.editor = kind; this.editingId = ''; this.formTitle = ''; this.formDetail = '';
    this.formDate = dateKey(); this.formTime = '18:00'; this.formCategory = kind === 'journal' ? '平静' : '学习';
    this.formRelation = kind === 'task' ? relatedId : ''; this.formCourse = kind === 'note' || kind === 'flashcard' ? relatedId : '';
    this.formPhoto = ''; this.editorError = ''; this.showEditor = true;
  }
  private editTask(task: TaskRecord): void {
    this.openEditor('task', task.projectId); this.editingId = task.id; this.formTitle = task.title;
    this.formDetail = task.detail; this.formDate = task.date; this.formTime = task.time;
    this.formCategory = task.category; this.formCourse = task.courseId;
  }
  private editNote(note: NoteRecord): void {
    this.openEditor(note.kind === '知识卡片' ? 'flashcard' : 'note', note.courseId);
    this.editingId = note.id; this.formTitle = note.title; this.formDetail = note.content;
  }
  private editJournal(journal: JournalRecord): void {
    this.openEditor('journal'); this.editingId = journal.id; this.formTitle = journal.title;
    this.formDetail = journal.content; this.formCategory = journal.mood; this.formDate = journal.date;
    this.formPhoto = journal.photoPath;
  }
  private editorTitle(): string {
    if (this.editor === 'task') { return this.editingId ? '整理这件事' : '写下下一件事'; }
    if (this.editor === 'course') { return '为知识，留一个位置'; }
    if (this.editor === 'project') { return '一起，开始一个新目标'; }
    if (this.editor === 'journal') { return '把今天，轻轻留下'; }
    if (this.editor === 'place') { return '收藏下一次出发'; }
    return this.editor === 'flashcard' ? '把知识，变成一张卡片' : '写下自己的理解';
  }
  private async save(): Promise<void> {
    if (this.saving) { return; }
    this.editorError = '';
    if (this.formTitle.trim() === '') { this.editorError = '先写一个标题吧。'; return; }
    if (['task', 'project', 'journal'].includes(this.editor) && !validDate(this.formDate)) {
      this.editorError = '请选择有效日期。'; return;
    }
    if (this.editor === 'task' && !validTime(this.formTime)) { this.editorError = '请选择有效时间。'; return; }
    if ((this.editor === 'note' || this.editor === 'flashcard') && this.formDetail.trim() === '') {
      this.editorError = this.editor === 'flashcard' ? '为这张卡片写下答案。' : '先写一点笔记内容吧。'; return;
    }
    this.saving = true;
    const id = this.editingId || uid();
    try {
      if (this.editor === 'task') {
        const existing = this.tasks.find((t: TaskRecord) => t.id === id);
        const task = new TaskRecord(); task.id = id; task.title = this.formTitle.trim(); task.detail = this.formDetail.trim();
        task.category = this.formCategory; task.date = this.formDate; task.time = this.formTime;
        task.projectId = this.formRelation; task.courseId = this.formCourse;
        task.done = existing?.done || false; task.createdAt = existing?.createdAt || Date.now();
        await Repository.shared().put<TaskRecord>('task', id, task);
      } else if (this.editor === 'course') {
        const course = new CourseRecord(); course.id = id; course.title = this.formTitle.trim(); course.detail = this.formDetail.trim();
        const colors: string[] = [Theme.greenSoft, Theme.orangeSoft, Theme.lavender, '#F3EEDC'];
        course.color = colors[this.courses.length % colors.length];
        await Repository.shared().put<CourseRecord>('course', id, course);
      } else if (this.editor === 'project') {
        const project = new ProjectRecord(); project.id = id; project.title = this.formTitle.trim();
        project.detail = this.formDetail.trim(); project.deadline = this.formDate;
        await Repository.shared().put<ProjectRecord>('project', id, project);
      } else if (this.editor === 'journal') {
        const original = this.journals.find((j: JournalRecord) => j.id === id);
        const journal = new JournalRecord(); journal.id = id; journal.title = this.formTitle.trim(); journal.content = this.formDetail.trim();
        journal.date = this.formDate; journal.mood = this.formCategory; journal.photoPath = this.formPhoto;
        journal.createdAt = original?.createdAt || Date.now();
        await Repository.shared().put<JournalRecord>('journal', id, journal);
      } else if (this.editor === 'place') {
        const place = new PlaceRecord(); place.id = id; place.title = this.formTitle.trim(); place.detail = this.formDetail.trim();
        await Repository.shared().put<PlaceRecord>('place', id, place);
      } else {
        const original = this.notes.find((n: NoteRecord) => n.id === id);
        const note = new NoteRecord(); note.id = id; note.title = this.formTitle.trim(); note.content = this.formDetail.trim();
        note.kind = this.editor === 'flashcard' ? '知识卡片' : '笔记'; note.courseId = this.formCourse;
        note.createdAt = original?.createdAt || Date.now(); note.nextReview = original?.nextReview || dateKey();
        note.reviewLevel = original?.reviewLevel || 0;
        await Repository.shared().put<NoteRecord>('note', id, note);
      }
      // 写入成功后保留 ID；若随后刷新失败，再次保存也只会更新同一条内容。
      this.editingId = id;
      await this.reload(); this.showEditor = false;
      promptAction.showToast({ message: '已存好，慢慢来。' });
      await CardService.refresh();
    } catch { this.editorError = '保存失败，请重试。'; }
    finally { this.saving = false; }
  }
  private async toggleTask(task: TaskRecord): Promise<void> {
    try {
      const updated = JSON.parse(JSON.stringify(task)) as TaskRecord; updated.done = !task.done;
      await Repository.shared().put<TaskRecord>('task', task.id, updated); await this.reload(); await CardService.refresh();
    } catch { promptAction.showToast({ message: '任务状态保存失败，请重试' }); }
  }
  private async togglePlace(place: PlaceRecord): Promise<void> {
    try {
      const updated = JSON.parse(JSON.stringify(place)) as PlaceRecord; updated.visited = !place.visited;
      await Repository.shared().put<PlaceRecord>('place', place.id, updated); await this.reload();
    } catch { promptAction.showToast({ message: '地点状态保存失败，请重试' }); }
  }
  private async review(note: NoteRecord, mastered: boolean): Promise<void> {
    try {
      const updated = JSON.parse(JSON.stringify(note)) as NoteRecord;
      updated.reviewLevel = mastered ? Math.min(note.reviewLevel + 1, 4) : 0;
      updated.nextReview = nextReviewDate(mastered ? note.reviewLevel : 0);
      await Repository.shared().put<NoteRecord>('note', note.id, updated); await this.reload();
      promptAction.showToast({ message: `下次复习：${updated.nextReview}` });
    } catch { promptAction.showToast({ message: '复习记录保存失败，请重试' }); }
  }
  private async removeEditing(): Promise<void> {
    if (this.saving) { return; }
    const result = await promptAction.showDialog({ title: '删除这条内容？', message: '删除后将从本机移除。',
      buttons: [{ text: '保留', color: Theme.green }, { text: '删除', color: Theme.orange }] });
    if (result.index !== 1) { return; }
    this.saving = true;
    try {
      const kind = this.editor === 'flashcard' ? 'note' : this.editor;
      await Repository.shared().remove(kind, this.editingId); await this.reload(); this.showEditor = false; await CardService.refresh();
    } catch { this.editorError = '删除失败，请重试。'; }
    finally { this.saving = false; }
  }
  private async focus(task?: TaskRecord): Promise<void> {
    try { await router.pushUrl({ url: 'pages/Focus', params: { taskId: task?.id || '', title: task?.title || '' } }); }
    catch { promptAction.showToast({ message: '专注页未能打开，请重试' }); }
  }
  private info(title: string, message: string): void {
    promptAction.showDialog({ title: title, message: message, buttons: [{ text: '知道了', color: Theme.green }] })
      .catch(() => console.warn('说明面板已关闭'));
  }
  private async importFile(courseId: string): Promise<void> {
    try {
      const attachment = await FileService.importDocument(this.context(), courseId);
      if (attachment === undefined) { return; }
      await Repository.shared().put<AttachmentRecord>('attachment', attachment.id, attachment); await this.reload();
      promptAction.showToast({ message: '资料已保存到本机' });
    } catch { promptAction.showToast({ message: '未完成导入，请重新选择文件' }); }
  }
  private async previewFile(attachment: AttachmentRecord): Promise<void> {
    try {
      if (!await FileService.preview(this.context(), attachment)) {
        this.info('资料已保存在本机', '这台设备暂不支持预览该格式。PPT、PDF 等格式的预览能力以设备系统为准。');
      }
    } catch { promptAction.showToast({ message: '暂时无法打开预览，原文件仍保存在本机' }); }
  }
  private async addPhoto(): Promise<void> {
    try { const path = await FileService.importPhoto(this.context()); if (path !== '') { this.formPhoto = path; } }
    catch { promptAction.showToast({ message: '未完成照片选择，请重试' }); }
  }
  private pickDate(): void {
    const parts = this.formDate.split('-');
    DatePickerDialog.show({ selected: new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2])),
      start: new Date(2020, 0, 1), end: new Date(2100, 11, 31),
      onAccept: (value: DatePickerResult) => {
        this.formDate = dateKey(new Date(Number(value.year), Number(value.month), Number(value.day)));
      } });
  }
  private pickTime(): void {
    const parts = this.formTime.split(':'); const selected = new Date(); selected.setHours(Number(parts[0]), Number(parts[1]));
    TimePickerDialog.show({ selected: selected, useMilitaryTime: true,
      onAccept: (value: TimePickerResult) => { this.formTime = `${String(value.hour).padStart(2, '0')}:${String(value.minute).padStart(2, '0')}`; } });
  }

  @Builder
  private TabLabel(index: number, title: string, image: Resource) {
    Column({ space: 5 }) {
      Image(image).width(22).height(22).opacity(this.tab === index ? 1 : 0.45)
      Text(title).fontSize(10).fontColor(this.tab === index ? Theme.green : Theme.muted)
        .fontWeight(this.tab === index ? FontWeight.Bold : FontWeight.Normal)
      Row().width(this.tab === index ? 13 : 0).height(3).backgroundColor(Theme.orange).borderRadius(2)
    }.width('100%').height(60).justifyContent(FlexAlign.Center)
  }
  @Builder
  private Editor() {
    Scroll() {
      Column({ space: 17 }) {
        Text(this.editorTitle()).fontSize(23).fontWeight(FontWeight.Bold).fontColor(Theme.ink).width('100%')
        Text(this.editor === 'journal' ? '只写给自己看，安心记录。' : '把想法写下来，就离完成近了一步。')
          .fontSize(12).fontColor(Theme.muted).width('100%').margin({ bottom: 6 })
        TextInput({ placeholder: this.editor === 'flashcard' ? '卡片正面：写一个问题' : '起一个简短的标题', text: this.formTitle })
          .maxLength(100).height(54).fontSize(15).backgroundColor('#F1F0E8').borderRadius(15)
          .onChange((value: string) => this.formTitle = value)
        TextArea({ placeholder: this.editor === 'flashcard' ? '卡片背面：写下答案和例子' : '详细内容、想法，或一句给自己的话…', text: this.formDetail })
          .maxLength(10000).height(145).fontSize(14).backgroundColor('#F1F0E8').borderRadius(15)
          .onChange((value: string) => this.formDetail = value)
        if (this.editor === 'task' || this.editor === 'project' || this.editor === 'journal') {
          Row({ space: 12 }) {
            Button(`${this.editor === 'project' ? '截止' : '日期'}  ${this.formDate}`).height(43).fontSize(12)
              .fontColor(Theme.green).backgroundColor(Theme.greenSoft).layoutWeight(1).onClick(() => this.pickDate())
            if (this.editor === 'task') {
              Button(`时间 ${this.formTime}`).height(43).fontSize(12).fontColor(Theme.green).backgroundColor(Theme.greenSoft)
                .onClick(() => this.pickTime())
            }
          }.width('100%')
        }
        if (this.editor === 'task' || this.editor === 'journal') {
          Scroll() {
            Row({ space: 8 }) {
              ForEach(this.editor === 'task' ? ['学习', '生活', '作业', '复习'] : ['开心', '平静', '疲惫', '低落', '期待'], (category: string) => {
                Button(category).height(33).fontSize(12).fontColor(this.formCategory === category ? '#FFFFFF' : Theme.muted)
                  .backgroundColor(this.formCategory === category ? Theme.green : '#EEEDE5').onClick(() => this.formCategory = category)
              }, (category: string) => category)
            }
          }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).width('100%')
        }
        if (this.editor === 'task' && this.projects.length > 0) {
          Text('关联项目').fontSize(12).fontColor(Theme.muted).width('100%')
          Scroll() {
            Row({ space: 8 }) {
              Button('个人任务').fontSize(11).height(32).fontColor(this.formRelation === '' ? '#FFFFFF' : Theme.green)
                .backgroundColor(this.formRelation === '' ? Theme.green : Theme.greenSoft).onClick(() => this.formRelation = '')
              ForEach(this.projects, (project: ProjectRecord) => {
                Button(project.title).fontSize(11).height(32).fontColor(this.formRelation === project.id ? '#FFFFFF' : Theme.green)
                  .backgroundColor(this.formRelation === project.id ? Theme.green : Theme.greenSoft).onClick(() => this.formRelation = project.id)
              }, (project: ProjectRecord) => project.id)
            }
          }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).width('100%')
        }
        if ((this.editor === 'task' || this.editor === 'note' || this.editor === 'flashcard') && this.courses.length > 0) {
          Text('归属课程').fontSize(12).fontColor(Theme.muted).width('100%')
          Scroll() {
            Row({ space: 8 }) {
              Button('未分类').fontSize(11).height(32).fontColor(this.formCourse === '' ? '#FFFFFF' : Theme.green)
                .backgroundColor(this.formCourse === '' ? Theme.green : Theme.greenSoft).onClick(() => this.formCourse = '')
              ForEach(this.courses, (course: CourseRecord) => {
                Button(course.title).fontSize(11).height(32).fontColor(this.formCourse === course.id ? '#FFFFFF' : Theme.green)
                  .backgroundColor(this.formCourse === course.id ? Theme.green : Theme.greenSoft).onClick(() => this.formCourse = course.id)
              }, (course: CourseRecord) => course.id)
            }
          }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).width('100%')
        }
        if (this.editor === 'journal') {
          Button(this.formPhoto === '' ? '＋ 留下一张照片' : '更换照片').height(38).fontSize(12)
            .fontColor(Theme.orange).backgroundColor(Theme.orangeSoft).onClick(() => this.addPhoto())
          if (this.formPhoto !== '') { Image(this.formPhoto).width('100%').height(150).objectFit(ImageFit.Cover).borderRadius(15) }
        }
        if (this.editorError !== '') { Text(this.editorError).fontSize(12).fontColor(Theme.orange).width('100%') }
        Button(this.saving ? '正在存好…' : '存好这张小笺').height(51).width('100%').fontSize(15)
          .backgroundColor(Theme.green).enabled(!this.saving).onClick(() => this.save())
        if (this.editingId !== '') {
          Button('删除这条内容').fontSize(12).height(35).fontColor(Theme.orange).backgroundColor(Color.Transparent)
            .enabled(!this.saving).onClick(() => this.removeEditing())
        }
      }.padding({ left: 25, right: 25, top: 20, bottom: 35 }).width('100%')
    }.scrollBar(BarState.Off).width('100%').height('100%').backgroundColor(Theme.background)
  }

  build() {
    Column() {
      if (!this.ready || this.loadError !== '') {
        Column({ space: 16 }) {
          Image($r('app.media.app_icon')).width(70).height(70).borderRadius(22)
          Text(this.loadError || '轻笺 · 正在铺开今天').fontSize(16).fontColor(Theme.green)
          if (this.loadError !== '') { Button('重新打开').backgroundColor(Theme.green).onClick(() => this.initialize()) }
        }.width('100%').height('100%').justifyContent(FlexAlign.Center)
      } else {
        Tabs({ barPosition: BarPosition.End, index: this.tab }) {
          TabContent() {
            TodayView({ tasks: this.tasks, projects: this.projects, focuses: this.focuses,
              onAdd: () => this.openEditor('task'), onToggle: (task: TaskRecord) => this.toggleTask(task),
              onOpen: (task: TaskRecord) => this.editTask(task), onFocus: (task: TaskRecord) => this.focus(task),
              onQuickFocus: () => this.focus(), onJournal: () => this.openEditor('journal') })
          }.tabBar(this.TabLabel(0, '今日', $r('app.media.icon_today')))
          TabContent() {
            StudyView({ courses: this.courses, notes: this.notes, attachments: this.attachments,
              onAddCourse: () => this.openEditor('course'),
              onAddNote: (id: string, kind: string) => this.openEditor(kind === '笔记' ? 'note' : 'flashcard', id),
              onOpenNote: (note: NoteRecord) => this.editNote(note), onReview: (note: NoteRecord, mastered: boolean) => this.review(note, mastered),
              onImport: (id: string) => this.importFile(id), onPreview: (attachment: AttachmentRecord) => this.previewFile(attachment) })
          }.tabBar(this.TabLabel(1, '学习', $r('app.media.icon_study')))
          TabContent() {
            GroupView({ projects: this.projects, tasks: this.tasks, onAddProject: () => this.openEditor('project'),
              onAddTask: (id: string) => this.openEditor('task', id), onToggle: (task: TaskRecord) => this.toggleTask(task),
              onOpen: (task: TaskRecord) => this.editTask(task), onFocus: (task: TaskRecord) => this.focus(task),
              onInvite: () => this.info('邀请同学', '邀请需要账号与小组服务。当前版本是本地项目空间，尚未接入多人同步和碰一碰。接入后，对方确认邀请才会加入。'),
              onAI: () => this.info('AI 小助手', '这里将提供任务拆解和会议纪要。当前尚未配置 AI 服务，你可以先手动创建项目和任务。') })
          }.tabBar(this.TabLabel(2, '小组', $r('app.media.icon_group')))
          TabContent() {
            LifeView({ journals: this.journals, places: this.places, onAddJournal: () => this.openEditor('journal'),
              onEditJournal: (journal: JournalRecord) => this.editJournal(journal), onAddPlace: () => this.openEditor('place'),
              onTogglePlace: (place: PlaceRecord) => this.togglePlace(place) })
          }.tabBar(this.TabLabel(3, '生活', $r('app.media.icon_life')))
          TabContent() {
            ProfileView({ tasks: this.tasks, focuses: this.focuses, journals: this.journals,
              onCards: () => this.info('把轻笺放到桌面', '在系统桌面长按轻笺图标，打开服务卡片，添加「今日轻笺」。任务保存后会更新卡片，点击卡片可进入今日页。具体入口以设备系统为准。'),
              onPrivacy: () => this.info('你的内容，由你决定', '当前版本不申请网络权限。任务、笔记、日记和照片保存在本机应用沙箱，日记不会出现在桌面卡片中。小组同步与 AI 尚未接入。'),
              onBackup: () => this.info('数据保存在本机', '当前版本尚未提供导出与恢复。卸载应用可能删除本机数据，请勿将开发版作为唯一的长期记录工具。'),
              onAbout: () => this.info('轻笺 QINGJIAN', '原生鸿蒙应用 · ArkTS / ArkUI\n版本 0.1.0\n安排今天，学有所获，一起做成事，也认真生活。') })
          }.tabBar(this.TabLabel(4, '我的', $r('app.media.icon_profile')))
        }.width('100%').height('100%').barHeight(72).barBackgroundColor(Theme.background)
          .divider({ strokeWidth: 1, color: Theme.line }).onChange((index: number) => this.tab = index)
      }
    }.width('100%').height('100%').backgroundColor(Theme.background)
      .bindSheet($$this.showEditor, this.Editor(), { height: SheetSize.LARGE, dragBar: true, backgroundColor: Theme.background })
  }
}
