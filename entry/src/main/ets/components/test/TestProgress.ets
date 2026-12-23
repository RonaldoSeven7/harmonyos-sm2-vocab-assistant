@Component
export struct TestProgress {
  @Prop currentIndex: number = 1;
  @Prop totalCount: number = 10;
  @Prop showNumberFlag: boolean = true;
  @Prop barHeight: number = 8;
  @Prop barBorderRadius: number = 4;

  @Local private progressPercentage: string = '0%';
  @Local private remainingPercentage: string = '100%';
  @Local private currentText: string = '';
  @Local private totalText: string = '';
  @Local private progressColor: ResourceColor = $r('app.color.primary_color');
  @Local private backgroundSecondaryColor: ResourceColor = $r('app.color.background_secondary');
  @Local private textPrimaryColor: ResourceColor = $r('app.color.text_primary');
  @Local private textSecondaryColor: ResourceColor = $r('app.color.text_secondary');

  aboutToAppear() {
    this.updateDisplayData();
  }

  aboutToUpdate() {
    this.updateDisplayData();
  }

  private updateDisplayData(): void {
    this.progressPercentage = this.calculateProgressPercentage();
    this.remainingPercentage = this.calculateRemainingPercentage();

    this.currentText = `第 ${this.currentIndex} 题`;
    this.totalText = `/ ${this.totalCount}`;

    this.progressColor = $r('app.color.primary_color');
    this.backgroundSecondaryColor = $r('app.color.background_secondary');
    this.textPrimaryColor = $r('app.color.text_primary');
    this.textSecondaryColor = $r('app.color.text_secondary');
  }

  private calculateProgressPercentage(): string {
    if (this.totalCount <= 0) return '0%';
    const percentage = (this.currentIndex / this.totalCount) * 100;
    return `${Math.min(Math.max(percentage, 0), 100)}%`;
  }

  private calculateRemainingPercentage(): string {
    if (this.totalCount <= 0) return '100%';
    const percentage = (1 - this.currentIndex / this.totalCount) * 100;
    return `${Math.min(Math.max(percentage, 0), 100)}%`;
  }

  build() {
    Column({ space: 8 }) {
      this.buildProgressBar()

      if (this.showNumberFlag) {
        this.buildNumberDisplay()
      }
    }
    .width('100%')
  }

  @Builder
  private buildProgressBar() {
    Row() {
      Row()
        .width(this.progressPercentage)
        .height(this.barHeight)
        .backgroundColor(this.progressColor)
        .borderRadius(this.barBorderRadius)

      Row()
        .width(this.remainingPercentage)
        .height(this.barHeight)
        .backgroundColor(this.backgroundSecondaryColor)
        .borderRadius(this.barBorderRadius)
    }
    .width('100%')
    .borderRadius(this.barBorderRadius)
    .clip(true)
  }

  @Builder
  private buildNumberDisplay() {
    Row() {
      Text(this.currentText)
        .fontSize(14)
        .fontColor(this.textPrimaryColor)
        .fontWeight(FontWeight.Medium)

      Text(this.totalText)
        .fontSize(14)
        .fontColor(this.textSecondaryColor)
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
  }
}