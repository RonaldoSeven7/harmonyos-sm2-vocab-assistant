import { Sentence, Word } from '../../model/Word';
import { LearningRecord } from '../../model/LearningRecord';
import { Tag } from '../common/Tag';
import {SecondaryButton}from '../common/SecondaryButton'
import { PrimaryButton } from '../common/PrimaryButton';

interface textAndColor { text: string; color: ResourceColor };
@Component
export struct WordCard {
  @Prop wordData: Word = new Word();
  @Prop learningRecordData?: LearningRecord;
  @Prop showActionButtons: boolean = true;
  @Prop isCompact: boolean = false;
  @Prop onCardClick?: () => void;

  @Local private isExpanded: boolean = false;

  @Local private phoneticText: string = '';
  @Local private hasType: boolean = false;
  @Local private hasSentences: boolean = false;
  @Local private hasLearningRecord: boolean = false;
  @Local private familiarityLevelInfo:textAndColor = { text: '', color: $r('app.color.text_tertiary') };
  @Local private statusColor: ResourceColor = $r('app.color.text_tertiary');
  @Local private statusDescription: string = '';
  @Local private reviewCountText: string = '';
  @Local private nextReviewTimeText: string = '';
  @Local private translationText: string = '';
  @Local private wordText: string = '';

  aboutToAppear() {
    this.updateDisplayData();
  }

  aboutToUpdate() {
    this.updateDisplayData();
  }

  private updateDisplayData(): void {
    this.wordText = this.wordData.getWord();
    this.translationText = this.wordData.getTranslation();
    this.phoneticText = `/${this.wordData.getPhonetic('us')}/`;

    this.hasType = !!this.wordData.getType();
    this.hasSentences = this.wordData.getSentences().length > 0;
    this.hasLearningRecord = !!this.learningRecordData;

    if (this.learningRecordData) {
      const familiarity = this.learningRecordData.getFamiliarity();
      const levelIndex = Math.min(Math.floor(familiarity) - 1, 3);
      const levels:textAndColor[] = [
        { text: '生疏', color: $r('app.color.error_color') },
        { text: '一般', color: $r('app.color.warning_color') },
        { text: '熟悉', color: $r('app.color.success_color') },
        { text: '精通', color: $r('app.color.primary_color') }
      ];
      this.familiarityLevelInfo = levels[levelIndex] || levels[0];
    }

    if (this.learningRecordData) {
      this.statusDescription = this.learningRecordData.getStatusDescription();
      this.statusColor = this.getStatusColor(this.learningRecordData.getStatus());
      this.reviewCountText = this.learningRecordData.getReviewCount().toString();
      this.nextReviewTimeText = this.learningRecordData.getNextReviewTimeFormatted() || '';
    }
  }

  private getStatusColor(status: string): ResourceColor {
    const statusColors: Record<string, ResourceColor> = {
      'new': $r('app.color.text_tertiary'),
      'learning': $r('app.color.warning_color'),
      'learned': $r('app.color.success_color'),
      'tested': $r('app.color.primary_color'),
      'mastered': $r('app.color.primary_color'),
      'reviewing': $r('app.color.warning_color')
    };
    return statusColors[status] || $r('app.color.text_tertiary');
  }

  build() {
    Column({ space: this.isCompact ? 8 : 12 }) {
      this.buildWordHeader()

      if (!this.isCompact && this.isExpanded) {
        this.buildWordDetails()
      }

      if (this.showActionButtons && !this.isCompact) {
        this.buildActionButtons()
      }
    }
    .padding(this.isCompact ? 12 : 16)
    .backgroundColor($r('app.color.background_primary'))
    .borderRadius(12)
    .border({
      width: 1,
      color: $r('app.color.border_color'),
      radius: 12
    })
    .width('100%')
    .onClick(() => {
      if (this.onCardClick) {
        this.onCardClick();
      } else if (!this.isCompact) {
        this.isExpanded = !this.isExpanded;
      }
    })
  }

  @Builder
  private buildWordHeader() {
    Row({ space: 8 }) {
      Column({ space: 2 }) {
        Text(this.wordText)
          .fontSize(this.isCompact ? 18 : 22)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Start)
          .width('100%')

        Row({ space: 8 }) {
          Text(this.phoneticText)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))

          if (this.hasType) {
            Tag({
              tagText: this.wordData.getType(),
              tagColor: $r('app.color.primary_color'),
              tagTextColor: $r('app.color.background_primary'),
              tagSize: 'small'
            })
          }

          if (this.hasLearningRecord) {
            this.buildFamiliarityTag()
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
      }
      .layoutWeight(1)

      if (!this.isCompact) {
        Image(this.isExpanded ? $r('app.media.ic_expand_less') : $r('app.media.ic_expand_more'))
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .fillColor($r('app.color.text_tertiary'))
      }
    }
    .width('100%')
  }

  @Builder
  private buildWordDetails() {
    Column({ space: 12 }) {
      Column({ space: 4 }) {
        Text('释义')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .fontWeight(FontWeight.Medium)
          .width('100%')
          .textAlign(TextAlign.Start)

        Text(this.translationText)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .textAlign(TextAlign.Start)
          .lineHeight(22)
      }
      .width('100%')

      if (this.hasSentences) {
        Column({ space: 4 }) {
          Text('例句')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .textAlign(TextAlign.Start)

          ForEach(this.wordData.getSentences(), (sentence:Sentence, index) => {
            Column({ space: 2 }) {
              Text(`${index + 1}. ${sentence.getSentence()}`)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .width('100%')
                .textAlign(TextAlign.Start)
                .fontStyle(FontStyle.Italic)

              Text(sentence.getTranslation())
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .width('100%')
                .textAlign(TextAlign.Start)
                .margin({ left: 12 })
            }
            .width('100%')
            .margin({ bottom: 6 })
          })
        }
        .width('100%')
      }

      if (this.hasLearningRecord) {
        this.buildLearningInfo()
      }
    }
    .width('100%')
    .margin({ top: 8 })
  }

  @Builder
  private buildLearningInfo() {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Text('学习状态:')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))

        Tag({
          tagText: this.statusDescription,
          tagColor: this.statusColor,
          tagTextColor: $r('app.color.background_primary'),
          tagSize: 'small'
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)

      Row({ space: 8 }) {
        Text('复习次数:')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))

        Text(this.reviewCountText)
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)

        if (this.learningRecordData!.getNextReviewTime()) {
          Text('下次复习:')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .margin({ left: 16 })

          Text(this.nextReviewTimeText)
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)
        }
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
    .border({
      width: { top: 1 },
      color: $r('app.color.border_color')
    })
  }

  @Builder
  private buildActionButtons() {
    Row({ space: 8 }) {
      SecondaryButton({
        buttonText: '发音',
        buttonTextColor: $r('app.color.primary_color'),
        buttonBorderColor: $r('app.color.primary_color'),
        buttonWidth: '50%',
        buttonHeight: 32,
        buttonFontSize: 14
      })
        .onClick(() => {
          this.playPronunciation();
        })

      PrimaryButton({
        buttonText: '测试',
        buttonWidth: '50%',
        buttonHeight: 32,
        buttonFontSize: 14
      })
        .onClick(() => {
          this.startTest();
        })
    }
    .width('100%')
  }

  @Builder
  private buildFamiliarityTag() {
    Tag({
      tagText: this.familiarityLevelInfo.text,
      tagColor: this.familiarityLevelInfo.color,
      tagTextColor: $r('app.color.background_primary'),
      tagSize: 'small'
    })
  }

  private playPronunciation(): void {
  }

  private startTest(): void {
  }
}