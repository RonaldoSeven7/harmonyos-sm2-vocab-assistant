import router from '@ohos.router';

const TAG: string = 'AboutPage';

@Entry
@ComponentV2
export struct AboutPage {
  build() {
    Column({ space: 0 }) {
      Row({ space: 12 }) {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .onClick(() => {
            router.back();
          })

        Text('关于我们')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.Black)
          .flexGrow(1)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .border({ width: { bottom: 1 }, color: '#F0F0F0' })

      Scroll() {
        Column({ space: 24 }) {
          Column({ space: 16 }) {
            Image($r('app.media.ic_app'))
              .width(120)
              .height(120)
              .borderRadius(24)
              .margin({ top: 40 })

            Text('英语单词学习')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.Black)

            Text('版本 1.0.0')
              .fontSize(14)
              .fontColor('#999999')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)

          Column({ space: 16 }) {
            Text('应用介绍')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.Black)
              .width('100%')

            Text('这是一款专为英语学习者设计的单词学习应用。通过科学的记忆算法和丰富的学习功能，帮助您高效掌握英语单词。')
              .fontSize(14)
              .fontColor('#666666')
              .lineHeight(24)
              .width('100%')
          }
          .width('100%')
          .padding({ left: 20, right: 20 })

          Column({ space: 16 }) {
            Text('主要功能')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.Black)
              .width('100%')

            Column({ space: 12 }) {
              this.buildFeatureItem('📚', '词书学习', '支持四级、六级词书，科学规划学习进度')
              this.buildFeatureItem('📝', '单词测试', '多种测试模式，巩固学习成果')
              this.buildFeatureItem('📊', '学习统计', '详细的学习数据，追踪学习进度')
              this.buildFeatureItem('📅', '学习日历', '记录每日学习，养成良好习惯')
            }
            .width('100%')
          }
          .width('100%')
          .padding({ left: 20, right: 20 })

          Column({ space: 16 }) {
            Text('联系我们')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.Black)
              .width('100%')

            Text('如有任何问题或建议，欢迎通过以下方式联系我们：')
              .fontSize(14)
              .fontColor('#666666')
              .lineHeight(24)
              .width('100%')

            Text('邮箱：support@example.com')
              .fontSize(14)
              .fontColor('#007DFF')
              .width('100%')
              .margin({ top: 8 })
          }
          .width('100%')
          .padding({ left: 20, right: 20, bottom: 40 })
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FA')
  }

  @Builder
  buildFeatureItem(icon: string, title: string, description: string) {
    Row({ space: 12 }) {
      Text(icon)
        .fontSize(24)
        .width(40)
        .textAlign(TextAlign.Center)

      Column({ space: 4 }) {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.Black)
          .width('100%')

        Text(description)
          .fontSize(13)
          .fontColor('#666666')
          .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .flexGrow(1)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }
}

