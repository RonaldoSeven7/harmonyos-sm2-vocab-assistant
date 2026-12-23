import router from '@ohos.router';
import { PersistenceV2 } from '@kit.ArkUI';
import { AppConstants } from '../constants/AppConstants';
import { DbHelper } from '../dbUtil/DbHelper';
import { LearningCalendarBean } from '../dbUtil/bean/LearningCalendarBean';
import { CET4WordDao } from '../dbUtil/dao/CET4WordDao';
import { CET6WordDao } from '../dbUtil/dao/CET6WordDao';
import { CET4WordBean } from '../dbUtil/bean/CET4WordBean';
import { CET6WordBean } from '../dbUtil/bean/CET6WordBean';
import { WordPrefUtil } from '../utils/WordPrefUtil';
import DateUtils from '../utils/DateUtils';
import common from '@ohos.app.ability.common';
import { BarChart } from '../components/chart/BarChart';

const TAG: string = 'LearningStatisticsPage';

interface LearningRecord {
  date: string;
  wordCount: number;
  words: WordItem[];
}

interface WordItem {
  id: number;
  word: string;
  phonetic: string;
  translations: string;
}

@Entry
@ComponentV2
export struct LearningStatisticsPage {
  @Local storageData: AppConstants = PersistenceV2.connect(AppConstants, () => new AppConstants())!
  @Local learningRecords: LearningRecord[] = [];
  @Local loading: boolean = false;
  @Local chartData: number[] = [];
  @Local chartLabels: string[] = [];
  @Local chartType: 'week' | 'month' = 'week';
  @Local totalWords: number = 0;
  @Local averageWords: number = 0;
  @Local chartPeriodWords: number = 0;
  @Local chartScrollWidth: number = 0;

  private dbHelper: DbHelper | null = null;

  async aboutToAppear() {
    await this.loadLearningRecords();
  }

  async loadLearningRecords() {
    try {
      this.loading = true;
      
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (!context) {
        this.loading = false;
        return;
      }

      this.dbHelper = DbHelper.instance(context);
      await this.dbHelper.init();

      const allCalendarRecords = await this.dbHelper.learningCalendarDao().getByUserId(
        this.storageData.currentUserId
      );

      const today = new Date();
      const currentYear = today.getFullYear();
      const currentMonth = today.getMonth();
      const yearMonth = `${currentYear}-${(currentMonth + 1).toString().padStart(2, '0')}`;
      
      const calendarRecords = allCalendarRecords.filter(record => 
        record.learningDate.startsWith(yearMonth)
      );

      const isCet4 = this.storageData.isCet4;
      let allLearnedWordIds: number[] = [];
      if (isCet4) {
        const wordDao: CET4WordDao = this.dbHelper.cet4WordDao();
        const learnedWordIds = await this.getLearnedWordIds(context, isCet4);
        allLearnedWordIds = learnedWordIds;
      } else {
        const wordDao: CET6WordDao = this.dbHelper.cet6WordDao();
        const learnedWordIds = await this.getLearnedWordIds(context, isCet4);
        allLearnedWordIds = learnedWordIds;
      }

      const records: LearningRecord[] = [];
      for (const record of calendarRecords) {
        const words: WordItem[] = [];
        
        if (record.wordCount > 0 && allLearnedWordIds.length > 0) {
          const sampleWordIds = allLearnedWordIds.slice(0, Math.min(record.wordCount, 10));
          for (const wordId of sampleWordIds) {
            let wordBean: CET4WordBean | CET6WordBean | null = null;
            if (isCet4) {
              const wordDao: CET4WordDao = this.dbHelper!.cet4WordDao();
              wordBean = await wordDao.getById(wordId);
            } else {
              const wordDao: CET6WordDao = this.dbHelper!.cet6WordDao();
              wordBean = await wordDao.getById(wordId);
            }
            
            if (wordBean) {
              let translations: string[] = [];
              try {
                const transJsonArray = JSON.parse(wordBean.translations || '[]') as Array<Record<string, string>>;
                if (Array.isArray(transJsonArray)) {
                  translations = transJsonArray.map((item: Record<string, string>): string => {
                    return item.translation || item.trans || String(item) || '';
                  });
                }
              } catch (e) {
                translations = [wordBean.translations || ''];
              }

              words.push({
                id: wordBean.id || 0,
                word: wordBean.word || '',
                phonetic: wordBean.us || wordBean.uk || '',
                translations: translations.join('; ')
              });
            }
          }
        }

        records.push({
          date: record.learningDate,
          wordCount: record.wordCount,
          words: words
        });
      }

      this.learningRecords = records;
      this.prepareChartData();
      this.loading = false;
    } catch (error) {
      const err = error as Error;
      this.loading = false;
    }
  }

  private prepareChartData() {
    const today = new Date();
    const daysToShow = this.chartType === 'week' ? 7 : 30;
    const chartDataMap: Map<string, number> = new Map();
    const chartLabelsArray: string[] = [];
    const chartDataArray: number[] = [];

    // 生成日期标签和数据（从最早到最新）
    for (let i = daysToShow - 1; i >= 0; i--) {
      const date = new Date(today);
      date.setDate(date.getDate() - i);
      const dateStr = DateUtils.formatDate(date, 'yyyy-MM-dd');
      const label = this.chartType === 'week' 
        ? this.getWeekDayLabel(date)
        : DateUtils.formatDate(date, 'MM/dd');
      
      chartLabelsArray.push(label);
      chartDataMap.set(dateStr, 0);
    }

    // 填充实际数据
    for (const record of this.learningRecords) {
      const dateStr: string = record.date;
      if (chartDataMap.has(dateStr)) {
        chartDataMap.set(dateStr, record.wordCount);
      }
    }

    // 转换为数组
    for (let i = 0; i < chartLabelsArray.length; i++) {
      const date = new Date(today);
      date.setDate(date.getDate() - (daysToShow - 1 - i));
      const dateStr = DateUtils.formatDate(date, 'yyyy-MM-dd');
      chartDataArray.push(chartDataMap.get(dateStr) || 0);
    }

    // 如果是30天视图，逆序输出（最新的在右边）
    if (this.chartType === 'month') {
      this.chartData = chartDataArray.reverse();
      this.chartLabels = chartLabelsArray.reverse();
    } else {
      this.chartData = chartDataArray;
      this.chartLabels = chartLabelsArray;
    }

    // 计算统计数据
    const validData = chartDataArray.filter(v => v > 0);
    this.totalWords = chartDataArray.reduce((sum, val) => sum + val, 0);
    this.averageWords = validData.length > 0 
      ? Math.round(this.totalWords / validData.length) 
      : 0;
    
    // 计算当前时间段内的单词数
    this.chartPeriodWords = chartDataArray.reduce((sum, val) => sum + val, 0);
    
    // 计算图表需要的宽度（用于30天滑动）
    if (this.chartType === 'month') {
      const barWidth = 24; // 增加柱宽
      const barSpacing = 8; // 增加间距
      const totalBarWidth = barWidth + barSpacing;
      this.chartScrollWidth = chartDataArray.length * totalBarWidth - barSpacing + 100; // 100是左右padding，给标签更多空间
    } else {
      this.chartScrollWidth = 0; // 7天不需要滑动
    }
  }

  private getWeekDayLabel(date: Date): string {
    const weekdays = ['日', '一', '二', '三', '四', '五', '六'];
    const day = date.getDay();
    const dayOfMonth = date.getDate();
    return `${dayOfMonth}日\n周${weekdays[day]}`;
  }

  private async getLearnedWordIds(context: common.UIAbilityContext, isCet4: boolean): Promise<number[]> {
    return await WordPrefUtil.getLearnedWordIdList(isCet4, context);
  }

  private formatDateDisplay(dateStr: string): string {
    const date = DateUtils.parseDate(dateStr);
    if (!date) return dateStr;
    
    const today = new Date();
    const yesterday = new Date(today);
    yesterday.setDate(yesterday.getDate() - 1);
    
    if (DateUtils.isSameDay(date, today)) {
      return '今天';
    } else if (DateUtils.isSameDay(date, yesterday)) {
      return '昨天';
    } else {
      return DateUtils.formatDate(date, 'MM月dd日');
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

        Text('学习统计')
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

      if (this.loading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color('#007DFF')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.learningRecords.length === 0) {
        Column() {
          Text('暂无学习记录')
            .fontSize(16)
            .fontColor('#999999')
            .margin({ top: 20 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 16 }) {
            this.buildChartSection()

            this.buildStatisticsCards()

            this.buildRecordsList()
          }
          .width('100%')
          .padding({ top: 12, bottom: 16 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FA')
  }

  @Builder
  buildChartSection() {
    Column({ space: 12 }) {
      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text('学习趋势')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.Black)
          
          Text(`共学习 ${this.chartPeriodWords} 个单词`)
            .fontSize(12)
            .fontColor('#666666')
        }
        .flexGrow(1)

        Row({ space: 8 }) {
          Button(this.chartType === 'week' ? '最近7天' : '最近30天', { type: ButtonType.Normal })
            .fontSize(12)
            .height(28)
            .backgroundColor(this.chartType === 'week' ? '#007DFF' : '#F0F0F0')
            .fontColor(this.chartType === 'week' ? Color.White : '#666666')
            .onClick(() => {
              this.chartType = 'week';
              this.prepareChartData();
            })

          Button(this.chartType === 'month' ? '最近30天' : '最近7天', { type: ButtonType.Normal })
            .fontSize(12)
            .height(28)
            .backgroundColor(this.chartType === 'month' ? '#007DFF' : '#F0F0F0')
            .fontColor(this.chartType === 'month' ? Color.White : '#666666')
            .onClick(() => {
              this.chartType = 'month';
              this.prepareChartData();
            })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      if (this.chartType === 'month' && this.chartScrollWidth > 0) {
        Scroll() {
          Column({ space: 8 }) {
            BarChart({
              chartData: this.chartData,
              dataLabels: this.chartLabels,
              barColors: [$r('app.color.primary_color')],
              chartHeight: 220,
              barWidthValue: 24,
              barSpacingValue: 8
            })
          }
          .width(this.chartScrollWidth)
          .padding({ left: 16, right: 16 })
        }
        .width('100%')
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Auto)
      } else {
        Column({ space: 8 }) {
          BarChart({
            chartData: this.chartData,
            dataLabels: this.chartLabels,
            barColors: [$r('app.color.primary_color')],
            chartHeight: 220,
            barWidthValue: 35,
            barSpacingValue: 8
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
    .backgroundColor(Color.White)
  }

  @Builder
  buildStatisticsCards() {
    Row({ space: 12 }) {
      Column({ space: 8 }) {
        Text('累计学习')
          .fontSize(14)
          .fontColor('#666666')

        Row({ space: 4 }) {
          Text(this.totalWords.toString())
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#007DFF')

          Text('个')
            .fontSize(14)
            .fontColor('#999999')
            .margin({ top: 6 })
        }
      }
      .padding(16)
      .backgroundColor(Color.White)
      .borderRadius(12)
      .shadow({
        radius: 4,
        color: '#0A000000',
        offsetX: 0,
        offsetY: 1
      })
      .flexGrow(1)

      Column({ space: 8 }) {
        Text('日均学习')
          .fontSize(14)
          .fontColor('#666666')

        Row({ space: 4 }) {
          Text(this.averageWords.toString())
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#52C41A')

          Text('个')
            .fontSize(14)
            .fontColor('#999999')
            .margin({ top: 6 })
        }
      }
      .padding(16)
      .backgroundColor(Color.White)
      .borderRadius(12)
      .shadow({
        radius: 4,
        color: '#0A000000',
        offsetX: 0,
        offsetY: 1
      })
      .flexGrow(1)
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
  }

  @Builder
  buildRecordsList() {
    Column({ space: 12 }) {
      Row() {
        Text('学习记录')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.Black)
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      Column({ space: 12 }) {
        ForEach(this.learningRecords, (record: LearningRecord, index: number) => {
          Column({ space: 12 }) {
            Row({ space: 8 }) {
              Text(this.formatDateDisplay(record.date))
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor(Color.Black)
                .flexGrow(1)

              Text(`学习了 ${record.wordCount} 个单词`)
                .fontSize(14)
                .fontColor('#666666')
            }
            .width('100%')
            .padding(12)

            if (record.words.length > 0) {
              Column({ space: 8 }) {
                ForEach(record.words.slice(0, 5), (word: WordItem) => {
                  Row({ space: 12 }) {
                    Column({ space: 4 }) {
                      Row({ space: 8 }) {
                        Text(word.word)
                          .fontSize(16)
                          .fontWeight(FontWeight.Medium)
                          .fontColor(Color.Black)

                        if (word.phonetic) {
                          Text(`[${word.phonetic}]`)
                            .fontSize(12)
                            .fontColor('#999999')
                        }
                      }

                      if (word.translations) {
                        Text(word.translations)
                          .fontSize(13)
                          .fontColor('#666666')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                      }
                    }
                    .alignItems(HorizontalAlign.Start)
                    .flexGrow(1)
                  }
                  .width('100%')
                  .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                  .backgroundColor('#F8F9FA')
                  .borderRadius(8)
                }, (word: WordItem) => word.id.toString())
              }
              .width('100%')
              .padding({ left: 16, right: 16, bottom: 12 })
            } else {
              Column() {
                Text('暂无单词详情')
                  .fontSize(14)
                  .fontColor('#999999')
              }
              .width('100%')
              .justifyContent(FlexAlign.Center)
              .padding({ left: 16, right: 16, bottom: 12 })
            }
          }
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius(12)
          .padding({ top: 12 })
          .shadow({
            radius: 4,
            color: '#0A000000',
            offsetX: 0,
            offsetY: 1
          })
        }, (record: LearningRecord) => record.date)
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
    }
    .width('100%')
  }
}

