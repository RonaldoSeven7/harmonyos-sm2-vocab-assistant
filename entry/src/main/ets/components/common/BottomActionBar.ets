@ComponentV2
export struct BottomActionBar {
  @Param primaryButtonText: string = '确认';
  @Param secondaryButtonText: string = '取消';
  @Param showSecondaryButton: boolean = true;
  @Param primaryButtonDisabled: boolean = false;
  @Param secondaryButtonDisabled: boolean = false;
  @Param enableSafeArea: boolean = true;

  @Local private shouldShowSecondaryButton: boolean = false;
  @Local private primaryButtonWidth: string = '100%';
  @Local private shouldApplySafeAreaPadding: boolean = false;

  @Param @Require onPrimaryHandler?: () => void;
  @Param @Require onSecondaryHandler?: () => void;

  aboutToAppear() {
    this.updateDisplayData();
  }

  aboutToUpdate() {
    this.updateDisplayData();
  }

  private updateDisplayData(): void {
    this.shouldShowSecondaryButton = this.showSecondaryButton;

    if (this.showSecondaryButton) {
      this.primaryButtonWidth = '60%';
    } else {
      this.primaryButtonWidth = '100%';
    }

    this.shouldApplySafeAreaPadding = !this.enableSafeArea;
  }

  build() {
    Column() {
      Divider()
        .strokeWidth(1)
        .color($r('app.color.border_color'))
        .width('100%')
        .height(1)

      Row({ space: 12 }) {
        if (this.shouldShowSecondaryButton) {
          Button(this.secondaryButtonText)
            .type(ButtonType.Normal)
            .backgroundColor($r('app.color.background_secondary'))
            .fontColor($r('app.color.text_primary'))
            .fontSize(16)
            .width('40%')
            .height(44)
            .enabled(!this.secondaryButtonDisabled)
            .onClick(() => {
              if (this.onSecondaryHandler) {
                this.onSecondaryHandler();
              }
            })
        }

        Button(this.primaryButtonText)
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.primary_color'))
          .fontColor($r('app.color.background_primary'))
          .fontSize(16)
          .width(this.primaryButtonWidth)
          .height(44)
          .enabled(!this.primaryButtonDisabled)
          .onClick(() => {
            if (this.onPrimaryHandler) {
              this.onPrimaryHandler();
            }
          })
      }
      .padding({ top: 12, right: 16, bottom: 12, left: 16 })
      .width('100%')
    }
    .backgroundColor($r('app.color.background_primary'))
    .width('100%')
    .padding({ bottom: this.shouldApplySafeAreaPadding ? 12 : 0 })
  }
}