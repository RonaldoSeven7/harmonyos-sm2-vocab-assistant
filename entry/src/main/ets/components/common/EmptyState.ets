@ComponentV2
export struct EmptyState {
  @Param emptyTitle: string = '暂无数据';
  @Param emptyDescription: string = '这里还没有内容';
  @Param emptyIcon: Resource = $r('app.media.ic_empty');
  @Param emptyIconSize: number = 80;
  @Param showActionButton: boolean = false;
  @Param actionButtonText: string = '刷新';

  @Local private shouldShowActionButton: boolean = false;

  @Param @Require onActionHandler?: () => void;

  aboutToAppear() {
    this.updateDisplayData();
  }

  aboutToUpdate() {
    this.updateDisplayData();
  }

  private updateDisplayData(): void {
    this.shouldShowActionButton = this.showActionButton;
  }

  build() {
    Column({ space: 16 }) {
      Image(this.emptyIcon)
        .width(this.emptyIconSize)
        .height(this.emptyIconSize)
        .objectFit(ImageFit.Contain)
        .fillColor($r('app.color.text_tertiary'))

      Text(this.emptyTitle)
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
        .width('100%')

      Text(this.emptyDescription)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .textAlign(TextAlign.Center)
        .width('100%')
        .lineHeight(20)

      if (this.shouldShowActionButton) {
        Button(this.actionButtonText)
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.primary_color'))
          .fontColor($r('app.color.background_primary'))
          .fontSize(14)
          .width(120)
          .height(36)
          .onClick(() => {
            if (this.onActionHandler) {
              this.onActionHandler();
            }
          })
          .margin({ top: 8 })
      }
    }
    .padding(32)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}