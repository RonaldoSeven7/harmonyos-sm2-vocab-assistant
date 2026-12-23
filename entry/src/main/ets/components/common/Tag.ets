@ComponentV2
export struct Tag {
  @Param tagText: string = '';
  @Param tagColor: ResourceColor = $r('app.color.primary_color');
  @Param tagTextColor: ResourceColor = $r('app.color.background_primary');
  @Param isOutline: boolean = false;
  @Param tagSize: 'small' | 'medium' | 'large' = 'medium';
  @Param tagBorderRadius: number = 16;
  @Param isClosable: boolean = false;

  @Param @Require onClose?: () => void;

  build() {
    Row({ space: 4 }) {
      Text(this.tagText)
        .fontSize(this.getFontSize())
        .fontColor(this.getTextColor())
        .fontWeight(FontWeight.Medium)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      if (this.isClosable) {
        Image($r('app.media.ic_close'))
          .width(12)
          .height(12)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getTextColor())
          .onClick(() => {
            if (this.onClose) {
              this.onClose();
            }
          })
      }
    }
    .padding({
      top: this.getPadding(),
      bottom: this.getPadding(),
      left: this.getPadding() * 2,
      right: this.getPadding() * (this.isClosable ? 1.5 : 2)
    })
    .backgroundColor(this.isOutline ? $r('app.color.background_primary') : this.tagColor)
    .border({
      width: this.isOutline ? 1 : 0,
      color: this.tagColor,
      radius: this.tagBorderRadius
    })
    .borderRadius(this.tagBorderRadius)
  }

  private getFontSize(): number {
    switch (this.tagSize) {
      case 'small': return 10;
      case 'large': return 14;
      default: return 12;
    }
  }

  private getPadding(): number {
    switch (this.tagSize) {
      case 'small': return 4;
      case 'large': return 8;
      default: return 6;
    }
  }

  private getTextColor(): ResourceColor {
    return this.isOutline ? this.tagColor : this.tagTextColor;
  }
}