import { Word } from '../../model/Word';
import { PrimaryButton } from '../common/PrimaryButton';
import { SecondaryButton } from '../common/SecondaryButton';
import { Tag } from '../common/Tag';

@Component
export struct LearningCard {
  @Prop wordData: Word = new Word();
  @Prop showTranslationFlag: boolean = false;
  @Prop cardMode: 'word' | 'meaning' = 'word';

  @Local private isFlipped: boolean = false;
  @Local private showHintFlag: boolean = false;

  @Local private wordText: string = '';
  @Local private phoneticText: string = '';
  @Local private translationText: string = '';
  @Local private wordType: string = '';
  @Local private hasWordType: boolean = false;
  @Local private hintText: string = '';
  @Local private shouldShowHint: boolean = false;
  @Local private shouldShowFlipHint: boolean = false;

  aboutToAppear() {
    this.updateDisplayData();
  }

  aboutToUpdate() {
    this.updateDisplayData();
  }

  private updateDisplayData(): void {
    this.wordText = this.wordData.getWord();
    this.phoneticText = `/${this.wordData.getPhonetic('us')}/`;
    this.translationText = this.wordData.getTranslation();
    this.wordType = this.wordData.getType() || '';
    this.hasWordType = !!this.wordData.getType();

    this.hintText = this.generateHintText(this.wordText);

    this.shouldShowHint = this.showHintFlag && !this.showTranslationFlag && !this.isFlipped;
    this.shouldShowFlipHint = !this.showTranslationFlag;
  }

  private generateHintText(word: string): string {
    if (!word || word.length <= 1) {
      return word;
    }
    return word.charAt(0) + ' '.repeat(word.length - 2) + word.charAt(word.length - 1);
  }

  build() {
    Column({ space: 16 }) {
      this.buildCardContent()

      this.buildActionButtons()
    }
    .padding(24)
    .backgroundColor($r('app.color.background_primary'))
    .borderRadius(16)
    .border({
      width: 2,
      color: $r('app.color.border_color'),
      radius: 16
    })
    .width('100%')
    .height(300)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  private buildCardContent() {
    Column({ space: 12 }) {
      if (this.cardMode === 'word' || this.isFlipped) {
        Text(this.wordText)
          .fontSize(32)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)
          .width('100%')

        Text(this.phoneticText)
          .fontSize(16)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
          .width('100%')

        if (this.hasWordType) {
          Tag({
            tagText: this.wordType,
            tagColor: $r('app.color.primary_color'),
            tagTextColor: $r('app.color.background_primary'),
            tagSize: 'medium'
          })
        }
      } else {
        Text(this.translationText)
          .fontSize(20)
          .fontColor($r('app.color.text_primary'))
          .textAlign(TextAlign.Center)
          .width('100%')
          .lineHeight(28)
      }

      if (this.shouldShowHint) {
        this.buildHint()
      }

      if (this.shouldShowFlipHint) {
        Text('点击卡片翻转查看释义')
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))
          .textAlign(TextAlign.Center)
          .width('100%')
          .margin({ top: 16 })
      }
    }
    .width('100%')
    .onClick(() => {
      if (!this.showTranslationFlag) {
        this.isFlipped = !this.isFlipped;
      }
    })
  }

  @Builder
  private buildHint() {
    Column({ space: 4 }) {
      Text('提示')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .textAlign(TextAlign.Center)
        .width('100%')

      Text(this.hintText)
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
        .width('100%')
        .fontStyle(FontStyle.Italic)
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
    .backgroundColor($r('app.color.background_secondary'))
    .borderRadius(8)
  }

  @Builder
  private buildActionButtons() {
    Row({ space: 12 }) {
      if (!this.showTranslationFlag && !this.isFlipped) {
        SecondaryButton({
          buttonText: this.showHintFlag ? '隐藏提示' : '显示提示',
          buttonWidth: 120,
          buttonHeight: 36
        })
          .onClick(() => {
            this.showHintFlag = !this.showHintFlag;
          })
      }

      SecondaryButton({
        buttonText: '发音',
        buttonWidth: 120,
        buttonHeight: 36
      })
        .onClick(() => {
          this.playPronunciation();
        })

      if (this.showTranslationFlag || this.isFlipped) {
        Row({ space: 8 }) {
          SecondaryButton({
            buttonText: '不认识',
            buttonTextColor: $r('app.color.error_color'),
            buttonBorderColor: $r('app.color.error_color'),
            buttonWidth: 100,
            buttonHeight: 36
          })
            .onClick(() => {
              this.onUnknown();
            })

          PrimaryButton({
            buttonText: '认识',
            buttonWidth: 100,
            buttonHeight: 36
          })
            .onClick(() => {
              this.onKnown();
            })
        }
      }
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
  }

  private playPronunciation(): void {
  }

  private onKnown(): void {
  }

  private onUnknown(): void {
  }
}