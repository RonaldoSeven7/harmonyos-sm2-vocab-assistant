import { Tag } from "../common/Tag";

interface encouragementData{ text: string; subtext: string }
@Component
export struct TestResultCard {
  @Prop testScore: number = 0;
  @Prop questionCount: number = 10;
  @Prop correctCount: number = 0;
  @Prop spentTime: number = 0;
  @Prop gradeLevel: string = 'A';
  @Prop achievementList: string[] = [];

  @Local private percentage: number = 0;
  @Local private circleSize: number = 180;
  @Local private strokeWidth: number = 12;
  @Local private radius: number = 0;
  @Local private circumference: number = 0;
  @Local private progress: number = 0;
  @Local private borderColorValue: ResourceColor = $r('app.color.primary_color');
  @Local private scoreColorValue: ResourceColor = $r('app.color.primary_color');
  @Local private gradeColorValue: ResourceColor = $r('app.color.text_tertiary');
  @Local private encouragementData: encouragementData = { text: '', subtext: '' };
  @Local private formattedTime: string = '';
  @Local private accuracyRate: string = '';

  @Local private achievementRows: Array<string[]> = [];

  aboutToAppear() {
    this.updateDisplayData();
  }

  aboutToUpdate() {
    this.updateDisplayData();
  }

  private updateDisplayData(): void {
    this.percentage = this.testScore;
    this.radius = (this.circleSize - this.strokeWidth) / 2;
    this.circumference = 2 * Math.PI * this.radius;
    this.progress = (this.percentage / 100) * this.circumference;

    this.borderColorValue = this.calculateBorderColor();
    this.scoreColorValue = this.calculateScoreColor();
    this.gradeColorValue = this.calculateGradeColor();

    this.encouragementData = this.getEncouragementData();
    this.formattedTime = this.formatTimeData();
    this.accuracyRate = this.calculateAccuracyRate();

    this.calculateAchievementRows();
  }

  private calculateBorderColor(): ResourceColor {
    return this.calculateScoreColor();
  }

  private calculateScoreColor(): ResourceColor {
    if (this.testScore >= 90) return $r('app.color.success_color');
    if (this.testScore >= 70) return $r('app.color.primary_color');
    if (this.testScore >= 60) return $r('app.color.warning_color');
    return $r('app.color.error_color');
  }

  private calculateGradeColor(): ResourceColor {
    const gradeColors: Record<string, ResourceColor> = {
      'A': $r('app.color.success_color'),
      'B': $r('app.color.primary_color'),
      'C': $r('app.color.warning_color'),
      'D': $r('app.color.error_color'),
      'F': $r('app.color.error_color')
    };
    return gradeColors[this.gradeLevel] || $r('app.color.text_tertiary');
  }

  private formatTimeData(): string {
    const minutes = Math.floor(this.spentTime / 60);
    const remainingSeconds = this.spentTime % 60;

    if (minutes === 0) {
      return `${remainingSeconds}秒`;
    } else if (remainingSeconds === 0) {
      return `${minutes}分钟`;
    } else {
      return `${minutes}分${remainingSeconds}秒`;
    }
  }

  private calculateAccuracyRate(): string {
    if (this.questionCount <= 0) return '0.0%';
    const rate = (this.correctCount / this.questionCount) * 100;
    return `${rate.toFixed(1)}%`;
  }

  private getEncouragementData():encouragementData {
    if (this.testScore >= 90) {
      return {
        text: '太棒了！你几乎全都答对了！',
        subtext: '继续保持，你的词汇量很扎实！'
      };
    } else if (this.testScore >= 70) {
      return {
        text: '做得很好！',
        subtext: '再努力一点就能更优秀了！'
      };
    } else if (this.testScore >= 60) {
      return {
        text: '还不错，继续加油！',
        subtext: '复习一下错题，下次会更好！'
      };
    } else {
      return {
        text: '别灰心，继续努力！',
        subtext: '多多复习，一定会进步的！'
      };
    }
  }

  private calculateAchievementRows(): void {
    this.achievementRows = [];
    if (this.achievementList.length === 0) return;

    const maxPerRow = 3;
    let currentRow: string[] = [];

    for (let i = 0; i < this.achievementList.length; i++) {
      currentRow.push(this.achievementList[i]);

      if (currentRow.length === maxPerRow || i === this.achievementList.length - 1) {
        this.achievementRows.push([...currentRow]);
        currentRow = [];
      }
    }
  }

  build() {
    Column({ space: 24 }) {
      Text('测试完成')
        .fontSize(24)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)
        .width('100%')

      this.buildScoreDisplay()

      this.buildStatistics()

      if (this.achievementList.length > 0) {
        this.buildAchievements()
      }

      this.buildEncouragement()
    }
    .padding(24)
    .backgroundColor($r('app.color.background_primary'))
    .borderRadius(20)
    .border({
      width: 2,
      color: this.borderColorValue,
      radius: 20
    })
    .width('100%')
  }

  @Builder
  private buildScoreDisplay() {
    Column({ space: 8 }) {
      Stack() {
        Circle({ width: this.circleSize, height: this.circleSize })
          .fill($r('app.color.background_primary'))
          .border({
            width: this.strokeWidth,
            color: $r('app.color.background_secondary'),
            radius: (this.circleSize - this.strokeWidth) / 2
          })

        Circle({ width: this.circleSize, height: this.circleSize })
          .fill($r('app.color.background_primary'))
          .border({
            width: this.strokeWidth,
            color: this.scoreColorValue,
            radius: (this.circleSize - this.strokeWidth) / 2
          })
          .linearGradient({
            angle: 90,
            colors: [[this.scoreColorValue, 0], [this.scoreColorValue, this.percentage / 100]]
          })

        Column({ space: 4 }) {
          Text(this.testScore.toString())
            .fontSize(48)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Bold)

          Text('分')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))

          Tag({
            tagText: `等级 ${this.gradeLevel}`,
            tagColor: this.gradeColorValue,
            tagTextColor: $r('app.color.background_primary'),
            tagSize: 'medium'
          })
        }
        .alignItems(HorizontalAlign.Center)
      }
      .width(this.circleSize)
      .height(this.circleSize)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  private buildStatistics() {
    Column({ space: 12 }) {
      Text('测试详情')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')
        .textAlign(TextAlign.Start)

      Column({ space: 8 }) {
        this.buildStatItem('题目总数', this.questionCount.toString(), 'ic_list')
        this.buildStatItem('答对题目', `${this.correctCount}`, 'ic_check')
        this.buildStatItem('正确率', this.accuracyRate, 'ic_percent')
        this.buildStatItem('用时', this.formattedTime, 'ic_timer')
      }
      .width('100%')
      .padding(12)
      .backgroundColor($r('app.color.background_secondary'))
      .borderRadius(12)
    }
    .width('100%')
  }

  @Builder
  private buildStatItem(label: string, value: string, icon: string) {
    Row({ space: 12 }) {
      Image($r(`app.media.${icon}`))
        .width(20)
        .height(20)
        .objectFit(ImageFit.Contain)
        .fillColor($r('app.color.text_secondary'))

      Text(label)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .layoutWeight(1)

      Text(value)
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
    }
    .width('100%')
  }

  @Builder
  private buildAchievements() {
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        Image($r('app.media.ic_trophy'))
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor($r('app.color.warning_color'))

        Text('获得成就')
          .fontSize(18)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)

      Column({ space: 8 }) {
        ForEach(this.achievementRows, (row: string[], rowIndex: number) => {
          this.buildAchievementRow(row, rowIndex);
        })
      }
      .width('100%')
    }
    .width('100%')
  }

  @Builder
  private buildAchievementRow(row: string[], rowIndex: number) {
    Row({ space: 8 }) {
      ForEach(row, (achievement: string, index: number) => {
        this.buildAchievementTag(achievement, rowIndex * row.length + index);
      })

      if (row.length < 3) {
        Blank()
          .layoutWeight(3 - row.length)
      }
    }
    .width('100%')
    .justifyContent(FlexAlign.Start)
  }

  @Builder
  private buildAchievementTag(achievement: string, index: number) {
    Tag({
      tagText: achievement,
      tagColor: this.getAchievementColor(index),
      tagTextColor: $r('app.color.background_primary'),
      tagSize: 'medium'
    })
  }

  @Builder
  private buildEncouragement() {
    Column({ space: 8 }) {
      Text(this.encouragementData.text)
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
        .width('100%')

      Text(this.encouragementData.subtext)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .textAlign(TextAlign.Center)
        .width('100%')
    }
    .width('100%')
    .padding({ top: 16, bottom: 8 })
    .border({
      width: { top: 1 },
      color: $r('app.color.border_color')
    })
  }

  private getAchievementColor(index: number): ResourceColor {
    const colors = [
      $r('app.color.primary_color'),
      $r('app.color.success_color'),
      $r('app.color.warning_color'),
      $r('app.color.error_color')
    ];
    return colors[index % colors.length];
  }
}