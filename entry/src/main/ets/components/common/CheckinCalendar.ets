interface calendarDays{ day: number, date: string };
@ComponentV2
export struct CheckinCalendar {
  @Param calendarYear: number = new Date().getFullYear();
  @Param calendarMonth: number = new Date().getMonth();
  @Param checkinDateList: string[] = [];
  @Param @Require onDateClickHandler?: (date: string) => void;
  @Param @Require onMonthChange?: (year: number, month: number) => void;

  @Local private monthNames: string[] = ['一月', '二月', '三月', '四月', '五月', '六月',
    '七月', '八月', '九月', '十月', '十一月', '十二月'];
  @Local private weekDays: string[] = ['日', '一', '二', '三', '四', '五', '六'];
  @Local private daysInMonth: number = 0;
  @Local private firstDayOfWeek: number = 0;
  @Local private calendarDays: Array<calendarDays> = [];
  @Local private emptyCellCount: number[] = [];

  @Local private dayHasCheckedIn: boolean[] = [];

  @Local private dayBackgroundColor: ResourceColor[] = [];
  @Local private dayTextColor: ResourceColor[] = [];
  @Local private dayBorderColor: ResourceColor[] = [];
  @Local private dayBorderWidth: number[] = [];

  aboutToAppear() {
    this.updateDisplayData();
  }

  aboutToUpdate() {
    this.updateDisplayData();
  }

  private updateDisplayData(): void {
    this.monthNames = ['一月', '二月', '三月', '四月', '五月', '六月',
      '七月', '八月', '九月', '十月', '十一月', '十二月'];
    this.weekDays = ['日', '一', '二', '三', '四', '五', '六'];

    this.daysInMonth = this.getDaysInMonth(this.calendarYear, this.calendarMonth);
    this.firstDayOfWeek = this.getFirstDayOfMonth(this.calendarYear, this.calendarMonth);
    this.calendarDays = this.generateCalendarDays();

    this.emptyCellCount = [];
    for (let i = 0; i < this.firstDayOfWeek; i++) {
      this.emptyCellCount.push(i);
    }

    this.computeRowsTemplate();

    this.precomputeDayStates();

    this.precomputeDayStyles();
  }

  private generateCalendarDays(): Array<calendarDays> {
    const days: Array<calendarDays> = [];

    if (this.calendarYear === 0 || this.calendarMonth < 0 || this.calendarMonth > 11) {
      return days;
    }

    for (let day = 1; day <= this.daysInMonth; day++) {
      const date = this.formatDate(this.calendarYear, this.calendarMonth, day);
      days.push({ day, date });
    }

    return days;
  }

  private precomputeDayStates(): void {
    this.dayHasCheckedIn = [];

    for (let i = 0; i < this.calendarDays.length; i++) {
      const dayInfo = this.calendarDays[i];
      this.dayHasCheckedIn.push(this.checkinDateList.includes(dayInfo.date));
    }
  }

  private precomputeDayStyles(): void {
    this.dayBackgroundColor = [];
    this.dayTextColor = [];
    this.dayBorderColor = [];
    this.dayBorderWidth = [];

    for (let i = 0; i < this.calendarDays.length; i++) {
      const hasCheckedIn = this.dayHasCheckedIn[i];

      this.dayBackgroundColor.push(this.getBackgroundColor(hasCheckedIn));
      this.dayTextColor.push(this.getTextColor(hasCheckedIn));
      this.dayBorderColor.push(this.getBorderColor(hasCheckedIn));
      this.dayBorderWidth.push(this.getBorderWidth(hasCheckedIn));
    }
  }

  build() {
    Column({ space: 8 }) {
      this.buildMonthHeader()

      this.buildWeekDays()

      this.buildCalendarGrid()

      this.buildLegend()
    }
    .padding(16)
    .height(250)
    .borderRadius(16)
    .width('100%')
  }

  @Builder
  private buildMonthHeader() {
    Row() {
      Text(`${this.calendarYear}年 ${this.monthNames[this.calendarMonth]}`)
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .padding({ bottom: 12 })
    .border({
      width: { bottom: 1 },
      color: $r('app.color.border_color')
    })
  }

  @Builder
  private buildWeekDays() {
    Row() {
      ForEach(this.weekDays, (day: string) => {
        Text(day)
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .fontWeight(FontWeight.Medium)
          .width('14.28%')
          .textAlign(TextAlign.Center)
      }, (day: string) => day)
    }
    .width('100%')
    .padding({ bottom: 8 })
  }

  @Local private rowsTemplate: string = '1fr 1fr 1fr 1fr 1fr 1fr';

  private computeRowsTemplate(): void {
    const totalCells = this.firstDayOfWeek + this.calendarDays.length;
    const rows = Math.max(1, Math.ceil(totalCells / 7));
    const rowsTemplateArray: string[] = [];
    for (let i = 0; i < rows; i++) {
      rowsTemplateArray.push('1fr');
    }
    this.rowsTemplate = rowsTemplateArray.join(' ');
  }

  @Builder
  private buildCalendarGrid() {
    Grid() {
      this.buildEmptyCells()
      ForEach(this.calendarDays, (item: calendarDays, index: number) => {
        GridItem() {
          this.buildDayCell(index)
        }
      }, (item: calendarDays) => item.date)
    }
    .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr')
    .rowsTemplate(this.rowsTemplate)
    .columnsGap(2)
    .width('100%')
  }

  @Builder
  private buildEmptyCells() {
    ForEach(this.emptyCellCount, (index: number) => {
      GridItem() {
      }
    }, (index: number) => index.toString())
  }

  @Builder
  private buildDayCell(index: number) {

    Column({ space: 2 }) {
      Text(this.calendarDays[index].day.toString())
        .fontSize(14)
        .fontColor(this.dayTextColor[index])
        .fontWeight(FontWeight.Normal)
        .textAlign(TextAlign.Center)
        .width(32)
        .height(32)
        .backgroundColor(this.dayBackgroundColor[index])
        .border({
          width: this.dayBorderWidth[index],
          color: this.dayBorderColor[index],
          radius: 16
        })
        .borderRadius(16)

      if (this.dayHasCheckedIn[index]) {
        Circle({ width: 6, height: 6 })
          .fill($r('app.color.success_color'))
      }
    }
    .width('100%')
    .height(40)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  private buildLegend() {
    Row({ space: 16 }) {
      Row({ space: 4 }) {
        Circle({ width: 6, height: 6 })
          .fill($r('app.color.success_color'))

        Text('已学习')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .padding({ top: 12 })
    .border({
      width: { top: 1 },
      color: $r('app.color.border_color')
    })
  }

  private getBackgroundColor(hasCheckedIn: boolean): ResourceColor {
    return $r('app.color.background_primary');
  }

  private getTextColor(hasCheckedIn: boolean): ResourceColor {
    return $r('app.color.text_primary');
  }

  private getBorderColor(hasCheckedIn: boolean): ResourceColor {
    return $r('app.color.border_color');
  }

  private getBorderWidth(hasCheckedIn: boolean): number {
    return 1;
  }

  private changeMonth(delta: number): void {
    let newYear: number = this.calendarYear;
    let newMonth: number = this.calendarMonth + delta;

    if (newMonth < 0) {
      newYear--;
      newMonth = 11;
    } else if (newMonth > 11) {
      newYear++;
      newMonth = 0;
    }

    if (this.onMonthChange) {
      this.onMonthChange(newYear, newMonth);
    }
  }

  private getDaysInMonth(year: number, month: number): number {
    if (year === 0 || month < 0 || month > 11) {
      return 0;
    }
    return new Date(year, month + 1, 0).getDate();
  }

  private getFirstDayOfMonth(year: number, month: number): number {
    if (year === 0 || month < 0 || month > 11) {
      return 0;
    }
    return new Date(year, month, 1).getDay();
  }

  private formatDate(year: number, month: number, day: number): string {
    if (year === 0 || month < 0 || month > 11) {
      return '';
    }
    const date = new Date(year, month, day);
    return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`;
  }
}