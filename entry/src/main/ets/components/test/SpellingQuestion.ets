import { PrimaryButton } from "../common/PrimaryButton";
interface letterColumns{
  letter: string;
  userLetter: string;
  isCorrect: boolean;
  hasUserLetter: boolean;
}
@Component
export struct SpellingQuestion {
  @Prop questionText: string = '';
  @Prop hintText: string = '';
  @Prop correctAnswerText: string = '';
  @Prop userAnswerText: string = '';
  @Prop showResultFlag: boolean = false;
  @Prop isDisabled: boolean = false;

  @Prop onAnswerChange?: (answer: string) => void;
  @Prop onSubmitAnswer?: () => void;

  @Local private inputValue: string = '';

  @Local private borderColorValue: ResourceColor = $r('app.color.border_color');
  @Local private inputBorderColorValue: ResourceColor = $r('app.color.border_color');
  @Local private isCorrect: boolean = false;
  @Local private normalizedCorrectAnswer: string = '';
  @Local private normalizedUserAnswer: string = '';
  @Local private answerLengthText: string = '';
  @Local private feedbackTitleText: string = '';
  @Local private feedbackTitleColor: ResourceColor = $r('app.color.text_primary');
  @Local private feedbackIcon: Resource = $r('app.media.ic_success');
  @Local private letterColumns: Array<letterColumns> = [];
  aboutToAppear() {
    this.updateDisplayData();
  }

  aboutToUpdate() {
    this.updateDisplayData();
  }

  private updateDisplayData(): void {
    this.inputValue = this.userAnswerText;

    this.borderColorValue = this.calculateBorderColor();
    this.inputBorderColorValue = this.calculateInputBorderColor();

    this.updateFeedbackData();

    this.answerLengthText = `长度: ${this.inputValue.length}`;
    this.updateLetterColumnsData();
  }

  private calculateBorderColor(): ResourceColor {
    if (!this.showResultFlag) return $r('app.color.border_color');

    if (this.userAnswerText.toLowerCase() === this.correctAnswerText.toLowerCase()) {
      return $r('app.color.success_color');
    } else if (this.userAnswerText) {
      return $r('app.color.error_color');
    }

    return $r('app.color.border_color');
  }

  private calculateInputBorderColor(): ResourceColor {
    if (this.showResultFlag) {
      if (this.userAnswerText.toLowerCase() === this.correctAnswerText.toLowerCase()) {
        return $r('app.color.success_color');
      } else if (this.userAnswerText) {
        return $r('app.color.error_color');
      }
    }

    return this.inputValue ? $r('app.color.primary_color') : $r('app.color.border_color');
  }

  private updateFeedbackData(): void {
    this.normalizedCorrectAnswer = this.correctAnswerText.toLowerCase();
    this.normalizedUserAnswer = this.userAnswerText.toLowerCase();
    this.isCorrect = this.normalizedUserAnswer === this.normalizedCorrectAnswer;
    this.feedbackTitleText = this.isCorrect ? '拼写正确！' : '拼写错误';
    this.feedbackTitleColor = this.isCorrect ? $r('app.color.success_color') : $r('app.color.error_color');
    this.feedbackIcon = this.isCorrect ? $r('app.media.ic_success') : $r('app.media.ic_error');
  }
  private updateLetterColumnsData(): void {
    this.letterColumns = [];

    for (let i = 0; i < this.normalizedCorrectAnswer.length; i++) {
      const letter = this.normalizedCorrectAnswer[i];
      const userLetter = this.normalizedUserAnswer[i] || '';
      const isCorrect = userLetter === letter;
      const hasUserLetter = userLetter !== '';

      this.letterColumns.push({
        letter: letter,
        userLetter: userLetter,
        isCorrect: isCorrect,
        hasUserLetter: hasUserLetter
      });
    }
  }

  build() {
    Column({ space: 20 }) {
      this.buildQuestion()

      this.buildInputArea()

      if (this.hintText && !this.showResultFlag) {
        this.buildHint()
      }

      if (this.showResultFlag) {
        this.buildResultFeedback()
      }

      if (!this.showResultFlag && !this.isDisabled) {
        this.buildSubmitButton()
      }
    }
    .padding(20)
    .backgroundColor($r('app.color.background_primary'))
    .borderRadius(16)
    .border({
      width: 2,
      color: this.borderColorValue,
      radius: 16
    })
    .width('100%')
  }

  @Builder
  private buildQuestion() {
    Column({ space: 8 }) {
      Text(this.questionText)
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
        .width('100%')
        .lineHeight(26)
    }
    .width('100%')
  }

  @Builder
  private buildInputArea() {
    Column({ space: 8 }) {
      TextInput({
        text: this.inputValue,
        placeholder: '请输入单词拼写'
      })
        .width('100%')
        .height(50)
        .backgroundColor(this.isDisabled ? $r('app.color.background_secondary') : $r('app.color.background_primary'))
        .border({
          width: 2,
          color: this.inputBorderColorValue,
          radius: 8
        })
        .padding({ left: 16, right: 16 })
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
        .caretColor($r('app.color.primary_color'))
        .type(InputType.Normal)
        .enabled(!this.isDisabled && !this.showResultFlag)
        .onChange((value: string) => {
          this.inputValue = value.toLowerCase();
          if (this.onAnswerChange) {
            this.onAnswerChange(this.inputValue);
          }
        })
        .onSubmit(() => {
          if (!this.isDisabled && !this.showResultFlag) {
            if (this.onSubmitAnswer) {
              this.onSubmitAnswer();
            }
          }
        })

      if (!this.showResultFlag) {
        Text(this.answerLengthText)
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
          .textAlign(TextAlign.Center)
          .width('100%')
      }
    }
    .width('100%')
  }

  @Builder
  private buildHint() {
    Row({ space: 8 }) {
      Image($r('app.media.ic_lightbulb'))
        .width(16)
        .height(16)
        .objectFit(ImageFit.Contain)
        .fillColor($r('app.color.warning_color'))

      Text(`提示: ${this.hintText}`)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .textAlign(TextAlign.Start)
        .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
    .backgroundColor($r('app.color.background_secondary'))
    .borderRadius(8)
  }

  @Builder
  private buildResultFeedback() {
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        Image(this.feedbackIcon)
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .fillColor(this.feedbackTitleColor)

        Text(this.feedbackTitleText)
          .fontSize(18)
          .fontColor(this.feedbackTitleColor)
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)

      this.buildAnswerComparison()

      if (!this.isCorrect) {
        this.buildLetterComparison()
      }
    }
    .padding({ top: 16, bottom: 8 })
    .border({
      width: { top: 1 },
      color: $r('app.color.border_color')
    })
  }

  @Builder
  private buildAnswerComparison() {
    Column({ space: 8 }) {
      if (!this.isCorrect) {
        Row({ space: 8 }) {
          Text('你的答案:')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .width(80)

          Text(this.normalizedUserAnswer)
            .fontSize(16)
            .fontColor($r('app.color.error_color'))
            .fontWeight(FontWeight.Medium)
            .decoration({ type: TextDecorationType.LineThrough })
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
      }

      Row({ space: 8 }) {
        Text(this.isCorrect ? '答案:' : '正确答案:')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .width(80)

        Text(this.normalizedCorrectAnswer)
          .fontSize(16)
          .fontColor($r('app.color.success_color'))
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)
    }
    .width('100%')
  }

  @Builder
  private buildLetterComparison() {
    Column({ space: 8 }) {
      Text('字母对比:')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .textAlign(TextAlign.Start)

      Row({ space: 4 }) {
        ForEach(this.letterColumns, (columnData: letterColumns, index: number) => {
          this.buildLetterColumn(columnData);
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .padding({ top: 8 })
  }

  @Builder
  private buildLetterColumn(columnData:letterColumns) {

    Column({ space: 2 }) {
      Text(columnData.letter.toUpperCase())
        .fontSize(14)
        .fontColor(columnData.isCorrect ? $r('app.color.success_color') : $r('app.color.text_primary'))
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)
        .width(24)

      if (columnData.hasUserLetter && !columnData.isCorrect) {
        Text(columnData.userLetter.toUpperCase())
          .fontSize(12)
          .fontColor($r('app.color.error_color'))
          .textAlign(TextAlign.Center)
          .width(24)
          .decoration({ type: TextDecorationType.LineThrough })
      }

      Line()
        .width(24)
        .height(1)
        .backgroundColor(columnData.isCorrect ? $r('app.color.success_color') : $r('app.color.text_tertiary'))
    }
    .width(24)
  }

  @Builder
  private buildSubmitButton() {
    PrimaryButton({
      buttonText: '提交答案',
      buttonWidth: '100%',
      buttonHeight: 44,
      buttonFontSize: 16,
      isDisabled: this.inputValue.trim().length === 0
    })
      .onClick(() => {
        if (this.onSubmitAnswer) {
          this.onSubmitAnswer();
        }
      })
      .margin({ top: 8 })
  }
}