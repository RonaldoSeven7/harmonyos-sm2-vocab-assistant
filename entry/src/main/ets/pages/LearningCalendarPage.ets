import router from '@ohos.router';
import { DbHelper } from '../dbUtil/DbHelper';
import { CheckinCalendar } from '../components/common/CheckinCalendar';
import common from '@ohos.app.ability.common';

const TAG: string = 'LearningCalendarPage';

interface MonthInfoWithDates {
  year: number;
  month: number;
  learningDates: string[];
}

@Entry
@ComponentV2
export struct LearningCalendarPage {
  @Local private dbHelper?: DbHelper;
  @Local private monthList: MonthInfoWithDates[] = [];
  @Local private isLoading: boolean = true;

  async aboutToAppear() {
    await this.loadCalendarData();
  }

  

  private async loadCalendarData(): Promise<void> {
    try {
      this.isLoading = true;
      const uiContext = this.getUIContext().getHostContext()
      const context = uiContext as common.UIAbilityContext;
      if (!context) {
        this.isLoading = false;
        return;
      }

      this.dbHelper = DbHelper.instance(context);
      await this.dbHelper.init();

      const monthsWithRecords = await this.dbHelper.learningCalendarDao().getMonthsWithLearningRecords();

      this.monthList = [];
      for (let i = 0; i < monthsWithRecords.length; i++) {
        const monthInfo = monthsWithRecords[i];
        const monthForQuery = monthInfo.month + 1;
        const learningDates = await this.dbHelper.learningCalendarDao().getLearningDatesByMonth(
          monthInfo.year,
          monthForQuery
        );

        this.monthList.push({
          year: monthInfo.year,
          month: monthInfo.month,
          learningDates: learningDates
        });
      }

      this.isLoading = false;
    } catch (error) {
      const err = error as Error;
      this.isLoading = false;
    }
  }

  build() {
    Column({ space: 0 }) {
      Row({ space: 12 }) {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .onClick(() => {
            router.back();
          })

        Text('学习日历')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.Black)
          .flexGrow(1)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .border({ width: { bottom: 1 }, color: '#F0F0F0' })

      if (this.isLoading) {
        Column() {
          Text('加载中...')
            .fontSize(14)
            .fontColor('#999999')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.monthList.length === 0) {
        Column() {
          Text('暂无学习记录')
            .fontSize(14)
            .fontColor('#999999')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 8 }) {
            ForEach(this.monthList, (monthInfo: MonthInfoWithDates, index: number) => {
              CheckinCalendar({
                calendarYear: monthInfo.year,
                calendarMonth: monthInfo.month,
                checkinDateList: monthInfo.learningDates,
                onDateClickHandler: (date: string) => {
                },
                onMonthChange: (year: number, month: number) => {
                }
              })
            }, (monthInfo: MonthInfoWithDates, index: number) => `${monthInfo.year}-${monthInfo.month}`)
          }
          .width('100%')
          .padding(16)
        }.align(Alignment.Top)
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FA')
  }
}
