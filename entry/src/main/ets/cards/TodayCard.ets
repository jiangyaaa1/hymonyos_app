@Entry
@Component
struct TodayCard {
  @LocalStorageProp('title') title: string = '今天，慢慢来';
  @LocalStorageProp('subtitle') subtitle: string = '打开轻笺，写下今天的第一件事';
  @LocalStorageProp('count') count: string = '0 项待办';
  build() {
    Column({ space: 13 }) {
      Row() {
        Text('轻笺 · 今天').fontSize(12).fontColor('#426555').fontWeight(FontWeight.Medium).layoutWeight(1)
        Text(this.count).fontSize(11).fontColor('#888D83')
      }.width('100%')
      Text(this.title).fontSize(21).fontColor('#303A35').fontWeight(FontWeight.Bold).maxLines(1).width('100%')
      Text(this.subtitle).fontSize(11).fontColor('#888D83').maxLines(1).width('100%')
      Row() {
        Text('让每一天，有条不紊。').fontSize(10).fontColor('#888D83').layoutWeight(1)
        Text('打开 →').fontSize(11).fontColor('#D97557')
      }.width('100%')
    }.alignItems(HorizontalAlign.Start).width('100%').height('100%').padding(20).backgroundColor('#F8F6F0')
      .onClick(() => {
        postCardAction(this, { action: 'router', abilityName: 'EntryAbility', params: { source: 'today-card' } });
      })
  }
}
