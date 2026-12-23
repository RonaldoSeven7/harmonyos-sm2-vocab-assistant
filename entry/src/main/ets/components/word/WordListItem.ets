import router from '@ohos.router';
import { Word } from '../../model/Word';
import { LearningRecord } from '../../model/LearningRecord';
import { Tag } from '../common/Tag';

interface filledAndColor{ filled: boolean; color: ResourceColor };
interface indicatorConfig { radius: number; spacing: number; totalWidth: number };
@Component
export struct WordListItem {
  @Prop wordData: Word = new Word();
  @Prop learningRecordData?: LearningRecord;
  @Prop showCheckboxFlag: boolean = false;
  @Prop isChecked: boolean = false;
  @Prop onCheckChange?: (checked: boolean) => void;

  @Local private isPressed: boolean = false;

  @Local private wordText: string = '';
  @Local private phoneticText: string = '';
  @Local private shortTranslationText: string = '';
  @Local private hasWordType: boolean = false;
  @Local private wordTypeText: string = '';
  @Local private familiarityValue: number = 0;
  @Local private hasLearningRecord: boolean = false;
  @Local private familiarityIndicators: Array<filledAndColor> = [];
  @Local private indicatorConfig:indicatorConfig= { radius: 0, spacing: 0, totalWidth: 0 };

  aboutToAppear() {
    this.updateDisplayData();
  }

  aboutToUpdate() {
    this.updateDisplayData();
  }

  private updateDisplayData(): void {
    this.wordText = this.wordData.getWord();
    this.phoneticText = `/${this.wordData.getPhonetic('us')}/`;
    this.shortTranslationText = this.generateShortTranslation(this.wordData.getTranslation());
    this.wordTypeText = this.wordData.getType() || '';
    this.hasWordType = !!this.wordData.getType();

    this.hasLearningRecord = !!this.learningRecordData;
    if (this.learningRecordData) {
      this.familiarityValue = this.learningRecordData.getFamiliarity();
      this.familiarityIndicators = this.generateFamiliarityIndicators(this.familiarityValue);
      this.indicatorConfig = this.calculateIndicatorConfig();
    }
  }

  private generateShortTranslation(translation: string): string {
    const parts = translation.split('；');
    return parts[0] || translation;
  }

  private calculateIndicatorConfig(): indicatorConfig {
    const radius = 4;
    const spacing = 2;
    const totalWidth = (radius * 2 * 5) + (spacing * 4);
    return { radius, spacing, totalWidth };
  }

  private generateFamiliarityIndicators(familiarity: number): Array<filledAndColor> {
    const indicators: Array<filledAndColor> = [];
    const color = this.getFamiliarityColor(familiarity);

    for (let i = 0; i < 5; i++) {
      indicators.push({
        filled: i < Math.floor(familiarity),
        color: color
      });
    }
    return indicators;
  }

  private getFamiliarityColor(familiarity: number): ResourceColor {
    if (familiarity <= 2) return $r('app.color.error_color');
    if (familiarity <= 3) return $r('app.color.warning_color');
    if (familiarity <= 4) return $r('app.color.success_color');
    return $r('app.color.primary_color');
  }

  build() {
    Row({ space: 12 }) {
      if (this.showCheckboxFlag) {
        this.buildCheckbox()
      }

      this.buildWordInfo()

      if (this.hasLearningRecord) {
        this.buildFamiliarityIndicator()
      }
    }
    .padding({ top: 12, right: 16, bottom: 12, left: 16 })
    .backgroundColor(this.isPressed ? $r('app.color.background_secondary') : $r('app.color.background_primary'))
    .width('100%')
    .height(64)
    .onClick(() => {
      this.onItemClick();
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.isPressed = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.isPressed = false;
      }
    })
  }

  @Builder
  private buildCheckbox() {
    Image(this.isChecked ? $r("app.media.ic_checkbox_checked") : $r('app.media.ic_checkbox_unchecked'))
      .width(20)
      .height(20)
      .objectFit(ImageFit.Contain)
      .fillColor(this.isChecked ? $r('app.color.primary_color') : $r('app.color.text_tertiary'))
      .onClick((event: ClickEvent) => {
        if (this.onCheckChange) {
          this.onCheckChange(!this.isChecked);
        }
      })
  }

  @Builder
  private buildWordInfo() {
    Column({ space: 2 }) {
      Row({ space: 8 }) {
        Text(this.wordText)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)

        if (this.hasWordType) {
          Tag({
            tagText: this.wordTypeText,
            tagColor: $r('app.color.primary_color'),
            tagTextColor: $r('app.color.background_primary'),
            tagSize: 'small'
          })
        }
      }
      .width('100%')

      Row({ space: 8 }) {
        Text(this.phoneticText)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text('•')
          .fontSize(12)
          .fontColor($r('app.color.text_tertiary'))

        Text(this.shortTranslationText)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
      }
      .width('100%')
    }
    .layoutWeight(1)
  }

  @Builder
  private buildFamiliarityIndicator() {
    Row({ space: this.indicatorConfig.spacing }) {
      ForEach(this.familiarityIndicators, (indicator: filledAndColor) => {
        Circle({ width: this.indicatorConfig.radius * 2, height: this.indicatorConfig.radius * 2 })
          .fill(indicator.filled ? indicator.color : $r('app.color.background_secondary'))
          .border({
            width: 1,
            color: indicator.filled ? indicator.color : $r('app.color.border_color'),
            radius: this.indicatorConfig.radius
          })
      })
    }
    .width(this.indicatorConfig.totalWidth)
    .height(this.indicatorConfig.radius * 2)
  }

  private onItemClick(): void {
  }
}