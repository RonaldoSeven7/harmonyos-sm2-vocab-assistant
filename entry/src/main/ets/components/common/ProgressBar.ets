@ComponentV2
export struct ProgressBar {
  @Param progressValue: number = 0;
  @Param maxProgressValue: number = 100;
  @Param barHeight: number = 8;
  @Param barBorderRadius: number = 4;
  @Param barBackgroundColor: ResourceColor = $r('app.color.background_secondary');
  @Param barProgressColor: ResourceColor = $r('app.color.primary_color');
  @Param showProgressText: boolean = false;
  @Param textPosition: 'right' | 'bottom' | 'none' = 'right';
  @Param format: (value: number) => string = (value) => `${value}%`;

  private percentage: number = 0;

  aboutToAppear() {
    this.percentage = Math.min(100, Math.max(0, (this.progressValue / this.maxProgressValue) * 100));
  }

  aboutToUpdate() {
    this.percentage = Math.min(100, Math.max(0, (this.progressValue / this.maxProgressValue) * 100));
  }

  build() {
    if (this.textPosition === 'bottom') {
      Column({ space: 4 }) {
        this.buildProgressBar()
        if (this.showProgressText) {
          this.buildText()
        }
      }
      .width('100%')
    } else if (this.textPosition === 'right') {
      Row({ space: 8 }) {
        this.buildProgressBar()
        if (this.showProgressText) {
          this.buildText()
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    } else {
      this.buildProgressBar()
    }
  }

  @Builder
  private buildProgressBar() {
    Stack() {
      Row()
        .width('100%')
        .height(this.barHeight)
        .backgroundColor(this.barBackgroundColor)
        .borderRadius(this.barBorderRadius)

      Row()
        .width(`${this.percentage}%`)
        .height(this.barHeight)
        .backgroundColor(this.barProgressColor)
        .borderRadius(this.barBorderRadius)
    }
    .width('100%')
    .height(this.barHeight)
    .clip(true)
  }

  @Builder
  private buildText() {
    Text(this.format(this.progressValue))
      .fontSize(12)
      .fontColor($r('app.color.text_secondary'))
      .textAlign(TextAlign.Center)
      .padding({ left: 8, right: 8 })
  }
}