
@ComponentV2
export struct PrimaryButton {
  @Param buttonText: string = '按钮';
  @Param buttonBackgroundColor: ResourceColor = $r('app.color.primary_color');
  @Param buttonTextColor: ResourceColor = $r('app.color.background_primary');
  @Param isDisabled: boolean = false;
  @Param isLoading: boolean = false;
  @Param buttonWidth: Length = '100%';
  @Param buttonHeight: Length = 40;
  @Param buttonBorderRadius: Length = 8;
  @Param buttonFontSize: number = 16;
  @Param buttonFontWeight: FontWeight = FontWeight.Medium;

  @Param @Require onButtonClick?: () => void;

  build() {
    Button() {
      if (this.isLoading) {
        LoadingProgress()
          .width(20)
          .height(20)
          .color(this.buttonTextColor)
      } else {
        Text(this.buttonText)
          .fontSize(this.buttonFontSize)
          .fontWeight(this.buttonFontWeight)
          .fontColor(this.buttonTextColor)
          .textAlign(TextAlign.Center)
      }
    }
    .width(this.buttonWidth)
    .height(this.buttonHeight)
    .backgroundColor(this.isDisabled ? $r('app.color.text_tertiary') : this.buttonBackgroundColor)
    .borderRadius(this.buttonBorderRadius)
    .fontSize(this.buttonFontSize)
    .fontWeight(this.buttonFontWeight)
    .enabled(!this.isDisabled && !this.isLoading)
    .onClick(() => {
      if (!this.isDisabled && !this.isLoading && this.onButtonClick) {
        this.onButtonClick();
      }
    })
  }
}