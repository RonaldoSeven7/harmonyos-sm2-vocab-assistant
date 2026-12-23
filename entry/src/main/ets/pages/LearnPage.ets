import prompt from '@ohos.promptAction';
import router from '@ohos.router';
import { PersistenceV2 } from '@kit.ArkUI';
import { AppConstants } from '../constants/AppConstants';
import { DbHelper } from '../dbUtil/DbHelper';
import { WordPrefUtil } from '../utils/WordPrefUtil';
import { CET4WordDao } from '../dbUtil/dao/CET4WordDao';
import { CET6WordDao } from '../dbUtil/dao/CET6WordDao';
import { CET4WordBean } from '../dbUtil/bean/CET4WordBean';
import { CET6WordBean } from '../dbUtil/bean/CET6WordBean';
import DateUtils from '../utils/DateUtils';
import common from '@ohos.app.ability.common';

const TAG: string = 'LearnPage';

export interface WordData {
  wordId: number;
  english: string;
  chinese: string;
  phonetic: string;
  example: string;
  exampleTranslation: string;
  status: 'learning' | 'tested' | 'reviewing' | 'mastered';
  familiarity: number;
  tags: string[];
  book_id: number;
  createdTime?: string;
  wordIdString?: string;
}

@Entry
@ComponentV2
export struct LearnPage {
  @Local storageData: AppConstants = PersistenceV2.connect(AppConstants, () => new AppConstants())!
  @Local studyDays: number = 0;
  @Local hasCheckedInToday: boolean = false;
  @Local currentDate: string = '';
  @Local showSignAnimation: boolean = false;
  @Local bookName: string = '暂无词书';
  @Local bookProgress: number = 0;
  @Local learnedWords: number = 0;
  @Local totalWords: number = 0;
  @Local newWordsToLearn: number = 0;
  @Local wordsToReview: number = 0;
  @Local todayCompleted: number = 0;
  @Local loading: boolean = false;
  private dbHelper: DbHelper | null = null;

  async aboutToAppear() {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (context) {
        this.dbHelper = DbHelper.instance(context);
        await this.dbHelper.init();
      }
    } catch (error) {
    }
    await this.loadData();
  }

  async loadData() {
    try {
      this.loading = true;

      if (!this.dbHelper) {
        this.loading = false;
        return;
      }

      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (!context) {
        this.loading = false;
        return;
      }

      const isCet4 = this.storageData.isCet4;
      this.bookName = isCet4 ? '四级考纲词汇' : '六级考纲词汇';

      let totalWordsCount: number = 0;
      if (isCet4) {
        const wordDao: CET4WordDao = this.dbHelper.cet4WordDao();
        totalWordsCount = await wordDao.getCount();
      } else {
        const wordDao: CET6WordDao = this.dbHelper.cet6WordDao();
        totalWordsCount = await wordDao.getCount();
      }

      this.totalWords = totalWordsCount;

      const learnedWordIds = await WordPrefUtil.getLearnedWordIdList(isCet4, context);
      this.learnedWords = learnedWordIds.length;

      this.bookProgress = this.totalWords > 0 ? Math.min(this.learnedWords / this.totalWords, 1) : 0;

      this.newWordsToLearn = Math.max(0, this.totalWords - this.learnedWords);

      const errWordIds = await WordPrefUtil.getErrWordIdList(isCet4, context);
      this.wordsToReview = errWordIds.length;

      this.studyDays = this.storageData.checkinDays;
      
      const today = DateUtils.formatDate(new Date(), 'yyyy-MM-dd');
      this.hasCheckedInToday = this.storageData.lastCheckinDate === today;
      

      const now = new Date();
      const weekdays = ['日', '一', '二', '三', '四', '五', '六'];
      this.currentDate = `${now.getMonth() + 1}/${now.getDate()} 周${weekdays[now.getDay()]}`;

      this.loading = false;
    } catch (error) {
      this.loading = false;
    }
  }

  build() {
    Column({ space: 0 }) {
      if (this.loading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color('#007DFF')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Column({ space: 0 }) {
          Text("点击去查询当天天气！！！！").width("92%").fontSize(16).fontColor("#fff")
            .onClick(()=>{
              router.push({
                url: 'pages/NetPage',
                params: {

                }
              });

            }).fontColor("#f00").backgroundColor("#FFF").padding(16)

          this.buildSignInSection()

          this.buildBookProgressSection()

          this.buildLearningButtonsSection()
        }
        .width('100%')
        .height('100%')
        .padding({ top: 30 })
        .justifyContent(FlexAlign.SpaceBetween)
        .linearGradient({
          colors: [
            ['rgb(209, 253, 203)', 0.0],
            ['rgb(234, 250, 236)', 1.0]
          ]
        })
      }
    }
    .width('100%')
    .height('100%')
    .onVisibleAreaChange([0.0, 1.0], async (visi) => {
      if (visi) {
        await this.loadData();
      }
    })
  }

  @Builder
  buildSignInSection() {
    Row({ space: 20 }) {
      Column({ space: 8 }) {
        Text('连续打卡')
          .fontSize(14)
          .fontColor('#999')

        Row({ space: 4 }) {
          Text(this.studyDays.toString())
            .fontSize(36)
            .fontWeight(FontWeight.Bold)
            .fontColor('#007DFF')

          Text('天')
            .fontSize(14)
            .fontColor('#666')
            .margin({ top: 12 })
        }
      }

      Divider()
        .height(60)
        .width(1)
        .color('#E8E8E8')
        .vertical(true)

      Column({ space: 8 }) {
        Text('今日打卡')
          .fontSize(14)
          .fontColor('#999')

        if (this.hasCheckedInToday) {
          Column({ space: 4 }) {
            Image($r('app.media.ic_checked'))
              .width(24)
              .height(24)

            Text('已签到')
              .fontSize(12)
              .fontColor('#52C41A')
          }
          .width(80)
          .height(80)
          .backgroundColor('#F6FFED')
          .borderRadius(40)
          .justifyContent(FlexAlign.Center)
        } else {
          Column({ space: 4 }) {
            if (this.showSignAnimation) {
              LoadingProgress()
                .color('#007DFF')
                .width(24)
                .height(24)
            } else {
              Text('+1')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#007DFF')
            }

            Text('签到')
              .fontSize(12)
              .fontColor('#007DFF')
          }
          .width(80)
          .height(80)
          .backgroundColor('#F0F5FF')
          .borderRadius(40)
          .justifyContent(FlexAlign.Center)
          .onClick((): void => {
            this.handleSignIn();
          })
        }
      }
    }
    .width('60%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .justifyContent(FlexAlign.Center)
    .shadow({
      radius: 8,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 2
    })
  }

  async handleSignIn(): Promise<void> {
    if (this.hasCheckedInToday) {
      prompt.showToast({
        message: '今日已签到',
        duration: 2000
      });
      return;
    }

    try {
      this.showSignAnimation = true;
      
      const today = DateUtils.formatDate(new Date(), 'yyyy-MM-dd');
      const lastCheckinDate = this.storageData.lastCheckinDate;
      
      let newCheckinDays = 1;
      
      if (lastCheckinDate) {
        const lastDate = DateUtils.parseDate(lastCheckinDate);
        const todayDate = new Date();
        
        if (lastDate) {
          const daysDiff = DateUtils.getDaysBetween(lastDate, todayDate);
          
          if (daysDiff === 1) {
            newCheckinDays = this.storageData.checkinDays + 1;
          } else if (daysDiff === 0) {
            this.showSignAnimation = false;
            return;
          } else {
            newCheckinDays = 1;
          }
        } else {
        }
      } else {
      }
      
      this.storageData.lastCheckinDate = today;
      this.storageData.checkinDays = newCheckinDays;
      this.studyDays = newCheckinDays;
      this.hasCheckedInToday = true;
      
      this.showSignAnimation = false;
      
      prompt.showToast({
        message: `签到成功！已连续签到${newCheckinDays}天`,
        duration: 2000
      });
      
    } catch (error) {
      this.showSignAnimation = false;
      const err = error as Error;
      prompt.showToast({
        message: '打卡失败，请重试',
        duration: 2000
      });
    }
  }

  @Builder
  buildBookProgressSection() {
    Column({ space: 16 }) {
      Row() {
        Text(this.bookName)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.Black)
      }

      Column({ space: 12 }) {
        Row() {
          Text(`已学${(this.bookProgress * 100).toFixed(1)}%`)
            .fontSize(16)
            .fontColor('#007DFF')
            .fontWeight(FontWeight.Medium)
        }

        Progress({
          value: this.bookProgress * 100,
          total: 100,
          type: ProgressType.Linear
        })
          .width('100%')
          .height(8)
          .color('#007DFF')
          .backgroundColor('#E8F3FF')

        Row() {
          Text(`${this.learnedWords}`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.Black)

          Text(`/${this.totalWords}词`)
            .fontSize(16)
            .fontColor('#666666')
            .alignSelf(ItemAlign.End)
            .margin({ bottom: 4 })
        }
      }
    }
    .width('90%')
    .padding(24)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .margin({ top: 12 })
  }

  @Builder
  buildLearningButtonsSection() {
    Row({ space: 16 }) {
      Column({ space: 8 }) {
        Button('Learn', { type: ButtonType.Capsule })
          .width('45%')
          .height(56)
          .backgroundColor('#007DFF')
          .fontColor(Color.White)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .onClick(() => {
            this.startLearning();
          })

        Row({ space: 4 }) {
          Text('学习新单词')
            .fontSize(14)
            .fontColor('#666666')

          Text(`${this.newWordsToLearn}`)
            .fontSize(14)
            .fontColor('#007DFF')
            .fontWeight(FontWeight.Medium)
        }
      }

      Column({ space: 8 }) {
        Button('Review', { type: ButtonType.Capsule })
          .width('45%')
          .height(56)
          .backgroundColor('#52C41A')
          .fontColor(Color.White)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .onClick(() => {
            this.startReview();
          })

        Row({ space: 4 }) {
          Text('复习单词')
            .fontSize(14)
            .fontColor('#666666')

          Text(`${this.wordsToReview}`)
            .fontSize(14)
            .fontColor('#52C41A')
            .fontWeight(FontWeight.Medium)
        }
      }
    }
    .width('90%')
    .padding(24)
    .justifyContent(FlexAlign.SpaceBetween)
    .margin({ bottom: 20 })
  }

  async startLearning() {
    if (!this.dbHelper) {
      prompt.showToast({
        message: '数据库未初始化',
        duration: 2000
      });
      return;
    }

    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (!context) {
        prompt.showToast({
          message: '无法获取上下文',
          duration: 2000
        });
        return;
      }

      const isCet4 = this.storageData.isCet4;

      let allWords: (CET4WordBean | CET6WordBean)[] = [];
      if (isCet4) {
        const wordDao: CET4WordDao = this.dbHelper.cet4WordDao();
        allWords = await wordDao.getAll();
      } else {
        const wordDao: CET6WordDao = this.dbHelper.cet6WordDao();
        allWords = await wordDao.getAll();
      }

      if (allWords.length === 0) {
        prompt.showToast({
          message: '数据库中没有单词',
          duration: 2000
        });
        return;
      }

      const learnedWordIds = await WordPrefUtil.getLearnedWordIdList(isCet4, context);
      const learnedSet = new Set(learnedWordIds);

      const unlearnedWords = allWords.filter(word => !learnedSet.has(word.id || 0));

      if (unlearnedWords.length === 0) {
        prompt.showToast({
          message: '暂无新单词需要学习',
          duration: 2000
        });
        return;
      }

      const targetCount = Math.min(this.storageData.dailyGoal, unlearnedWords.length);
      
      const shuffled: (CET4WordBean | CET6WordBean)[] = [];
      for (let i = 0; i < unlearnedWords.length; i++) {
        shuffled.push(unlearnedWords[i]);
      }
      
      for (let i = shuffled.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        const temp = shuffled[i];
        shuffled[i] = shuffled[j];
        shuffled[j] = temp;
      }
      
      const wordsToLearn = shuffled.slice(0, targetCount);

      const learningWords: WordData[] = [];
      const wordIdsToLearn: number[] = [];

      for (const wordBean of wordsToLearn) {
        let translations: string[] = [];
        try {
          const transJsonStr: string = wordBean.translations || '[]';
          
          const transJsonArray = JSON.parse(transJsonStr) as Array<Record<string, string>>;
          
          if (Array.isArray(transJsonArray)) {
            translations = transJsonArray.map((item: Record<string, string>, index: number): string => {
              const translation: string = item.translation || item.trans || String(item) || '';
              return translation;
            });
          } else {
            translations = [wordBean.translations || ''];
          }
        } catch (e) {
          const error = e as Error;
          translations = [wordBean.translations || ''];
        }

          let example: string = '';
          let exampleTranslation: string = '';
          try {
            const sentencesStr: string = wordBean.sentences || '[]';
            
            const sentencesArray = JSON.parse(sentencesStr) as Array<Record<string, string>>;
            
            if (Array.isArray(sentencesArray) && sentencesArray.length > 0) {
              const firstSentence: Record<string, string> = sentencesArray[0];
              example = firstSentence.sentence || '';
              exampleTranslation = firstSentence.translation || '';
            }
          } catch (e) {
            const error = e as Error;
          }

        const wordData: WordData = {
          wordId: wordBean.id || 0,
          english: wordBean.word || '',
          chinese: translations.join('; ') || '',
          phonetic: wordBean.us || wordBean.uk || '',
          example: example,
          exampleTranslation: exampleTranslation,
          status: 'learning',
          familiarity: 1,
          tags: [],
          book_id: 0
        };
        
        
        learningWords.push(wordData);
        wordIdsToLearn.push(wordBean.id || 0);
      }

      if (learningWords.length === 0) {
        prompt.showToast({
          message: '暂无新单词需要学习',
          duration: 2000
        });
        return;
      }



      router.push({
        url: 'pages/WordLearningPage',
        params: {
          mode: 'learning',
          wordList: JSON.stringify(learningWords),
          currentIndex: 0,
          sessionId: '',
          userId: this.storageData.currentUserId,
          bookId: 0
        }
      });
    } catch (error) {
      const err = error as Error;
      prompt.showToast({
        message: '获取学习单词失败，请重试',
        duration: 2000
      });
    }
  }

  async startReview() {
    if (!this.dbHelper) {
      prompt.showToast({
        message: '数据库未初始化',
        duration: 2000
      });
      return;
    }

    if (this.wordsToReview === 0) {
      prompt.showToast({
        message: '暂无需要复习的单词',
        duration: 2000
      });
      return;
    }

    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (!context) {
        prompt.showToast({
          message: '无法获取上下文',
          duration: 2000
        });
        return;
      }

      const isCet4 = this.storageData.isCet4;
      const errWordIds = await WordPrefUtil.getErrWordIdList(isCet4, context);

      if (errWordIds.length === 0) {
        prompt.showToast({
          message: '暂无需要复习的单词',
          duration: 2000
        });
        return;
      }

      const targetCount = Math.min(this.storageData.reviewGoal, errWordIds.length);
      const wordIdsToReview = errWordIds.slice(0, targetCount);

      const reviewWords: WordData[] = [];

      for (const wordId of wordIdsToReview) {
        let wordBean: CET4WordBean | CET6WordBean | null = null;
        if (isCet4) {
          const wordDao: CET4WordDao = this.dbHelper.cet4WordDao();
          wordBean = await wordDao.getById(wordId);
        } else {
          const wordDao: CET6WordDao = this.dbHelper.cet6WordDao();
          wordBean = await wordDao.getById(wordId);
        }
        if (wordBean) {
          let translations: string[] = [];
          try {
            const transJsonStr: string = wordBean.translations || '[]';
            
            const transJsonArray = JSON.parse(transJsonStr) as Array<Record<string, string>>;
            
            if (Array.isArray(transJsonArray)) {
              translations = transJsonArray.map((item: Record<string, string>, index: number): string => {
                const translation: string = item.translation || item.trans || String(item) || '';
                return translation;
              });
            } else {
              translations = [wordBean.translations || ''];
            }
          } catch (e) {
            const error = e as Error;
            translations = [wordBean.translations || ''];
          }

          let example: string = '';
          let exampleTranslation: string = '';
          try {
            const sentencesStr: string = wordBean.sentences || '[]';
            
            const sentencesArray = JSON.parse(sentencesStr) as Array<Record<string, string>>;
            
            if (Array.isArray(sentencesArray) && sentencesArray.length > 0) {
              const firstSentence: Record<string, string> = sentencesArray[0];
              example = firstSentence.sentence || '';
              exampleTranslation = firstSentence.translation || '';
            }
          } catch (e) {
            const error = e as Error;
          }

          const wordData: WordData = {
            wordId: wordBean.id || 0,
            english: wordBean.word || '',
            chinese: translations.join('; ') || '',
            phonetic: wordBean.us || wordBean.uk || '',
            example: example,
            exampleTranslation: exampleTranslation,
            status: 'reviewing',
            familiarity: 3,
            tags: [],
            book_id: 0
          };
          
          
          reviewWords.push(wordData);
        }
      }

      if (reviewWords.length === 0) {
        prompt.showToast({
          message: '暂无需要复习的单词',
          duration: 2000
        });
        return;
      }


      router.push({
        url: 'pages/WordLearningPage',
        params: {
          mode: 'review',
          wordList: JSON.stringify(reviewWords),
          currentIndex: 0,
          sessionId: '',
          userId: this.storageData.currentUserId,
          bookId: 0
        }
      });
    } catch (error) {
      const err = error as Error;
      prompt.showToast({
        message: '获取复习单词失败，请重试',
        duration: 2000
      });
    }
  }
}