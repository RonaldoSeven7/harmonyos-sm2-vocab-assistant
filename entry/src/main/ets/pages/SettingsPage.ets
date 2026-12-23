import router from '@ohos.router';
import prompt from '@ohos.promptAction';
import { PersistenceV2 } from '@kit.ArkUI';
import { AppConstants } from '../constants/AppConstants';
import { DbHelper } from '../dbUtil/DbHelper';
import common from '@ohos.app.ability.common';

const TAG: string = 'SettingsPage';

interface DialogButton {
  text: string;
  color: string;
}

@Entry
@ComponentV2
export struct SettingsPage {
  @Local storageData: AppConstants = PersistenceV2.connect(AppConstants, () => new AppConstants())!
  @Local currentBookName: string = '四级考纲词汇';
  @Local totalWords: number = 0;
  @Local loading: boolean = false;
  private dbHelper: DbHelper | null = null;

  async aboutToAppear() {
    await this.loadData();
  }

  async loadData() {
    try {
      this.loading = true;

      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (context) {
        this.dbHelper = DbHelper.instance(context);
        await this.dbHelper.init();
      }

      const isCet4 = this.storageData.isCet4;
      this.currentBookName = isCet4 ? '四级考纲词汇' : '六级考纲词汇';

      if (this.dbHelper) {
        if (isCet4) {
          this.totalWords = await this.dbHelper.cet4WordDao().getCount();
        } else {
          this.totalWords = await this.dbHelper.cet6WordDao().getCount();
        }
      }

      this.loading = false;
    } catch (error) {
      const err = error as Error;
      this.loading = false;
      prompt.showToast({ message: '加载数据失败', duration: 2000 });
    }
  }

  build() {
    Column({ space: 0 }) {
      this.buildNavBar()

      if (this.loading) {
        this.buildLoadingView()
      } else {
        Scroll() {
          Column({ space: 0 }) {
            this.buildBookSection()

            this.buildGoalSettings()
          }
          .width('100%')
          .padding({ bottom: 20 })
        }
        .width('100%')
        .flexGrow(1).align(Alignment.Top)
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FA')
  }

  @Builder
  buildNavBar() {
    Row({ space: 12 }) {
      Image($r('app.media.ic_back'))
        .width(24)
        .height(24)
        .objectFit(ImageFit.Contain)
        .onClick(() => {
          router.back();
        })

      Text('学习设置')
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
  }

  @Builder
  buildLoadingView() {
    Column() {
      LoadingProgress()
        .width(40)
        .height(40)
        .color('#007DFF')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildBookSection() {
    Column({ space: 16 }) {
      Text('当前学习词书')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(Color.Black)
        .width('100%')

      Row({ space: 16 }) {
        Column() {
          if (this.storageData.isCet4) {
            Image($r('app.media.cover_image_cet4'))
              .width(60)
              .height(80)
              .borderRadius(8)
              .objectFit(ImageFit.Cover)
          } else {
            Image($r('app.media.cover_image_cet6'))
              .width(60)
              .height(80)
              .borderRadius(8)
              .objectFit(ImageFit.Cover)
          }
        }

        Column({ space: 8 }) {
          Text(this.currentBookName)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.Black)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Text(`${this.totalWords} 个单词`)
            .fontSize(14)
            .fontColor('#666666')
        }
        .alignItems(HorizontalAlign.Start)
        .flexGrow(1)

        Image($r('app.media.ic_arrow_right'))
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.White)
      .borderRadius(12)
      .onClick(() => {
        this.showBookSelector();
      })
    }
    .width('100%')
    .padding(16)
  }

  showBookSelector() {
    const buttons: DialogButton[] = [
      { text: '四级考纲词汇', color: '#007DFF' },
      { text: '六级考纲词汇', color: '#007DFF' }
    ];

    prompt.showDialog({
      title: '选择学习词书',
      message: '请选择要学习的词书',
      buttons: buttons
    }).then((result) => {
      if (result.index === 0) {
        this.selectBook(true);
      } else if (result.index === 1) {
        this.selectBook(false);
      }
    }).catch((error: Error) => {
    });
  }

  async selectBook(isCet4: boolean) {
    try {

      this.storageData.isCet4 = isCet4;
      this.currentBookName = isCet4 ? '四级考纲词汇' : '六级考纲词汇';

      if (this.dbHelper) {
        if (isCet4) {
          this.totalWords = await this.dbHelper.cet4WordDao().getCount();
        } else {
          this.totalWords = await this.dbHelper.cet6WordDao().getCount();
        }
      }

      prompt.showToast({
        message: `已切换到${this.currentBookName}`,
        duration: 2000
      });
    } catch (error) {
      const err = error as Error;
      prompt.showToast({ message: `切换词书失败: ${err.message}`, duration: 2000 });
    }
  }

  @Builder
  buildGoalSettings() {
    Column({ space: 20 }) {
      Text('学习目标设置')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(Color.Black)
        .width('100%')

      Column({ space: 12 }) {
        Row() {
          Text('每日新词数量')
            .fontSize(16)
            .fontColor('#333333')
            .flexGrow(1)

          Text(`${this.storageData.dailyGoal}词`)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#007DFF')
        }
        .width('100%')

        Slider({
          value: this.storageData.dailyGoal,
          min: 5,
          max: 100,
          step: 5,
          style: SliderStyle.OutSet
        })
          .width('100%')
          .height(40)
          .blockColor('#007DFF')
          .trackColor('#E8F3FF')
          .selectedColor('#007DFF')
          .onChange((value: number) => {
            this.storageData.dailyGoal = Math.round(value);
          })

        Row() {
          Text('5词')
            .fontSize(12)
            .fontColor('#999999')

          Blank()

          Text('100词')
            .fontSize(12)
            .fontColor('#999999')
        }
        .width('100%')
      }
      .width('100%')
      .padding(20)
      .backgroundColor(Color.White)
      .borderRadius(12)

      Column({ space: 12 }) {
        Row() {
          Text('每日复习数量')
            .fontSize(16)
            .fontColor('#333333')
            .flexGrow(1)

          Text(`${this.storageData.reviewGoal}词`)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#52C41A')
        }
        .width('100%')

        Slider({
          value: this.storageData.reviewGoal,
          min: 5,
          max: 50,
          step: 5,
          style: SliderStyle.OutSet
        })
          .width('100%')
          .height(40)
          .blockColor('#52C41A')
          .trackColor('#F6FFED')
          .selectedColor('#52C41A')
          .onChange((value: number) => {
            this.storageData.reviewGoal = Math.round(value);
          })

        Row() {
          Text('5词')
            .fontSize(12)
            .fontColor('#999999')

          Blank()

          Text('50词')
            .fontSize(12)
            .fontColor('#999999')
        }
        .width('100%')
      }
      .width('100%')
      .padding(20)
      .backgroundColor(Color.White)
      .borderRadius(12)
    }
    .width('100%')
    .padding(16)
  }
}
