import prompt from '@ohos.promptAction';
import router from '@ohos.router';
import { PersistenceV2 } from '@kit.ArkUI';
import { AppConstants } from '../constants/AppConstants';
import { DbHelper } from '../dbUtil/DbHelper';
import { WordPrefUtil } from '../utils/WordPrefUtil';
import common from '@ohos.app.ability.common';

const TAG: string = 'ProfilePage';

interface MenuItem {
  id: string;
  title: string;
  icon: Resource;
  action: () => void;
}


@Entry
@ComponentV2
export struct ProfilePage {
  @Local storageData: AppConstants = PersistenceV2.connect(AppConstants, () => new AppConstants())!
  @Local studyDays: number = 0;
  @Local totalWords: number = 125;
  @Local masteredWords: number = 89;
  @Local showEditDialog: boolean = false;
  @Local editUserName: string = '';
  @Local calendarData: Map<string, number> = new Map();
  private dbHelper: DbHelper | null = null;

  async aboutToAppear() {
    this.editUserName = this.storageData.userName;

    await this.loadCalendarData();
    
    await this.loadStatistics();
  }

  async loadCalendarData() {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (!context) {
        return;
      }

      this.dbHelper = DbHelper.instance(context);
      await this.dbHelper.init();

      const recentDays = await this.dbHelper.learningCalendarDao().getRecentDays(
        this.storageData.currentUserId,
        7
      );

      this.calendarData = recentDays;
    } catch (error) {
      const err = error as Error;
    }
  }

  async loadStatistics() {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (!context) {
        return;
      }

      if (!this.dbHelper) {
        this.dbHelper = DbHelper.instance(context);
        await this.dbHelper.init();
      }

      const isCet4 = this.storageData.isCet4;
      const userId = this.storageData.currentUserId || 'default_user';
      
      this.studyDays = this.storageData.checkinDays || 0;
      
      try {
        const continuousDays = await this.dbHelper.learningCalendarDao().getContinuousLearningDays(userId);
        if (continuousDays > 0 && continuousDays > this.studyDays) {
          this.studyDays = continuousDays;
        } else {
        }
      } catch (error) {
        const err = error as Error;
      }
      
      const learnedWordIds = await WordPrefUtil.getLearnedWordIdList(isCet4, context);
      const learnedCount = learnedWordIds.length;
      
      const errWordIds = await WordPrefUtil.getErrWordIdList(isCet4, context);
      const errCount = errWordIds.length;
      
      this.totalWords = learnedCount + errCount;
      
      this.masteredWords = learnedCount;
      
    } catch (error) {
      const err = error as Error;
      this.studyDays = this.storageData.checkinDays || 0;
    }
  }

  private menuItems: MenuItem[] = [
    {
      id: 'vocab',
      title: '单词书',
      icon: $r('app.media.ic_vocab'),
      action: () => {
        router.pushUrl({
          url: 'pages/WordBookPage'
        });
      }
    },
    {
      id: 'bookmark',
      title: '生词本',
      icon: $r('app.media.ic_bookmark'),
      action: () => {
        router.pushUrl({
          url: 'pages/UnlearnedWordPage'
        });
      }
    },
    {
      id: 'statistics',
      title: '学习统计',
      icon: $r('app.media.ic_stats'),
      action: () => {
        router.pushUrl({
          url: 'pages/LearningStatisticsPage'
        });
      }
    },
    {
      id: 'settings',
      title: '学习设置',
      icon: $r('app.media.ic_settings'),
      action: () => {
        router.pushUrl({
          url: 'pages/SettingsPage'
        });
      }
    },
    {
      id: 'about',
      title: '关于我们',
      icon: $r('app.media.ic_about'),
      action: () => {
        router.pushUrl({
          url: 'pages/AboutPage'
        });
      }
    }
  ];

  build() {
    Stack() {
      Scroll() {
        Column({ space: 0 }) {
          this.buildUserInfo()

          this.buildStatistics()

          this.buildCalendar()

          this.buildMenu()
        }
        .width('100%')
        .backgroundColor('#F8F9FA')
      }
      .width('100%')
      .height('100%')
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)

      if (this.showEditDialog) {
        this.buildEditNameDialog()
      }
    }
    .width('100%')
    .height('100%')
    .onVisibleAreaChange([0.0, 1.0], async (visi) => {
      if (visi) {
        await this.loadCalendarData();
        await this.loadStatistics();
      }
    })

  }

  @Builder
  buildUserInfo() {
    Column({ space: 16 }) {
      Row({ space: 12 }) {
        Image($r('app.media.ic_avatar'))
          .width(60)
          .height(60)
          .borderRadius(30)
          .backgroundColor('#E6F0FF')
          .objectFit(ImageFit.Contain)

        Column({ space: 4 }) {
          Text(this.storageData.userName)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.Black)

          Text(`已连续学习 ${this.studyDays} 天`)
            .fontSize(14)
            .fontColor('#666')
        }

        Button() {
          Image($r('app.media.ic_edit'))
            .width(20)
            .height(20)
        }
        .width(40)
        .height(40)
        .backgroundColor('#F0F5FF')
        .borderRadius(20)
        .margin({ left: 'auto' })
        .onClick(() => {
          this.showEditNameDialog();
        })
      }
      .width('100%')

      Row({ space: 12 }) {
        Text(this.storageData.isCet4 ? '四级备考中' : '六级备考中')
          .fontSize(12)
          .fontColor('#007DFF')
          .backgroundColor('#E6F0FF')
          .padding({
            left: 8,
            right: 8,
            top: 4,
            bottom: 4
          })
          .borderRadius(4)

        Text('单词达人')
          .fontSize(12)
          .fontColor('#52C41A')
          .backgroundColor('#F6FFED')
          .padding({
            left: 8,
            right: 8,
            top: 4,
            bottom: 4
          })
          .borderRadius(4)
      }
      .width('100%')
      .margin({ left: 130 })
    }
    .width('100%')
    .padding(20)
    .backgroundColor(Color.White)
    .border({ width: { bottom: 1 }, color: '#F0F0F0' })
  }

  @Builder
  buildStatistics() {
    Column({ space: 16 }) {
      Row() {
        Text('我的数据')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.Black)
      }
      .width('90%')
      .justifyContent(FlexAlign.Start)
      .alignItems(VerticalAlign.Center)

      Row({ space: 12 }) {
        Column({ space: 8 }) {
          Text('累计学习')
            .fontSize(14)
            .fontColor('#666')

          Row({ space: 4 }) {
            Text(this.totalWords.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#007DFF')

            Text('个')
              .fontSize(14)
              .fontColor('#999')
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
          Text('已掌握')
            .fontSize(14)
            .fontColor('#666')

          Row({ space: 4 }) {
            Text(this.masteredWords.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#52C41A')

            Text('个')
              .fontSize(14)
              .fontColor('#999')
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

    }
    .width('100%')
    .padding(16)
    .backgroundColor('#F8F9FA')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  buildCalendar() {
    Column({ space: 16 }) {
      Row() {
        Text(' 学习日历')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.Black)

        Image($r('app.media.ic_arrow_right'))
          .width(18)
          .height(18)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        router.pushUrl({
          url: 'pages/LearningCalendarPage'
        });
      })

      Row({ space: 8 }) {
        ForEach(Array.from(this.calendarData.entries()), (item: [string, number]) => {
          Column({ space: 4 }) {
            Text(item[0].split('-')[2])
              .fontSize(12)
              .fontColor('#666')

            Column() {
              if (item[1] > 0) {
                Text(item[1].toString())
                  .fontSize(10)
                  .fontColor(Color.White)
              } else {
                Text('')
                  .fontSize(10)
              }
            }
            .width(32)
            .height(32)
            .backgroundColor(item[1] > 0 ? '#007DFF' : '#F0F0F0')
            .borderRadius(16)
            .justifyContent(FlexAlign.Center)
          }
          .justifyContent(FlexAlign.Center)
        })
      }
      .width('100%')
      .padding(12)
      .backgroundColor(Color.White)
      .borderRadius(12)
      .shadow({
        radius: 4,
        color: '#0A000000',
        offsetX: 0,
        offsetY: 1
      })
    }
    .width('100%')
    .padding(16)
  }

  @Builder
  buildMenu() {
    Column({ space: 0 }) {
      ForEach(this.menuItems, (item: MenuItem) => {
        Row({ space: 12 }) {
          Image(item.icon)
            .width(24)
            .height(24)

          Text(item.title)
            .fontSize(16)
            .fontColor('#333')
            .flexGrow(1)

          Image($r('app.media.ic_arrow_right'))
            .width(16)
            .height(16)
        }
        .width('100%')
        .height(56)
        .padding({ left: 20, right: 20 })
        .backgroundColor(Color.White)
        .border({ width: { bottom: 1 }, color: '#F0F0F0' })
        .onClick(() => {
          item.action();
        })
      })
    }
    .width('100%')
    .margin({ top: 8 })
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: '#0A000000',
      offsetX: 0,
      offsetY: 1
    })
  }

  showEditNameDialog() {
    this.editUserName = this.storageData.userName;
    this.showEditDialog = true;
  }

  @Builder
  buildEditNameDialog() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor(0x66000000)
        .onClick(() => {
          this.showEditDialog = false;
        })

      Column({ space: 20 }) {
        Text('修改名字')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.Black)
          .width('100%')
          .textAlign(TextAlign.Center)

        TextInput({
          placeholder: '请输入名字',
          text: this.editUserName
        })
          .width('100%')
          .height(48)
          .fontSize(16)
          .backgroundColor('#F8F9FA')
          .borderRadius(8)
          .padding({ left: 12, right: 12 })
          .onChange((value: string) => {
            this.editUserName = value;
          })

        Row({ space: 12 }) {
          Button('取消', { type: ButtonType.Normal })
            .flexGrow(1)
            .height(44)
            .backgroundColor('#F5F5F5')
            .fontColor('#666666')
            .fontSize(16)
            .onClick(() => {
              this.showEditDialog = false;
            })

          Button('确定', { type: ButtonType.Capsule })
            .flexGrow(1)
            .height(44)
            .backgroundColor('#007DFF')
            .fontColor(Color.White)
            .fontSize(16)
            .onClick(() => {
              this.saveUserName();
            })
        }
        .width('100%')
      }
      .width('80%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(16)
      .shadow({
        radius: 12,
        color: '#1A000000',
        offsetX: 0,
        offsetY: 4
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
  }

  async saveUserName() {
    if (!this.editUserName || this.editUserName.trim().length === 0) {
      prompt.showToast({
        message: '名字不能为空',
        duration: 2000
      });
      return;
    }

    if (this.editUserName.trim() === this.storageData.userName) {
      this.showEditDialog = false;
      return;
    }

    try {
      this.storageData.userName = this.editUserName.trim();
      this.showEditDialog = false;
      prompt.showToast({
        message: '名字修改成功',
        duration: 2000
      });
    } catch (error) {
      prompt.showToast({
        message: '名字修改失败',
        duration: 2000
      });
    }
  }
}