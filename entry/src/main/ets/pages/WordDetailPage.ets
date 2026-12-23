import router from '@ohos.router';
import { DbHelper } from '../dbUtil/DbHelper';
import { CET4WordDao } from '../dbUtil/dao/CET4WordDao';
import { CET6WordDao } from '../dbUtil/dao/CET6WordDao';
import { CET4WordBean } from '../dbUtil/bean/CET4WordBean';
import { CET6WordBean } from '../dbUtil/bean/CET6WordBean';
import { Word } from '../model/Word';
import { Sentence } from '../model/Word';
import common from '@ohos.app.ability.common';

const TAG: string = 'WordDetailPage';

interface SentenceItem {
  sentence: string;
  translation: string;
}

@Entry
@ComponentV2
export struct WordDetailPage {
  @Local private dbHelper?: DbHelper;
  @Local private wordData?: Word;
  @Local private isLoading: boolean = true;
  @Local private wordId: number = 0;
  @Local private isCet4: boolean = true;

  async aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    if (params) {
      this.wordId = (params['wordId'] as number) || 0;
      this.isCet4 = (params['isCet4'] as boolean) ?? true;
    }
    await this.loadWordDetail();
  }

  

  private async loadWordDetail(): Promise<void> {
    try {
      this.isLoading = true;
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (!context) {
        this.isLoading = false;
        return;
      }

      this.dbHelper = DbHelper.instance(context);
      await this.dbHelper.init();

      let wordBean: CET4WordBean | CET6WordBean | null = null;
      if (this.isCet4) {
        const wordDao: CET4WordDao = this.dbHelper.cet4WordDao();
        wordBean = await wordDao.getById(this.wordId);
      } else {
        const wordDao: CET6WordDao = this.dbHelper.cet6WordDao();
        wordBean = await wordDao.getById(this.wordId);
      }

      if (!wordBean) {
        this.isLoading = false;
        return;
      }

      this.wordData = this.parseWordBean(wordBean);
      this.isLoading = false;
    } catch (error) {
      const err = error as Error;
      this.isLoading = false;
    }
  }

  

  private parseWordBean(wordBean: CET4WordBean | CET6WordBean): Word {
    let translations: Array<Record<string, string>> = [];
    try {
      const transJsonStr: string = wordBean.translations || '[]';
      translations = JSON.parse(transJsonStr) as Array<Record<string, string>>;
    } catch (e) {
    }

    let sentences: Array<SentenceItem> = [];
    try {
      const sentencesJsonStr: string = wordBean.sentences || '[]';
      sentences = JSON.parse(sentencesJsonStr) as Array<SentenceItem>;
    } catch (e) {
    }

    const translationStr = translations
      .map((item: Record<string, string>) => item.translation || item.trans || String(item) || '')
      .join('；');

    const type = translations.length > 0 ? (translations[0].type || '') : '';

    const word = new Word({
      wordId: `word_${wordBean.word}`,
      word: wordBean.word || '',
      us: wordBean.us || '',
      uk: wordBean.uk || '',
      translation: translationStr,
      type: type,
      sentences: sentences,
      bookId: 0,
      difficulty: 1
    });

    return word;
  }

  build() {
    Column({ space: 0 }) {
      Row({ space: 12 }) {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .onClick(() => {
            router.back();
          })

        Text('单词详情')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.Black)
          .flexGrow(1)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .border({ width: { bottom: 1 }, color: '#F0F0F0' })

      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color('#007DFF')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (!this.wordData) {
        Column() {
          Text('未找到单词')
            .fontSize(16)
            .fontColor('#999999')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 24 }) {
            Column({ space: 12 }) {
              Row({ space: 12 }) {
                Text(this.wordData.getWord())
                  .fontSize(32)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.Black)

                if (this.wordData.getPhonetic('us')) {
                  Text(`/${this.wordData.getPhonetic('us')}/`)
                    .fontSize(18)
                    .fontColor('#666666')
                }
              }
              .width('100%')

              if (this.wordData.getType()) {
                Text(this.wordData.getType())
                  .fontSize(14)
                  .fontColor('#007DFF')
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor('#E6F2FF')
                  .borderRadius(4)
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(12)

            if (this.wordData.getTranslation()) {
              Column({ space: 8 }) {
                Text('释义')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Color.Black)

                Text(this.wordData.getTranslation())
                  .fontSize(16)
                  .fontColor('#333333')
                  .lineHeight(24)
              }
              .width('100%')
              .padding(16)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .alignItems(HorizontalAlign.Start)
            }

            if (this.wordData.getSentences().length > 0) {
              Column({ space: 12 }) {
                Text('例句')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Color.Black)

                ForEach(this.wordData.getSentences(), (sentence: Sentence, index: number) => {
                  Column({ space: 8 }) {
                    Text(sentence.getSentence())
                      .fontSize(15)
                      .fontColor('#333333')
                      .lineHeight(22)

                    Text(sentence.getTranslation())
                      .fontSize(14)
                      .fontColor('#666666')
                      .lineHeight(20)
                  }
                  .width('100%')
                  .padding(12)
                  .backgroundColor('#F8F9FA')
                  .borderRadius(8)
                  .alignItems(HorizontalAlign.Start)
                }, (sentence: Sentence, index: number) => `${index}`)
              }
              .width('100%')
              .padding(16)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .alignItems(HorizontalAlign.Start)
            }
          }
          .width('100%')
          .padding(16)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FA')
  }
}
