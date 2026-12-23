@ComponentV2
export struct Card {
  @Param cardBackgroundColor: ResourceColor = $r('app.color.background_primary');
  @Param cardBorderRadius: number = 12;
  @Param cardPadding: Padding | number = { top: 16, right: 16, bottom: 16, left: 16 };
  @Param cardMargin: Margin | number = { top: 8, right: 0, bottom: 8, left: 0 };
  @Param cardBorderColor: ResourceColor = $r('app.color.border_color');
  @Param cardBorderWidth: number = 1;
  @Param showShadow: boolean = true;
  @Param shadowElevation: number = 2;

   @BuilderParam content: () => void;

  @Param cardWidth: Length = '100%';

  build() {
    Column() {
       this.content()
    }
    .backgroundColor(this.cardBackgroundColor)
    .borderRadius(this.cardBorderRadius)
    .border({
      width: this.cardBorderWidth,
      color: this.cardBorderColor,
      radius: this.cardBorderRadius
    })
    .padding(this.cardPadding)
    .margin(this.cardMargin)
    .shadow(this.showShadow ? {
      radius: this.shadowElevation * 2,
      color: '#1A000000',
      offsetX: 0,
      offsetY: this.shadowElevation
    } : null)
    .width(this.cardWidth)
  }
}