import router from '@ohos.router';
import prompt from '@ohos.promptAction';
import { TestService, TestSession, TestQuestion } from '../service/TestService';
import { TestType } from '../constants/AppConstants1';
import { PersistenceV2 } from '@kit.ArkUI';
import { AppConstants } from '../constants/AppConstants';
import common from '@ohos.app.ability.common';

const TAG: string = 'TestPage';

@Entry
@ComponentV2
export struct TestPage {
  @Local testMode: 'spelling' | 'matching' | 'review' = 'spelling';
  @Local currentQuestion: number = 0;
  @Local totalQuestions: number = 10;
  @Local testStarted: boolean = false;
  @Local testCompleted: boolean = false;
  @Local score: number = 0;
  @Local timeUsed: number = 0;
  @Local loading: boolean = false;

  @Local spellingAnswer: string = '';
  @Local currentQuestionData: TestQuestion | null = null;

  @Local selectedOption: string = '';

  @Local storageData: AppConstants = PersistenceV2.connect(AppConstants, () => new AppConstants())!
  private testSession: TestSession | null = null;
  private testService: TestService = TestService.getInstance();
  private timerId: number = -1;

  async aboutToAppear() {
    const params = router.getParams() as Record<string, string>;
    if (params?.mode === 'review') {
      this.testMode = 'review';
    }
  }

  aboutToDisappear() {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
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
      } else if (!this.testStarted) {
        this.buildTestModeSelection()
      } else if (!this.testCompleted) {
        this.buildTestInProgress()
      } else {
        this.buildTestResult()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FA')
  }

  @Builder
  buildTestModeSelection() {
    Column({ space: 30 }) {
      Text('单词测试')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.Black)
        .margin({ top: 40 })

      Text('选择测试模式')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ bottom: 20 })

      Column({ space: 16 }) {
        Column({ space: 12 }) {
          Text('拼写测试')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.Black)

          Text('根据中文释义拼写英文单词')
            .fontSize(14)
            .fontColor('#666666')
            .textAlign(TextAlign.Center)
        }

        Button('开始测试', { type: ButtonType.Capsule })
          .width(120)
          .height(40)
          .backgroundColor('#007DFF')
          .fontColor(Color.White)
          .onClick(() => {
            this.testMode = 'spelling';
            this.startTest();
          })
      }
      .width('80%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(16)
      .shadow({
        radius: 8,
        color: '#1A000000',
        offsetX: 0,
        offsetY: 2
      })

      Column({ space: 16 }) {
        Column({ space: 12 }) {
          Text('词义匹配')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.Black)

          Text('为英文单词选择正确的中文释义')
            .fontSize(14)
            .fontColor('#666666')
            .textAlign(TextAlign.Center)
        }

        Button('开始测试', { type: ButtonType.Capsule })
          .width(120)
          .height(40)
          .backgroundColor('#52C41A')
          .fontColor(Color.White)
          .onClick(() => {
            this.testMode = 'matching';
            this.startTest();
          })
      }
      .width('80%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(16)
      .shadow({
        radius: 8,
        color: '#1A000000',
        offsetX: 0,
        offsetY: 2
      })
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  buildTestInProgress() {
    Column({ space: 20 }) {
      Row({ space: 8 }) {
        Text(`第 ${this.currentQuestion + 1} 题`)
          .fontSize(16)
          .fontColor('#007DFF')
          .fontWeight(FontWeight.Medium)

        Text(`/ ${this.totalQuestions}`)
          .fontSize(16)
          .fontColor('#999999')

        Row() {
          Image($r('app.media.ic_time'))
            .width(16)
            .height(16)
            .margin({ right: 4 })

          Text(this.formatTime(this.timeUsed))
            .fontSize(14)
            .fontColor('#666666')
        }
        .margin({ left: 'auto' })
      }
      .width('90%')
      .padding(16)
      .backgroundColor(Color.White)
      .borderRadius(8)

      Progress({
        value: this.currentQuestion + 1,
        total: this.totalQuestions,
        type: ProgressType.Linear
      })
        .width('90%')
        .height(6)
        .color('#007DFF')
        .backgroundColor('#E8E8E8')

      if (this.currentQuestionData) {
        if (this.testMode === 'spelling') {
          this.buildSpellingQuestion()
        } else if (this.testMode === 'matching') {
          this.buildMatchingQuestion()
        }
      }

      Row({ space: 12 }) {
        if (this.currentQuestion > 0) {
          Button('上一题', { type: ButtonType.Normal })
            .width(100)
            .height(48)
            .backgroundColor('#F5F5F5')
            .fontColor('#666666')
            .fontSize(16)
            .borderRadius(24)
            .onClick(() => {
              this.previousQuestion();
            })
        }

        Button(this.currentQuestion === this.totalQuestions - 1 ? '完成测试' : '下一题',
          { type: ButtonType.Capsule })
          .flexGrow(1)
          .height(48)
          .backgroundColor('#007DFF')
          .fontColor(Color.White)
          .fontSize(16)
          .enabled(this.canSubmit())
          .onClick(() => {
            if (this.currentQuestion === this.totalQuestions - 1) {
              this.completeTest();
            } else {
              this.nextQuestion();
            }
          })
      }
      .width('90%')
      .margin({ top: 30 })
    }
    .width('100%')
    .padding(20)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  buildSpellingQuestion() {
    if (this.currentQuestionData) {
      Column({ space: 24 }) {
        Text('请根据中文释义拼写英文单词')
          .fontSize(16)
          .fontColor('#666666')

        Column({ space: 12 }) {
          Text('释义：')
            .fontSize(14)
            .fontColor('#999999')

          Text(this.currentQuestionData.questionContent)
            .fontSize(24)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.Black)
            .textAlign(TextAlign.Center)
        }

        TextInput({ placeholder: '请输入英文单词', text: this.spellingAnswer })
          .width('80%')
          .height(52)
          .fontSize(18)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .border({ width: 1, color: '#E8E8E8' })
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.spellingAnswer = value;
          })

        if (this.currentQuestionData.hint) {
          Row() {
            Text(`提示: ${this.currentQuestionData.hint}`)
              .fontSize(14)
              .fontColor('#999999')
          }
        }
      }
      .width('100%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(16)
      .shadow({
        radius: 4,
        color: '#0A000000',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  @Builder
  buildMatchingQuestion() {
    if (this.currentQuestionData && this.currentQuestionData.options) {
      Column({ space: 24 }) {
        Text('请为英文单词选择正确的中文释义')
          .fontSize(16)
          .fontColor('#666666')

        Column({ space: 12 }) {
          Text('单词：')
            .fontSize(14)
            .fontColor('#999999')

          Text(this.currentQuestionData.questionContent)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.Black)
            .textAlign(TextAlign.Center)
        }

        Column({ space: 12 }) {
          ForEach(this.currentQuestionData.options, (option: string) => {
            Button(option, { type: ButtonType.Normal })
              .width('100%')
              .height(52)
              .fontSize(16)
              .backgroundColor(this.selectedOption === option ? '#E6F0FF' : Color.White)
              .fontColor(this.selectedOption === option ? '#007DFF' : '#333333')
              .border({
                width: 1,
                color: this.selectedOption === option ? '#007DFF' : '#E8E8E8'
              })
              .borderRadius(8)
              .onClick(() => {
                this.selectedOption = option;
              })
          })
        }
        .width('100%')
      }
      .width('100%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(16)
      .shadow({
        radius: 4,
        color: '#0A000000',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  @Builder
  buildTestResult() {
    Column({ space: 30 }) {
      Image($r('app.media.ic_result'))
        .width(120)
        .height(120)

      Text(this.score >= 60 ? '测试通过！' : '再接再厉')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.Black)

      Column({ space: 8 }) {
        Text('得分')
          .fontSize(16)
          .fontColor('#666666')

        Row({ space: 4 }) {
          Text(this.score.toString())
            .fontSize(48)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.score >= 60 ? '#52C41A' : '#FF4D4F')

          Text('/100')
            .fontSize(24)
            .fontColor('#999999')
            .margin({ top: 12 })
        }
      }

      Column({ space: 12 }) {
        Row() {
          Text('测试模式：')
            .fontSize(14)
            .fontColor('#666666')
            .width(100)

          Text(this.getTestModeText())
            .fontSize(14)
            .fontColor('#333333')
            .fontWeight(FontWeight.Medium)
        }

        Row() {
          Text('正确率：')
            .fontSize(14)
            .fontColor('#666666')
            .width(100)

          Text(`${this.score}%`)
            .fontSize(14)
            .fontColor('#333333')
            .fontWeight(FontWeight.Medium)
        }

        Row() {
          Text('用时：')
            .fontSize(14)
            .fontColor('#666666')
            .width(100)

          Text(this.formatTime(this.timeUsed))
            .fontSize(14)
            .fontColor('#333333')
            .fontWeight(FontWeight.Medium)
        }
      }
      .width('80%')
      .padding(16)
      .backgroundColor(Color.White)
      .borderRadius(12)
      .shadow({
        radius: 4,
        color: '#0A000000',
        offsetX: 0,
        offsetY: 1
      })

      Row({ space: 20 }) {
        Button('重新测试', { type: ButtonType.Normal })
          .width(120)
          .height(48)
          .backgroundColor('#F0F5FF')
          .fontColor('#007DFF')
          .fontSize(16)
          .borderRadius(24)
          .onClick(() => {
            this.restartTest();
          })

        Button('返回主页', { type: ButtonType.Capsule })
          .width(120)
          .height(48)
          .backgroundColor('#007DFF')
          .fontColor(Color.White)
          .fontSize(16)
          .borderRadius(24)
          .onClick(() => {
            this.restartTest();
          })
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  async startTest() {
    try {
      this.loading = true;
      this.testStarted = true;
      this.testCompleted = false;
      this.currentQuestion = 0;
      this.score = 0;
      this.timeUsed = 0;

      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (!context) {
        prompt.showToast({
          message: '无法获取上下文，请重试',
          duration: 2000
        });
        this.loading = false;
        this.testStarted = false;
        return;
      }

      const testType = this.testMode === 'spelling' ? TestType.SPELLING : TestType.MATCHING;

      const isCet4 = this.storageData.isCet4;

      const userId = this.storageData.currentUserId || 'default_user';
      const bookId = this.storageData.currentBookId || (isCet4 ? 1 : 2);

      this.testSession = await this.testService.createTest(
        userId,
        bookId,
        testType,
        this.totalQuestions,
        'medium',
        context,
        isCet4
      );

      if (!this.testSession || this.testSession.questions.length === 0) {
        prompt.showToast({
          message: '无法创建测试，请确保已学习单词',
          duration: 2000
        });
        this.testStarted = false;
        this.loading = false;
        return;
      }

      this.totalQuestions = this.testSession.questions.length;
      this.currentQuestionData = this.testSession.questions[0];
      this.spellingAnswer = '';
      this.selectedOption = '';

      this.timerId = setInterval(() => {
        this.timeUsed++;
      }, 1000);

      this.loading = false;
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      prompt.showToast({
        message: `开始测试失败: ${errorMessage}`,
        duration: 3000
      });
      this.testStarted = false;
      this.loading = false;
      this.testSession = null;
      this.currentQuestionData = null;
    }
  }

  canSubmit(): boolean {
    if (this.testMode === 'spelling') {
      return this.spellingAnswer.trim().length > 0;
    } else if (this.testMode === 'matching') {
      return this.selectedOption.length > 0;
    }
    return false;
  }

  async nextQuestion() {
    if (!this.testSession || !this.currentQuestionData) {
      return;
    }

    const userAnswer = this.testMode === 'spelling' ? this.spellingAnswer : this.selectedOption;
    if (userAnswer.trim().length === 0) {
      prompt.showToast({
        message: '请先输入答案',
        duration: 1500
      });
      return;
    }

    try {
      const result = await this.testService.submitTestAnswer(
        this.testSession,
        this.currentQuestion,
        userAnswer
      );

      if (result.isCorrect) {
        prompt.showToast({
          message: '回答正确！',
          duration: 1000
        });
      } else {
        prompt.showToast({
          message: `回答错误，正确答案是：${result.correctAnswer}`,
          duration: 2000
        });
      }

      if (this.currentQuestion < this.totalQuestions - 1) {
        this.currentQuestion += 1;
        this.currentQuestionData = this.testSession.questions[this.currentQuestion];
        this.spellingAnswer = '';
        this.selectedOption = '';
      }
    } catch (error) {
      prompt.showToast({
        message: '提交答案失败，请重试',
        duration: 2000
      });
    }
  }

  previousQuestion() {
    if (!this.testSession || this.currentQuestion <= 0) {
      return;
    }

    this.currentQuestion -= 1;
    this.currentQuestionData = this.testSession.questions[this.currentQuestion];

    const previousAnswer = this.testSession.answers[this.currentQuestion];
    if (previousAnswer) {
      if (this.testMode === 'spelling') {
        this.spellingAnswer = previousAnswer.answer as string;
      } else {
        this.selectedOption = previousAnswer.answer as string;
      }
    } else {
      this.spellingAnswer = '';
      this.selectedOption = '';
    }
  }

  async completeTest() {
    if (!this.testSession || !this.currentQuestionData) {
      return;
    }

    const userAnswer = this.testMode === 'spelling' ? this.spellingAnswer : this.selectedOption;
    if (userAnswer.trim().length === 0) {
      prompt.showToast({
        message: '请先输入答案',
        duration: 1500
      });
      return;
    }

    try {
      await this.testService.submitTestAnswer(
        this.testSession,
        this.currentQuestion,
        userAnswer
      );

      const result = await this.testService.completeTest(this.testSession);
      this.score = result.score;
      this.testCompleted = true;

      if (this.timerId !== -1) {
        clearInterval(this.timerId);
        this.timerId = -1;
      }

      prompt.showToast({
        message: `测试完成！得分：${result.score}分`,
        duration: 2000
      });
    } catch (error) {
      prompt.showToast({
        message: '完成测试失败，请重试',
        duration: 2000
      });
    }
  }

  restartTest() {
    this.testCompleted = false;
    this.testStarted = false;
    this.currentQuestion = 0;
    this.score = 0;
    this.timeUsed = 0;
    this.testSession = null;
    this.currentQuestionData = null;
    this.spellingAnswer = '';
    this.selectedOption = '';

    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  formatTime(seconds: number): string {
    const mins = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
  }

  getTestModeText(): string {
    switch (this.testMode) {
      case 'spelling': return '拼写测试';
      case 'matching': return '词义匹配';
      case 'review': return '单词复习';
      default: return '未知模式';
    }
  }
}
