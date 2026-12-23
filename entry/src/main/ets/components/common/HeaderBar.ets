@ComponentV2
export struct HeaderBar {
  @Param headerTitle: string = '';
  @Param showBackButton: boolean = false;
  @Param showMenuButton: boolean = false;
  @Param headerBackgroundColor: ResourceColor = $r('app.color.background_primary');
  @Param headerTitleColor: ResourceColor = $r('app.color.text_primary');
  @Param headerElevation: number = 2;

  @Param @Require onBackHandler?: () => void;
  @Param @Require onMenuHandler?: () => void;

  @Local private shouldShowBackButton: boolean = false;
  @Local private shouldShowMenuButton: boolean = false;
  @Local private shouldShowPlaceholder: boolean = false;
  @Local private shadowConfig: ShadowOptions | null = null;

  aboutToAppear() {
    this.updateDisplayData();
  }

  aboutToUpdate() {
    this.updateDisplayData();
  }

  private updateDisplayData(): void {
    this.shouldShowBackButton = this.showBackButton;
    this.shouldShowMenuButton = this.showMenuButton;
    this.shouldShowPlaceholder = !this.showBackButton && !this.showMenuButton;

    if (this.headerElevation > 0) {
      this.shadowConfig = {
        radius: this.headerElevation * 2,
        color: '#1A000000',
        offsetX: 0,
        offsetY: this.headerElevation
      };
    } else {
      this.shadowConfig = null;
    }
  }

  build() {
    Row({ space: 12 }) {
      if (this.shouldShowBackButton) {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .fillColor(this.headerTitleColor)
          .onClick(() => {
            if (this.onBackHandler) {
              this.onBackHandler();
            }
          })
      } else if (this.shouldShowMenuButton) {
        Image($r('app.media.ic_menu'))
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .fillColor(this.headerTitleColor)
          .onClick(() => {
            if (this.onMenuHandler) {
              this.onMenuHandler();
            }
          })
      } else if (this.shouldShowPlaceholder) {
        Row()
          .width(24)
          .height(24)
      }

      Text(this.headerTitle)
        .fontSize(18)
        .fontColor(this.headerTitleColor)
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Row()
        .width(24)
        .height(24)
    }
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor(this.headerBackgroundColor)
    .width('100%')
    .height(56)
    .shadow(this.shadowConfig)
    .zIndex(100)
  }
}