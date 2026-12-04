import { Theme } from '../common/Theme';
import { JournalRecord, PlaceRecord } from '../model/Models';
import { PageHeading, SectionTitle, EmptyState, Tag } from '../components/Shared';

@Component
export struct LifeView {
  @Prop journals: JournalRecord[] = [];
  @Prop places: PlaceRecord[] = [];
  @State mode: string = '心情日记';
  onAddJournal: () => void = () => {};
  onEditJournal: (journal: JournalRecord) => void = () => {};
  onAddPlace: () => void = () => {};
  onTogglePlace: (place: PlaceRecord) => void = () => {};
  build() {
    Scroll() {
      Column() {
        PageHeading({ title: '生活，也有回声', subtitle: '学习以外，也别忘了好好生活。',
          onAction: () => this.mode === '心情日记' ? this.onAddJournal() : this.onAddPlace() })
        Column({ space: 11 }) {
          Text('今天的你，是什么天气？').fontSize(21).fontWeight(FontWeight.Bold).fontColor(Theme.ink)
          Text('晴朗也好，下雨也好，都值得被接住。').fontSize(12).fontColor('#9B7E69')
          Row({ space: 26 }) {
            ForEach(['☀', '☁', '☂', '✿'], (mood: string) => {
              Text(mood).fontSize(30).fontColor(Theme.orange).onClick(() => this.onAddJournal())
            }, (mood: string) => mood)
          }.margin({ top: 10 })
        }.alignItems(HorizontalAlign.Start).width('100%').padding(24).backgroundColor('#F5E9DB').borderRadius(24).margin({ bottom: 24 })
        Row({ space: 12 }) {
          ForEach(['心情日记', '想去的地方'], (name: string) => {
            Button(name).height(35).fontSize(12).fontColor(this.mode === name ? '#FFFFFF' : Theme.muted)
              .backgroundColor(this.mode === name ? Theme.green : '#EEEDE5').onClick(() => this.mode = name)
          }, (name: string) => name)
        }.width('100%').margin({ bottom: 20 })
        if (this.mode === '心情日记') {
          SectionTitle({ title: '写给自己的小笺', caption: '仅自己可见' })
          if (this.journals.length === 0) {
            EmptyState({ title: '今天，有什么想留下？', detail: '一句话、一种心情，都是生活的印记。', action: '写一篇日记', onAction: this.onAddJournal })
          }
          ForEach(this.journals, (journal: JournalRecord) => {
            Column({ space: 13 }) {
              Row() {
                Text(journal.date).fontSize(11).fontColor(Theme.muted).layoutWeight(1)
                Tag({ text: journal.mood, color: Theme.orange, background: Theme.orangeSoft })
              }.width('100%')
              Text(journal.title).fontSize(18).fontWeight(FontWeight.Medium).fontColor(Theme.ink).width('100%')
              Text(journal.content).fontSize(13).fontColor('#7E8075').lineHeight(23).maxLines(5).width('100%')
              if (journal.photoPath !== '') {
                Image(journal.photoPath).width('100%').height(150).objectFit(ImageFit.Cover).borderRadius(14)
              }
              Text('私密日记 · 点击编辑').fontSize(10).fontColor(Theme.muted)
            }.alignItems(HorizontalAlign.Start).width('100%').padding(21).backgroundColor(Theme.paper).borderRadius(22)
              .margin({ bottom: 12 }).onClick(() => this.onEditJournal(journal))
          }, (journal: JournalRecord) => JSON.stringify(journal))
        } else {
          SectionTitle({ title: '把期待放进清单', caption: `${this.places.filter((p: PlaceRecord) => p.visited).length} 个足迹` })
          if (this.places.length === 0) {
            EmptyState({ title: '下个周末，去哪里？', detail: '一家小店、一座公园，或是心心念念的远方。', action: '收藏一个地方', onAction: this.onAddPlace })
          }
          ForEach(this.places, (place: PlaceRecord) => {
            Row({ space: 15 }) {
              Image($r('app.media.icon_place')).width(35).height(35)
              Column({ space: 8 }) {
                Text(place.title).fontSize(16).fontWeight(FontWeight.Medium).fontColor(Theme.ink)
                Text(place.detail || '给未来的自己留一个出发的理由。').fontSize(11).fontColor(Theme.muted).maxLines(2)
              }.alignItems(HorizontalAlign.Start).layoutWeight(1)
              Button(place.visited ? '已去过' : '想去').fontSize(11).height(32)
                .fontColor(place.visited ? Theme.green : Theme.orange).backgroundColor(place.visited ? Theme.greenSoft : Theme.orangeSoft)
                .onClick(() => this.onTogglePlace(place))
            }.width('100%').padding(18).backgroundColor(Theme.paper).borderRadius(20).margin({ bottom: 12 })
          }, (place: PlaceRecord) => `${place.id}-${place.visited}`)
        }
        Text('你的日记和照片，只留在自己的手机里。').fontSize(10).fontColor(Theme.muted).margin({ top: 24, bottom: 20 })
      }.width('100%').padding({ left: 22, right: 22, top: 28, bottom: 22 })
    }.width('100%').height('100%').scrollBar(BarState.Off)
  }
}
