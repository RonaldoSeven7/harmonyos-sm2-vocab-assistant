
import router from '@ohos.router';
import prompt from '@ohos.promptAction';
import { LearningService, LearningSession } from '../service/LearningService';
import { DatabaseManager } from '../service/DatabaseManager';
import { Word } from '../model/Word';
import { LearningMode } from '../constants/AppConstants1';
import { PersistenceV2 } from '@kit.ArkUI';
import { AppConstants } from '../constants/AppConstants';
import { WordPrefUtil } from '../utils/WordPrefUtil';
import { DbHelper } from '../dbUtil/DbHelper';
import common from '@ohos.app.ability.common';
import { TextReaderUtil } from '../utils/TextReaderUtil';
import { TextReader } from '@kit.SpeechKit';

export interface WordData {
  wordId: number;
  english: string;
  chinese: string;
  phonetic: string;
  example: string;
  exampleTranslation: string;
  status: 'learning' | 'tested' | 'reviewing'| 'mastered' ;
  familiarity: number;
  tags: string[];
  book_id:number;
  createdTime?: string;
  wordIdString?: string;
}

@Entry
@ComponentV2
export struct WordLearningPage {
  @Local wordList: WordData[] = [];
  @Local currentWordIndex: number = 0;
  @Local learningMode: string = 'learning';
  @Local showTranslation: boolean = false;
  @Local isFavorite: boolean = false;

  @Local masteredWords: number[] = [];
  @Local reviewWords: number[] = [];
  
  @Local learnedWordsCount: number = 0;
  @Local reviewWordsCount: number = 0;
  
  @Local storageData: AppConstants = PersistenceV2.connect(AppConstants, () => new AppConstants())!
  private sessionId: string = '';
  private userId: string = '';
  private bookId: number = 0;
  private learningService: LearningService = LearningService.getInstance();
  private dbManager: DatabaseManager = DatabaseManager.getInstance();
  private dbHelper: DbHelper | null = null;
  private learningSession: LearningSession | null = null;
  
  @Local isReading: boolean = false;
  private textReaderUtil: TextReaderUtil = TextReaderUtil.getInstance();

  async aboutToAppear() {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (context) {
        this.dbHelper = DbHelper.instance(context);
        await this.dbHelper.init();
      }
    } catch (error) {
    }

    const params = router.getParams() as Record<string, string>;
    this.learningMode = params?.mode || 'learning';
    this.sessionId = params?.sessionId || '';
    this.userId = params?.userId || this.storageData.currentUserId;
    this.bookId = Number(params?.bookId) || this.storageData.currentBookId;

    const wordListStr = params?.wordList;
    if (wordListStr) {
      try {
        this.wordList = JSON.parse(wordListStr);
      } catch (error) {
        prompt.showToast({
          message: '单词列表解析失败，请重试',
          duration: 2000
        });
        router.back();
        return;
      }
    } else {
      prompt.showToast({
        message: '未找到单词列表，请重新开始学习',
        duration: 2000
      });
      router.back();
      return;
    }
    
    if (this.wordList.length === 0) {
      prompt.showToast({
        message: '单词列表为空，请重新开始学习',
        duration: 2000
      });
      router.back();
      return;
    }

    this.currentWordIndex = Number(params?.currentIndex) || 0;

    if (this.sessionId && this.userId && this.bookId) {
      await this.initializeLearningSession();
    }

    this.isFavorite = false;
    
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (context) {
        await this.textReaderUtil.init(context);
      }
    } catch (error) {
      const err = error as Error;
    }
  }
  
  aboutToDisappear() {
    try {
      this.textReaderUtil.stopAndReset();
    } catch (error) {
      const err = error as Error;
    }
  }

  async initializeLearningSession() {
    try {
      const mode = this.learningMode === 'learning' ? LearningMode.NEW_WORDS : LearningMode.REVIEW;
      
      
      const words: Word[] = [];
      const wordIdStrings: string[] = [];
      
      for (const wordData of this.wordList) {
        const wordIdString = wordData.wordIdString || `word_${wordData.wordId}`;
        wordIdStrings.push(wordIdString);
        
        const word = await this.dbManager.getWord(wordIdString);
        if (word) {
          words.push(word);
        } else {
        }
      }


      if (words.length === 0) {
        return;
      }

      this.learningSession = {
        sessionId: this.sessionId,
        userId: this.userId,
        bookId: this.bookId,
        mode: mode,
        words: words,
        currentIndex: this.currentWordIndex,
        startTime: new Date(),
        statistics: {
          totalWords: this.wordList.length,
          learnedWords: 0,
          reviewedWords: 0,
          correctCount: 0,
          incorrectCount: 0
        },
        isCompleted: false
      };
      
    } catch (error) {
    }
  }

  build() {
    Column({ space: 0 }) {
      this.buildNavBar()

      if (this.wordList.length > 0 && this.currentWordIndex < this.wordList.length) {
        Column({ space: 0 }) {
          this.buildWordCard()

          this.buildLearningButtons()
        }
        .flexGrow(1)
      } else if (this.currentWordIndex >= this.wordList.length && this.wordList.length > 0) {
        this.buildCompletionView()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FA')
  }

  @Builder
  buildNavBar() {
    Column({ space: 0 }) {
      Row({ space: 12 }) {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .onClick(() => {
            router.back();
          })

        Text(this.learningMode === 'learning' ? '学习新单词' : '复习单词')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.Black)
          .flexGrow(1)

        Text(`${this.currentWordIndex >= this.wordList.length ? this.wordList.length : this.currentWordIndex + 1}/${this.wordList.length}`)
          .fontSize(14)
          .fontColor('#666666')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      Progress({
        value: this.currentWordIndex >= this.wordList.length ? 100 : ((this.currentWordIndex + 1) / this.wordList.length) * 100,
        total: 100,
        type: ProgressType.Linear
      })
        .width('100%')
        .height(4)
        .color(this.learningMode === 'learning' ? '#007DFF' : '#52C41A')
    }
    .backgroundColor(Color.White)
  }

  @Builder
  buildWordCard() {

    Column({ space: 20 }) {
      Column({ space: 8 }) {
        Text( this.wordList[this.currentWordIndex].english)
          .fontSize(42)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.Black)
          .textAlign(TextAlign.Center)

        Row({ space: 12 }) {
          Text(this.wordList[this.currentWordIndex].phonetic)
            .fontSize(20)
            .fontColor('#666666')

          Image($r('app.media.ic_speaker'))
            .width(28)
            .height(28)
            .objectFit(ImageFit.Contain)
            .opacity(this.isReading ? 0.6 : 1.0)
            .onClick(async () => {
              await this.playPronunciation(this.wordList[this.currentWordIndex].english);
            })
        }
        .justifyContent(FlexAlign.Center)
        .width('100%')
      }
      .padding({ top: 40 })

      Column() {
        if (this.showTranslation) {
          Column({ space: 16 }) {
            Text(String(this.wordList[this.currentWordIndex].chinese || ''))
              .fontSize(24)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .textAlign(TextAlign.Center)
              .onAppear(() => {
              })

            if (this.wordList[this.currentWordIndex].tags && Array.isArray(this.wordList[this.currentWordIndex].tags) && this.wordList[this.currentWordIndex].tags.length > 0) {
              Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center }) {
                ForEach(this.wordList[this.currentWordIndex].tags, (tag: string, index: number) => {
                  Text(String(tag || ''))
                    .fontSize(13)
                    .fontColor('#007DFF')
                    .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                    .backgroundColor('#E6F0FF')
                    .borderRadius(16)
                    .margin({ right: 8, bottom: 8 })
                    .onAppear(() => {
                    })
                }, (tag: string, index: number) => `${index}_${tag}`)
              }
            }

            if (this.wordList[this.currentWordIndex].example) {
              Column({ space: 8 }) {
                Text(String(this.wordList[this.currentWordIndex].example || ''))
                  .fontSize(16)
                  .fontColor('#333333')
                  .fontStyle(FontStyle.Italic)
                  .textAlign(TextAlign.Center)
                  .onAppear(() => {
                  })

                if (this.wordList[this.currentWordIndex].exampleTranslation) {
                  Text(String(this.wordList[this.currentWordIndex].exampleTranslation || ''))
                    .fontSize(14)
                    .fontColor('#666666')
                    .textAlign(TextAlign.Center)
                    .onAppear(() => {
                    })
                }
              }
              .margin({ top: 20 })
            }
          }
          .padding(24)
        } else {
          Column() {
            Text('点击显示释义')
              .fontSize(18)
              .fontColor('#999999')
              .textAlign(TextAlign.Center)
          }
          .padding(40)
        }
      }
      .width('100%')
      .backgroundColor(Color.White)
      .borderRadius(20)
      .margin({ left: 20, right: 20 })
      .shadow({
        radius: 12,
        color: '#1A000000',
        offsetX: 0,
        offsetY: 4
      })
      .onClick(() => {
        this.showTranslation = !this.showTranslation;
      })

      if (this.showTranslation) {
        Row() {
          Button('查看详细解释', { type: ButtonType.Normal })
            .width(140)
            .height(36)
            .backgroundColor('#F0F5FF')
            .fontColor('#007DFF')
            .fontSize(14)
            .borderRadius(18)
            .onClick(() => {
              this.showDetailView();
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .flexGrow(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildLearningButtons() {
    Column({ space: 16 }) {
      Text(this.showTranslation ? '你认识这个单词吗？' : '先尝试回忆单词意思')
        .fontSize(16)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)

      Row({ space: 20 }) {
        Button('不认识', { type: ButtonType.Capsule })
          .width(140)
          .height(50)
          .backgroundColor('#FF4D4F')
          .fontColor(Color.White)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .onClick(() => {
            this.handleUnknown();
          })

        Button('认识', { type: ButtonType.Capsule })
          .width(140)
          .height(50)
          .backgroundColor('#52C41A')
          .fontColor(Color.White)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .onClick(() => {
            this.handleKnown();
          })
      }
      .justifyContent(FlexAlign.Center)
      .width('100%')
    }
    .width('100%')
    .padding(24)
    .backgroundColor(Color.White)
  }

  @Builder
  buildCompletionView() {
    Column({ space: 24 }) {
      Image($r('app.media.ic_success'))
        .width(120)
        .height(120)
        .objectFit(ImageFit.Contain)

      Text(this.learningMode === 'learning' ? '学习完成！' : '复习完成！')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.Black)

      Column({ space: 8 }) {
        Text(`本次学习：已掌握 ${this.masteredWords.length} 个，需复习 ${this.reviewWords.length} 个`)
          .fontSize(14)
          .fontColor('#999999')
          .margin({ bottom: 8 })

        Text(`累计已学习 ${this.learnedWordsCount} 个单词`)
          .fontSize(16)
          .fontColor('#666666')

        Text(`当前需复习 ${this.reviewWordsCount} 个单词`)
          .fontSize(16)
          .fontColor('#666666')
      }

      Row({ space: 16 }) {
        Button('返回首页', { type: ButtonType.Normal })
          .width(140)
          .height(44)
          .backgroundColor('#F0F5FF')
          .fontColor('#007DFF')
          .fontSize(16)
          .borderRadius(22)
          .onClick(() => {
            router.back();
          })

        Button('再学一遍', { type: ButtonType.Capsule })
          .width(140)
          .height(44)
          .backgroundColor('#007DFF')
          .fontColor(Color.White)
          .fontSize(16)
          .onClick(() => {
            this.restartLearning();
          })
      }
      .margin({ top: 24 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  async playPronunciation(word: string) {
    try {
      
      const now = new Date();
      const dateStr = `${now.getFullYear()}/${String(now.getMonth() + 1).padStart(2, '0')}/${String(now.getDate()).padStart(2, '0')}`;
      
      const readInfo: TextReader.ReadInfo = {
        id: Date.now().toString(),
        title: { text: '单词朗读', isClickable: true },
        author: { text: word, isClickable: true },
        date: { text: dateStr, isClickable: false },
        bodyInfo: word
      };
      
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      
      await this.textReaderUtil.startRead(readInfo, true, context);
      this.isReading = true;
      
    } catch (error) {
      const err = error as Error;
      this.isReading = false;
      prompt.showToast({
        message: '朗读失败，请重试',
        duration: 2000
      });
    }
  }

  showDetailView() {
    const currentWord = this.wordList[this.currentWordIndex];
    prompt.showDialog({
      title: currentWord.english,
      message: `释义：${currentWord.chinese}\n\n音标：${currentWord.phonetic}\n\n例句：${currentWord.example}\n${currentWord.exampleTranslation}`,
      buttons: [
        { text: '知道了', color: '#007DFF' }
      ]
    });
  }

  async handleKnown() {
    const currentWord = this.wordList[this.currentWordIndex];

    if (!this.masteredWords.includes(currentWord.wordId)) {
      this.masteredWords.push(currentWord.wordId);
    }

    currentWord.status = 'mastered';
    currentWord.familiarity = Math.min(currentWord.familiarity + 1, 5);

    try {
      if (this.dbHelper && this.learningMode === 'learning') {
        await this.dbHelper.learningCalendarDao().incrementWordCount(this.userId);
      }
    } catch (error) {
      const err = error as Error;
    }

    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (context && this.learningMode === 'learning') {
        const isCet4 = this.storageData.isCet4;
        const learnedWordIds = await WordPrefUtil.getLearnedWordIdList(isCet4, context);
        
        if (!learnedWordIds.includes(currentWord.wordId)) {
          learnedWordIds.push(currentWord.wordId);
          await WordPrefUtil.saveLearnedWordIdList(learnedWordIds, isCet4, context);
        }
      }
    } catch (error) {
      const err = error as Error;
    }

    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (context) {
        const isCet4 = this.storageData.isCet4;
        const errWordIds = await WordPrefUtil.getErrWordIdList(isCet4, context);
        
        const index = errWordIds.indexOf(currentWord.wordId);
        if (index >= 0) {
          errWordIds.splice(index, 1);
          await WordPrefUtil.saveErrWordIdList(errWordIds, isCet4, context);
        }
      }
    } catch (error) {
      const err = error as Error;
    }

    
    if (this.learningSession && this.userId && this.learningSession.words.length > 0) {
      try {
        const wordIdString = currentWord.wordIdString || `word_${currentWord.wordId}`;
        
        const wordIndex = this.learningSession.words.findIndex((w: Word) => w.getWordId() === wordIdString);
        
        if (wordIndex >= 0) {
          const result = await this.learningService.processWordLearning(
            this.learningSession,
            wordIndex,
            true,
            0,
            3
          );
          
          
          if (result.success) {
            this.learningSession.statistics.correctCount++;
            this.learningSession.statistics.totalWords = this.learningSession.words.length;
            if (this.learningMode === 'learning') {
              this.learningSession.statistics.learnedWords++;
            } else {
              this.learningSession.statistics.reviewedWords++;
            }
          } else {
          }
        } else {
        }
      } catch (error) {
      }
    } else {
    }

    prompt.showToast({
      message: '很棒！继续加油！',
      duration: 1000
    });

    await this.nextWord();
  }

  async handleUnknown() {
    const currentWord = this.wordList[this.currentWordIndex];

    if (!this.reviewWords.includes(currentWord.wordId)) {
      this.reviewWords.push(currentWord.wordId);
    }

    currentWord.status = 'reviewing';
    currentWord.familiarity = Math.max(currentWord.familiarity - 1, 1);

    try {
      if (this.dbHelper && this.learningMode === 'learning') {
        await this.dbHelper.learningCalendarDao().incrementWordCount(this.userId);
      }
    } catch (error) {
      const err = error as Error;
    }

    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (context && this.learningMode === 'learning') {
        const isCet4 = this.storageData.isCet4;
        const learnedWordIds = await WordPrefUtil.getLearnedWordIdList(isCet4, context);
        
        if (!learnedWordIds.includes(currentWord.wordId)) {
          learnedWordIds.push(currentWord.wordId);
          await WordPrefUtil.saveLearnedWordIdList(learnedWordIds, isCet4, context);
        }
      }
    } catch (error) {
      const err = error as Error;
    }

    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (context) {
        const isCet4 = this.storageData.isCet4;
        const errWordIds = await WordPrefUtil.getErrWordIdList(isCet4, context);
        
        if (!errWordIds.includes(currentWord.wordId)) {
          errWordIds.push(currentWord.wordId);
          await WordPrefUtil.saveErrWordIdList(errWordIds, isCet4, context);
        }
      }
    } catch (error) {
      const err = error as Error;
    }

    
    if (this.learningSession && this.userId && this.learningSession.words.length > 0) {
      try {
        const wordIdString = currentWord.wordIdString || `word_${currentWord.wordId}`;
        
        const wordIndex = this.learningSession.words.findIndex((w: Word) => w.getWordId() === wordIdString);
        
        if (wordIndex >= 0) {
          const result = await this.learningService.processWordLearning(
            this.learningSession,
            wordIndex,
            false,
            0,
            3
          );
          
          
          if (result.success) {
            this.learningSession.statistics.incorrectCount++;
            this.learningSession.statistics.totalWords = this.learningSession.words.length;
            if (this.learningMode === 'learning') {
              this.learningSession.statistics.learnedWords++;
            } else {
              this.learningSession.statistics.reviewedWords++;
            }
          } else {
          }
        } else {
        }
      } catch (error) {
      }
    } else {
    }

    prompt.showToast({
      message: '标记为需要复习',
      duration: 1000
    });

    await this.nextWord();
  }

  async nextWord() {
    this.showTranslation = false;

    if (this.currentWordIndex < this.wordList.length - 1) {
      this.currentWordIndex += 1;
    } else {
      this.currentWordIndex = this.wordList.length;
      
      if (this.learningSession && !this.learningSession.isCompleted) {
        try {
          await this.learningService.completeLearningSession(this.learningSession);
          
          await new Promise<void>((resolve) => {
            setTimeout(() => {
              resolve();
            }, 300);
          });
        } catch (error) {
        }
      }
      
      await this.loadCompletionStats();
    }
  }

  async loadCompletionStats() {
    try {
      if (!this.userId || !this.bookId) {
        this.learnedWordsCount = this.masteredWords.length;
        this.reviewWordsCount = this.reviewWords.length;
        return;
      }


      const stats = await this.dbManager.getUserLearningStats(this.userId, this.bookId);
      this.learnedWordsCount = stats.learnedWords;

      const reviewWords = await this.dbManager.getWordsForReview(this.userId, this.bookId, 10000);
      this.reviewWordsCount = reviewWords.length;

      
      if (this.learnedWordsCount === 0 && this.masteredWords.length > 0) {
        this.learnedWordsCount = this.masteredWords.length;
      }
    } catch (error) {
      this.learnedWordsCount = this.masteredWords.length;
      this.reviewWordsCount = this.reviewWords.length;
    }
  }

  restartLearning() {
    this.currentWordIndex = 0;
    this.showTranslation = false;
    this.masteredWords = [];
    this.reviewWords = [];
  }
}