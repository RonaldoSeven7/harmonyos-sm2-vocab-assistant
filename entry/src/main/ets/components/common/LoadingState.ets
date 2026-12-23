@ComponentV2
export struct LoadingState {
  @Param loadingMessage: string = '加载中...';
  @Param loadingSize: number = 40;
  @Param loadingColor: ResourceColor = $r('app.color.primary_color');

  @Local private shouldShowLoading: boolean = true;
  @Local private shouldShowMessage: boolean = true;

  @Local private progressColor: ResourceColor = $r('app.color.primary_color');
  @Local private textFontSize: number = 14;
  @Local private textFontColor: ResourceColor = $r('app.color.text_secondary');

  aboutToAppear() {
    this.updateDisplayData();
  }

  aboutToUpdate() {
    this.updateDisplayData();
  }

  private updateDisplayData(): void {
    this.shouldShowLoading = true;
    this.shouldShowMessage = this.loadingMessage !== '' && this.loadingMessage !== null;

    this.progressColor = this.loadingColor;
    this.textFontSize = 14;
    this.textFontColor = $r('app.color.text_secondary');
  }

  build() {
    Column({ space: 12 }) {
      if (this.shouldShowLoading) {
        LoadingProgress()
          .width(this.loadingSize)
          .height(this.loadingSize)
          .color(this.progressColor)
      }

      if (this.shouldShowMessage) {
        Text(this.loadingMessage)
          .fontSize(this.textFontSize)
          .fontColor(this.textFontColor)
          .textAlign(TextAlign.Center)
          .width('100%')
      }
    }
    .padding(32)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}