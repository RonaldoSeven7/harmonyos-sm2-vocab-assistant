
@ComponentV2
export struct SecondaryButton {
  @Param buttonText: string = '按钮';
  @Param buttonBorderColor: ResourceColor = $r('app.color.primary_color');
  @Param buttonTextColor: ResourceColor = $r('app.color.primary_color');
  @Param isDisabled: boolean = false;
  @Param isLoading: boolean = false;
  @Param buttonWidth: Length = '100%';
  @Param buttonHeight: Length = 40;
  @Param buttonBorderRadius: Length = 8;
  @Param buttonFontSize: number = 16;
  @Param buttonFontWeight: FontWeight = FontWeight.Normal;

  @Param @Require onButtonClick?: () => void;

  build() {
    Button() {
      if (this.isLoading) {
        LoadingProgress()
          .width(20)
          .height(20)
          .color(this.buttonTextColor)
      }
    }
    .width(this.buttonWidth)
    .height(this.buttonHeight)
    .backgroundColor($r('app.color.background_primary'))
    .border({
      width: 1,
      color: this.isDisabled ? $r('app.color.text_tertiary') : this.buttonBorderColor,
      radius: this.buttonBorderRadius
    })
    .fontSize(this.buttonFontSize)
    .fontWeight(this.buttonFontWeight)
    .fontColor(this.isDisabled ? $r('app.color.text_tertiary') : this.buttonTextColor)
    .enabled(!this.isDisabled && !this.isLoading)
    .onClick(() => {
      if (!this.isDisabled && !this.isLoading && this.onButtonClick) {
        this.onButtonClick();
      }
    })
  }
}