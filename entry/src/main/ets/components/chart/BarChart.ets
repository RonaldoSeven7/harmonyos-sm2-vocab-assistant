@ComponentV2
export struct BarChart {
  @Param chartTitle: string = '';
  @Param chartData: number[] = [];
  @Param dataLabels: string[] = [];
  @Param barColors: ResourceColor[] = [$r('app.color.primary_color')];
  @Param chartHeight: number = 200;
  @Param barWidthValue: number = 30;
  @Param barSpacingValue: number = 12;
  @Param showValueFlag: boolean = true;
  @Param showGridFlag: boolean = true;
  @Param isHorizontal: boolean = false;

  @Local private chartWidthValue: number = 0;
  @Local private gridLineCount: number = 5;
  @Local private gridLineColor: ResourceColor = $r('app.color.border_color');
  @Local private maxDataValue: number = 1;
  @Local private verticalChartHeight: number = 160;
  @Local private totalBarWidth: number = 42;
  @Local private totalWidthNeeded: number = 0;
  @Local private startXPosition: number = 0;
  @Local private horizontalChartHeight: number = 180;
  @Local private horizontalBarHeight: number = 20;
  @Local private horizontalStartY: number = 0;
  @Local private shouldShowVerticalBars: boolean = false;
  @Local private shouldShowHorizontalBars: boolean = false;
  @Local private shouldShowGrid: boolean = false;
  @Local private shouldShowLabels: boolean = false;

  @Local private horizontalBarWidths: number[] = [];
  @Local private horizontalBarYs: number[] = [];
  @Local private horizontalBarColors: ResourceColor[] = [];

  @Local private verticalBarHeights: number[] = [];
  @Local private verticalBarXs: number[] = [];
  @Local private verticalBarYs: number[] = [];
  @Local private verticalBarColors: ResourceColor[] = [];

  @Local private labelXPositions: number[] = [];

  aboutToAppear() {
    this.updateDisplayData();
  }

  aboutToUpdate() {
    this.updateDisplayData();
  }

  private updateDisplayData(): void {
    this.gridLineCount = 5;
    this.gridLineColor = $r('app.color.border_color');

    this.verticalChartHeight = this.chartHeight - 40;
    this.totalBarWidth = this.barWidthValue + this.barSpacingValue;
    this.horizontalChartHeight = this.chartHeight - 20;
    this.horizontalBarHeight = 20;

    this.maxDataValue = this.calculateMaxDataValue();

    if (this.chartWidthValue > 0 && this.chartData.length > 0) {
      this.totalWidthNeeded = this.chartData.length * this.totalBarWidth - this.barSpacingValue;
      this.startXPosition = (this.chartWidthValue - this.totalWidthNeeded) / 2;
      this.horizontalStartY = (this.horizontalChartHeight - this.chartData.length * (this.horizontalBarHeight + 4)) / 2;
    } else {
      this.totalWidthNeeded = 0;
      this.startXPosition = 0;
      this.horizontalStartY = 0;
    }

    this.precomputeHorizontalBarData();
    this.precomputeVerticalBarData();
    this.precomputeLabelPositions();

    this.shouldShowVerticalBars = this.chartData.length > 0 && !this.isHorizontal && this.chartWidthValue > 0;
    this.shouldShowHorizontalBars = this.chartData.length > 0 && this.isHorizontal && this.chartWidthValue > 0;
    this.shouldShowGrid = this.showGridFlag;
    this.shouldShowLabels = this.dataLabels.length > 0 && !this.isHorizontal && this.chartWidthValue > 0;
  }

  private calculateMaxDataValue(): number {
    if (this.chartData.length === 0) {
      return 1;
    }
    let max = this.chartData[0];
    for (let i = 1; i < this.chartData.length; i++) {
      if (this.chartData[i] > max) {
        max = this.chartData[i];
      }
    }
    return max;
  }

  private precomputeHorizontalBarData(): void {
    this.horizontalBarWidths = [];
    this.horizontalBarYs = [];
    this.horizontalBarColors = [];

    if (this.chartData.length === 0 || this.chartWidthValue === 0) {
      return;
    }

    for (let i = 0; i < this.chartData.length; i++) {
      const value = this.chartData[i];
      const barWidth = (value / this.maxDataValue) * (this.chartWidthValue - 60);
      const y = this.horizontalStartY + i * (this.horizontalBarHeight + 4);
      const color = this.barColors[i % this.barColors.length];

      this.horizontalBarWidths.push(barWidth);
      this.horizontalBarYs.push(y);
      this.horizontalBarColors.push(color);
    }
  }

  private precomputeVerticalBarData(): void {
    this.verticalBarHeights = [];
    this.verticalBarXs = [];
    this.verticalBarYs = [];
    this.verticalBarColors = [];

    if (this.chartData.length === 0 || this.chartWidthValue === 0) {
      return;
    }

    for (let i = 0; i < this.chartData.length; i++) {
      const value = this.chartData[i];
      const barHeight = (value / this.maxDataValue) * this.verticalChartHeight;
      const x = this.startXPosition + i * this.totalBarWidth;
      const y = this.verticalChartHeight - barHeight + 20;
      const color = this.barColors[i % this.barColors.length];

      this.verticalBarHeights.push(barHeight);
      this.verticalBarXs.push(x);
      this.verticalBarYs.push(y);
      this.verticalBarColors.push(color);
    }
  }

  private precomputeLabelPositions(): void {
    this.labelXPositions = [];

    if (this.chartWidthValue === 0 || this.chartData.length === 0) {
      return;
    }

    for (let i = 0; i < this.dataLabels.length; i++) {
      const x = this.startXPosition + i * this.totalBarWidth + this.barWidthValue / 2;
      this.labelXPositions.push(x - 25); // 调整位置以适应更宽的标签
    }
  }

  build() {
    Column({ space: 12 }) {
      if (this.chartTitle) {
        Text(this.chartTitle)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .width('100%')
          .textAlign(TextAlign.Start)
      }

      Stack() {
        if (this.shouldShowGrid) {
          this.buildGrid()
        }

        if (this.shouldShowVerticalBars) {
          this.buildVerticalBars()
        }

        if (this.shouldShowHorizontalBars) {
          this.buildHorizontalBars()
        }

        if (this.shouldShowLabels) {
          this.buildLabels()
        }
      }
      .width('100%')
      .height(this.chartHeight)
      .onAreaChange((oldValue: Area, newValue: Area) => {
        this.chartWidthValue =  Number(newValue.width);
        this.updateDisplayData();
      })
    }
    .width('100%')
  }

  @Builder
  private buildGrid() {
    if (this.isHorizontal) {
      Row() {
        ForEach(Array.from({ length: this.gridLineCount + 1 }), (item: object, index: number) => {
          Column() {
            Line()
              .width(1)
              .height('100%')
              .backgroundColor(this.gridLineColor)
              .opacity(0.3)
          }
          .width(this.chartWidthValue / this.gridLineCount)
          .height(this.chartHeight)
        }, (index: number) => `grid-h-${index}`)
      }
      .width('100%')
      .height(this.chartHeight)
    } else {
      Column() {
        ForEach(Array.from({ length: this.gridLineCount + 1 }),(item: object, index: number) => {
          Row() {
            Line()
              .width('100%')
              .height(1)
              .backgroundColor(this.gridLineColor)
              .opacity(0.3)
          }
          .width('100%')
          .height(this.chartHeight / this.gridLineCount)
        }, (index: number) => `grid-v-${index}`)
      }
      .width('100%')
      .height(this.chartHeight)
    }
  }

  @Builder
  private buildVerticalBars() {
    ForEach(this.chartData, (value: number, index: number) => {
      this.buildSingleVerticalBar(index);
    }, (value: number, index: number) => `${value}-${index}`)
  }

  @Builder
  private buildSingleVerticalBar(index: number) {
    if (this.chartWidthValue === 0) {
      Blank()
    }else{
      Row() {
        Blank()
      }
      .width(this.barWidthValue)
      .height(this.verticalBarHeights[index])
      .backgroundColor(this.verticalBarColors[index])
      .borderRadius(4)
      .position({
        x: this.verticalBarXs[index],
        y: this.verticalBarYs[index]
      })

      if (this.showValueFlag && this.verticalBarHeights[index] > 20) {
        Text(this.chartData[index].toString())
          .fontSize(10)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .width(this.barWidthValue)
          .textAlign(TextAlign.Center)
          .position({
            x: this.verticalBarXs[index],
            y: this.verticalBarYs[index] - 18
          })
      }
    }
  }

  @Builder
  private buildHorizontalBars() {
    ForEach(this.chartData, (value: number, index: number) => {
      this.buildSingleHorizontalBar(index);
    }, (value: number, index: number) => `${value}-${index}`)
  }

  @Builder
  private buildSingleHorizontalBar(index: number) {
    if (this.chartData.length === 0 || this.chartWidthValue === 0) {
      Blank()
    }else{
      Row({ space: 4 }) {
        if (this.dataLabels[index]) {
          Text(this.dataLabels[index])
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .width(50)
            .textAlign(TextAlign.End)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }

        Row()
          .width(this.horizontalBarWidths[index])
          .height(this.horizontalBarHeight)
          .backgroundColor(this.horizontalBarColors[index])
          .borderRadius(4)

        if (this.showValueFlag && this.horizontalBarWidths[index] > 30) {
          Text(this.chartData[index].toString())
            .fontSize(10)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)
            .margin({ left: 4 })
        }
      }
      .position({ x: 0, y: this.horizontalBarYs[index] })
      .width(this.chartWidthValue)
    }

  }

  @Builder
  private buildLabels() {
    ForEach(this.dataLabels, (label: string, index: number) => {
      if (this.chartWidthValue === 0) {
        Blank()
      }else{
        Text(label)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .position({ x: this.labelXPositions[index], y: this.verticalChartHeight + 25 })
          .width(50)
          .textAlign(TextAlign.Center)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
    }, (label: string, index: number) => `${label}-${index}`)
  }
}