import router from '@ohos.router';
import { LearnPage } from './LearnPage';
import { TestPage } from './TestPage';
import { ProfilePage } from './ProfilePage';
import { DbHelper } from '../dbUtil/DbHelper';
import { CET4WordImporter } from '../dbUtil/CET4WordImporter';
import { CET6WordImporter } from '../dbUtil/CET6WordImporter';
import { common } from '@kit.AbilityKit';
import { PersistenceV2 } from '@kit.ArkUI';
import { AppConstants } from '../constants/AppConstants';

interface TabItem {
  index: number;
  title: string;
  icon: Resource;
  selectedIcon: Resource;
}

@Entry
@ComponentV2
struct Index {
  @Local storageData: AppConstants = PersistenceV2.connect(AppConstants, () => new AppConstants())!
  private controller: TabsController = new TabsController();
  @Local currentIndex: number = 0;
  @Local loading: boolean = true;

  async aboutToAppear(): Promise<void> {
    try {
      this.loading = true;
      
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (context) {
        const dbHelper = DbHelper.instance(context);
        await dbHelper.init();

        await CET4WordImporter.importCET4DataIfNeeded(context);

        await CET6WordImporter.importCET6DataIfNeeded(context);
      }
    } catch (error) {
    } finally {
      this.loading = false;
    }
  }

  private tabs: TabItem[] = [
    {
      index: 0,
      title: '学习',
      icon: $r('app.media.img_learn_normal'),
      selectedIcon: $r('app.media.img_learn_selected')
    },
    {
      index: 1,
      title: '测试',
      icon: $r('app.media.img_test_normal'),
      selectedIcon: $r('app.media.img_test_selected')
    },
    {
      index: 2,
      title: '我的',
      icon: $r('app.media.img_profile_normal'),
      selectedIcon: $r('app.media.img_profile_selected')
    }
  ];

  build() {
    Column() {
      if (this.loading) {
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
            .color('#007DFF')
          
          Text('正在初始化数据...')
            .fontSize(14)
            .fontColor('#666666')
            .margin({ top: 16 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        Tabs({ barPosition: BarPosition.End, controller: this.controller }) {
          TabContent() {
            LearnPage()
          }
          .tabBar(this.buildTabBar(this.tabs[0]))

          TabContent() {
            TestPage()
          }
          .tabBar(this.buildTabBar(this.tabs[1]))

          TabContent() {
            ProfilePage()
          }
          .tabBar(this.buildTabBar(this.tabs[2]))
        }
        .vertical(false)
        .scrollable(false)
        .barMode(BarMode.Fixed)
        .barHeight(60)
        .barWidth('100%')
        .onChange((index: number) => {
          this.currentIndex = index;
        })
        .backgroundColor($r('app.color.background_primary'))
        .width('100%')
        .height('100%')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_secondary'))
  }

  @Builder
  buildTabBar(tab: TabItem) {
    Column({ space: 4 }) {
      Image(this.currentIndex === tab.index ? tab.selectedIcon : tab.icon)
        .width(24)
        .height(24)
        .objectFit(ImageFit.Contain)

      Text(tab.title)
        .fontSize(12)
        .fontColor(this.currentIndex === tab.index ? $r('app.color.primary_color') : $r('app.color.text_tertiary'))
        .fontWeight(this.currentIndex === tab.index ? FontWeight.Medium : FontWeight.Normal)
    }
    .width('100%')
    .height(60)
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('app.color.background_primary'))
  }
}