import { Theme } from '../common/Theme';
import { dateKey } from '../common/DateUtils';
import { AttachmentRecord, CourseRecord, NoteRecord } from '../model/Models';
import { PageHeading, SectionTitle, EmptyState, Tag } from '../components/Shared';

@Component
export struct StudyView {
  @Prop courses: CourseRecord[] = [];
  @Prop notes: NoteRecord[] = [];
  @Prop attachments: AttachmentRecord[] = [];
  @State selectedCourse: string = '';
  @State mode: string = '笔记';
  @State revealed: string = '';
  onAddCourse: () => void = () => {};
  onAddNote: (courseId: string, kind: string) => void = () => {};
  onOpenNote: (note: NoteRecord) => void = () => {};
  onReview: (note: NoteRecord, mastered: boolean) => void = () => {};
  onImport: (courseId: string) => void = () => {};
  onPreview: (attachment: AttachmentRecord) => void = () => {};

  private visibleNotes(): NoteRecord[] {
    return this.notes.filter((n: NoteRecord) => (this.selectedCourse === '' || n.courseId === this.selectedCourse)
      && (this.mode === '待复习' ? n.kind === '知识卡片' && n.nextReview <= dateKey() : n.kind === this.mode));
  }
  build() {
    Scroll() {
      Column() {
        PageHeading({ title: '学有所获', subtitle: '让零散的知识，慢慢连成一片。', onAction: this.onAddCourse })
        Row() {
          Column({ space: 9 }) {
            Text('一点积累，很多可能').fontSize(20).fontWeight(FontWeight.Bold).fontColor(Theme.ink)
            Text(`${this.courses.length} 门课程 · ${this.notes.length} 份笔记与卡片`).fontSize(12).fontColor(Theme.muted)
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          Image($r('app.media.hero_books')).width(74).height(88)
        }.width('100%').padding(22).backgroundColor('#EEEAF4').borderRadius(24).margin({ bottom: 20 })
        SectionTitle({ title: '我的课程', caption: '点击筛选课程' })
        Scroll() {
          Row({ space: 10 }) {
            Button('全部课程').fontSize(12).height(37).fontColor(this.selectedCourse === '' ? '#FFFFFF' : Theme.ink)
              .backgroundColor(this.selectedCourse === '' ? Theme.green : '#EEEDE5').onClick(() => this.selectedCourse = '')
            ForEach(this.courses, (course: CourseRecord) => {
              Button(course.title).fontSize(12).height(37)
                .fontColor(this.selectedCourse === course.id ? '#FFFFFF' : Theme.ink)
                .backgroundColor(this.selectedCourse === course.id ? Theme.green : course.color)
                .onClick(() => this.selectedCourse = course.id)
            }, (course: CourseRecord) => course.id)
          }
        }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).width('100%').margin({ bottom: 23 })
        if (this.courses.length === 0) {
          EmptyState({ title: '为知识找一个位置', detail: '先建一门课程，开始整理笔记和复习卡片。', action: '添加课程', onAction: this.onAddCourse })
        }
        Row({ space: 12 }) {
          Button('＋ 写笔记').fontSize(13).fontColor(Theme.green).backgroundColor(Theme.greenSoft).layoutWeight(1).height(46)
            .onClick(() => this.onAddNote(this.selectedCourse, '笔记'))
          Button('＋ 知识卡片').fontSize(13).fontColor(Theme.orange).backgroundColor(Theme.orangeSoft).layoutWeight(1).height(46)
            .onClick(() => this.onAddNote(this.selectedCourse, '知识卡片'))
        }.width('100%').margin({ top: 16, bottom: 24 })
        SectionTitle({ title: '我的学习桌', caption: '自己的节奏，也很好' })
        Row({ space: 10 }) {
          ForEach(['笔记', '知识卡片', '待复习'], (name: string) => {
            Button(name).fontSize(12).height(33).fontColor(this.mode === name ? '#FFFFFF' : Theme.muted)
              .backgroundColor(this.mode === name ? Theme.green : '#EEEDE5').onClick(() => { this.mode = name; this.revealed = ''; })
          }, (name: string) => name)
        }.width('100%').margin({ bottom: 17 })
        ForEach(this.visibleNotes(), (note: NoteRecord) => {
          Column({ space: 12 }) {
            Row() {
              Tag({ text: note.kind, background: note.kind === '笔记' ? Theme.lavender : Theme.orangeSoft })
              Blank()
              Text(note.kind === '知识卡片' ? `复习 ${note.nextReview.slice(5)}` : '私人笔记').fontSize(10).fontColor(Theme.muted)
            }.width('100%')
            Text(note.title).fontSize(17).fontWeight(FontWeight.Medium).fontColor(Theme.ink).width('100%')
            if (note.kind === '笔记' || this.revealed === note.id) {
              Text(note.content).fontSize(13).fontColor('#777C72').lineHeight(23).width('100%')
            }
            if (note.kind === '知识卡片') {
              Text('编辑卡片 →').fontSize(11).fontColor(Theme.green).onClick(() => this.onOpenNote(note))
              if (this.revealed !== note.id) {
                Button('想一想，再看答案').fontSize(12).height(35).fontColor(Theme.green).backgroundColor(Theme.greenSoft)
                  .onClick(() => this.revealed = note.id)
              } else {
                Row({ space: 10 }) {
                  Button('还需巩固').fontSize(12).height(34).fontColor(Theme.muted).backgroundColor('#F2F1EB')
                    .onClick(() => { this.onReview(note, false); this.revealed = ''; })
                  Button('已经掌握').fontSize(12).height(34).backgroundColor(Theme.green)
                    .onClick(() => { this.onReview(note, true); this.revealed = ''; })
                }
              }
            } else {
              Text('编辑笔记 →').fontSize(11).fontColor(Theme.green).onClick(() => this.onOpenNote(note))
            }
          }.alignItems(HorizontalAlign.Start).width('100%').padding(20).backgroundColor(Theme.paper).borderRadius(20).margin({ bottom: 12 })
        }, (note: NoteRecord) => JSON.stringify(note))
        if (this.visibleNotes().length === 0 && this.courses.length > 0) {
          EmptyState({ title: this.mode === '待复习' ? '今天的复习都完成了' : '留住一个新知识',
            detail: this.mode === '待复习' ? '卡片会按复习日期重新出现在这里。' : '把课堂上的灵感，整理成自己的理解。',
            action: '新建知识卡片', onAction: () => this.onAddNote(this.selectedCourse, '知识卡片') })
        }
        SectionTitle({ title: '课程资料', caption: '文件保存在本机' })
        ForEach(this.attachments.filter((a: AttachmentRecord) => this.selectedCourse === '' || a.courseId === this.selectedCourse), (attachment: AttachmentRecord) => {
          Row({ space: 12 }) {
            Image($r('app.media.icon_note')).width(28).height(28)
            Column({ space: 6 }) {
              Text(attachment.title).fontSize(13).fontColor(Theme.ink).maxLines(2)
              Text(`${Math.max(1, Math.round(attachment.size / 1024))} KB · 点击尝试系统预览`).fontSize(10).fontColor(Theme.muted)
            }.alignItems(HorizontalAlign.Start).layoutWeight(1)
            Text('↗').fontColor(Theme.green)
          }.width('100%').padding(16).backgroundColor(Theme.paper).borderRadius(16).margin({ bottom: 10 })
            .onClick(() => this.onPreview(attachment))
        }, (attachment: AttachmentRecord) => attachment.id)
        Button('＋ 导入文件资料').fontSize(12).fontColor(Theme.green).backgroundColor(Theme.greenSoft)
          .margin({ top: 12, bottom: 20 }).onClick(() => this.onImport(this.selectedCourse))
      }.width('100%').padding({ left: 22, right: 22, top: 28, bottom: 22 })
    }.height('100%').width('100%').scrollBar(BarState.Off)
  }
}
