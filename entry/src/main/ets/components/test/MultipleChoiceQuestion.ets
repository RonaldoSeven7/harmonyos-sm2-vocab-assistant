interface optionStates{
  isSelected: boolean;
  isCorrect: boolean;
  showResult: boolean;
  backgroundColor: ResourceColor;
  borderColor: ResourceColor;
  textColor: ResourceColor;
};

@Component
export struct MultipleChoiceQuestion {
  @Prop questionText: string = '';
  @Prop optionList: string[] = [];
  @Prop correctAnswerText: string = '';
  @Prop selectedAnswerText: string = '';
  @Prop showResultFlag: boolean = false;
  @Prop isDisabled: boolean = false;

  @Prop onAnswerSelect?: (answer: string) => void;

  @Local private borderColorValue: ResourceColor = $r('app.color.border_color');
  @Local private optionStates: Array<optionStates> = [];

  @Local private isCorrect: boolean = false;
  @Local private feedbackIcon: Resource = $r('app.media.ic_success');
  @Local private feedbackColor: ResourceColor = $r('app.color.success_color');
  @Local private feedbackText: string = '';
  @Local private explanationText: string = '';
  aboutToAppear() {
    this.updateDisplayData();
  }

  aboutToUpdate() {
    this.updateDisplayData();
  }

  private updateDisplayData(): void {
    this.borderColorValue = this.calculateBorderColor();

    this.optionStates = this.generateOptionStates();
    this.updateFeedbackData();
  }
  private updateFeedbackData(): void {
    this.isCorrect = this.selectedAnswerText === this.correctAnswerText;
    this.feedbackIcon = this.isCorrect ? $r('app.media.ic_success') : $r('app.media.ic_error');
    this.feedbackColor = this.isCorrect ? $r('app.color.success_color') : $r('app.color.error_color');
    this.feedbackText = this.isCorrect ? '回答正确！' : '回答错误';
    this.explanationText = this.isCorrect ? '继续加油！' : '记住这个单词，下次不要再错了';
  }
  private calculateBorderColor(): ResourceColor {
    if (!this.showResultFlag) return $r('app.color.border_color');

    if (this.selectedAnswerText === this.correctAnswerText) {
      return $r('app.color.success_color');
    } else if (this.selectedAnswerText) {
      return $r('app.color.error_color');
    }

    return $r('app.color.border_color');
  }

  private generateOptionStates(): Array<optionStates> {
    return this.optionList.map(option => {
      const isSelected = this.selectedAnswerText === option;
      const isCorrect = option === this.correctAnswerText;
      const showResult = this.showResultFlag;

      let backgroundColor: ResourceColor = $r('app.color.background_primary');
      let borderColor: ResourceColor = $r('app.color.border_color');
      let textColor: ResourceColor = $r('app.color.text_primary');

      if (showResult) {
        if (isCorrect) {
          backgroundColor = $r('app.color.success_color');
          borderColor = $r('app.color.success_color');
          textColor = $r('app.color.background_primary');
        } else if (isSelected && !isCorrect) {
          backgroundColor = $r('app.color.error_color');
          borderColor = $r('app.color.error_color');
          textColor = $r('app.color.background_primary');
        }
      } else if (isSelected) {
        backgroundColor = $r('app.color.primary_color');
        borderColor = $r('app.color.primary_color');
        textColor = $r('app.color.background_primary');
      }
      const result:optionStates={
        isSelected,
        isCorrect,
        showResult,
        backgroundColor,
        borderColor,
        textColor
      };
      return result;
    });
  }


  build() {
    Column({ space: 20 }) {
      Text(this.questionText)
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
        .width('100%')
        .lineHeight(26)

      Column({ space: 12 }) {
        ForEach(this.optionList, (option:string, index) => {
          this.buildOption(option, index)
        })
      }
      .width('100%')

      if (this.showResultFlag && this.selectedAnswerText) {
        this.buildResultFeedback()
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
  private buildOption(option: string, index: number) {

    Row({ space: 12 }) {
      Circle({ width: 24, height: 24 })
        .fill(this.optionStates[index].showResult ? this.optionStates[index].textColor : this.optionStates[index].backgroundColor)
        .border({
          width: 1,
          color: this.optionStates[index].showResult ? this.optionStates[index].textColor : this.optionStates[index].borderColor
        })

      Text(String.fromCharCode(65 + index))
        .fontSize(14)
        .fontColor(this.optionStates[index].showResult ? this.optionStates[index].backgroundColor : this.optionStates[index].textColor)
        .fontWeight(FontWeight.Bold)
        .position({ x: '50%', y: '50%' })
        .translate({ x: -6, y: -8 })

      Text(option)
        .fontSize(16)
        .fontColor(this.optionStates[index].textColor)
        .textAlign(TextAlign.Start)
        .layoutWeight(1)
        .lineHeight(22)

      if (this.optionStates[index].isSelected && !this.optionStates[index].showResult) {
        Image($r('app.media.ic_checkbox_unchecked'))
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor(this.optionStates[index].textColor)
      } else if (this.optionStates[index].showResult) {
        if (this.optionStates[index].isCorrect) {
          Image($r('app.media.ic_check_circle'))
            .width(20)
            .height(20)
            .objectFit(ImageFit.Contain)
            .fillColor($r('app.color.background_primary'))
        } else if (this.optionStates[index].isSelected) {
          Image($r('app.media.ic_close_circle'))
            .width(20)
            .height(20)
            .objectFit(ImageFit.Contain)
            .fillColor($r('app.color.background_primary'))
        }
      }
    }
    .padding({ top: 12, right: 16, bottom: 12, left: 16 })
    .backgroundColor(this.optionStates[index].backgroundColor)
    .border({
      width: 1,
      color: this.optionStates[index].borderColor,
      radius: 12
    })
    .borderRadius(12)
    .width('100%')
    .enabled(!this.isDisabled && !this.optionStates[index].showResult)
    .onClick(() => {
      if (!this.isDisabled && !this.optionStates[index].showResult) {
        if (this.onAnswerSelect) {
          this.onAnswerSelect(option);
        }
      }
    })
  }

  @Builder
  private buildResultFeedback() {

    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Image(this.feedbackIcon)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor(this.feedbackColor)

        Text(this.feedbackText)
          .fontSize(16)
          .fontColor(this.feedbackColor)
          .fontWeight(FontWeight.Medium)
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)

      if (!this.isCorrect) {
        Text(`正确答案: ${this.correctAnswerText}`)
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
          .width('100%')
      }

      Text(this.isCorrect ? '继续加油！' : '记住这个单词，下次不要再错了')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .textAlign(TextAlign.Center)
        .width('100%')
    }
    .padding({ top: 16, bottom: 8 })
    .border({
      width: { top: 1 },
      color: $r('app.color.border_color')
    })
  }
}