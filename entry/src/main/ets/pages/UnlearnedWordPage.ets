import router from '@ohos.router';
import prompt from '@ohos.promptAction';
import { PersistenceV2 } from '@kit.ArkUI';
import { AppConstants } from '../constants/AppConstants';
import { DbHelper } from '../dbUtil/DbHelper';
import { WordPrefUtil } from '../utils/WordPrefUtil';
import { CET4WordDao } from '../dbUtil/dao/CET4WordDao';
import { CET6WordDao } from '../dbUtil/dao/CET6WordDao';
import { CET4WordBean } from '../dbUtil/bean/CET4WordBean';
import { CET6WordBean } from '../dbUtil/bean/CET6WordBean';
import common from '@ohos.app.ability.common';

const TAG: string = 'UnlearnedWordPage';

interface WordItem {
  id: number;
  word: string;
  phonetic: string;
  translations: string;
}

@Entry
@ComponentV2
export struct UnlearnedWordPage {
  @Local storageData: AppConstants = PersistenceV2.connect(AppConstants, () => new AppConstants())!
  @Local wordList: WordItem[] = [];
  @Local loading: boolean = false;
  @Local searchKeyword: string = '';

  private dbHelper: DbHelper | null = null;

  async aboutToAppear() {
    await this.loadWords();
  }

  async loadWords() {
    try {
      this.loading = true;
      
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      if (!context) {
        this.loading = false;
        return;
      }

      this.dbHelper = DbHelper.instance(context);
      await this.dbHelper.init();

      const isCet4 = this.storageData.isCet4;
      
      let allWords: (CET4WordBean | CET6WordBean)[] = [];
      if (isCet4) {
        const wordDao: CET4WordDao = this.dbHelper.cet4WordDao();
        allWords = await wordDao.getAll();
      } else {
        const wordDao: CET6WordDao = this.dbHelper.cet6WordDao();
        allWords = await wordDao.getAll();
      }

      const learnedWordIds = await WordPrefUtil.getLearnedWordIdList(isCet4, context);
      const learnedSet = new Set(learnedWordIds);

      const unlearnedWords = allWords.filter(word => !learnedSet.has(word.id || 0));

      this.wordList = unlearnedWords.map((word): WordItem => {
        let translations: string[] = [];
        try {
          const transJsonStr: string = word.translations || '[]';
          
          const transJsonArray = JSON.parse(transJsonStr) as Array<Record<string, string>>;
          
          if (Array.isArray(transJsonArray)) {
            translations = transJsonArray.map((item: Record<string, string>): string => {
              const translation: string = item.translation || item.trans || String(item) || '';
              return translation;
            });
          } else {
            translations = [word.translations || ''];
          }
        } catch (e) {
          const error = e as Error;
          translations = [word.translations || ''];
        }

        const wordItem: WordItem = {
          id: word.id || 0,
          word: word.word || '',
          phonetic: word.us || word.uk || '',
          translations: translations.join('; ')
        };
        return wordItem;
      });

      this.loading = false;
    } catch (error) {
      const err = error as Error;
      this.loading = false;
      prompt.showToast({
        message: '加载未学单词列表失败',
        duration: 2000
      });
    }
  }

  get filteredWordList(): WordItem[] {
    if (!this.searchKeyword) {
      return this.wordList;
    }
    const keyword = this.searchKeyword.toLowerCase();
    return this.wordList.filter(item => 
      item.word.toLowerCase().includes(keyword) ||
      item.translations.toLowerCase().includes(keyword)
    );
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

        Text('生词本')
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

      Row({ space: 8 }) {
        TextInput({ placeholder: '搜索单词或释义' })
          .width('100%')
          .height(40)
          .backgroundColor('#F5F5F5')
          .borderRadius(20)
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.searchKeyword = value;
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .backgroundColor(Color.White)

      Row({ space: 8 }) {
        Text(`共 ${this.wordList.length} 个未学单词`)
          .fontSize(14)
          .fontColor('#666666')
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 8 })
      .backgroundColor(Color.White)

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
      } else if (this.filteredWordList.length === 0) {
        Column() {
          Text('暂无未学单词')
            .fontSize(16)
            .fontColor('#999999')
            .margin({ top: 20 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 8 }) {
          ForEach(this.filteredWordList, (item: WordItem, index: number) => {
            ListItem() {
              Row({ space: 12 }) {
                Column({ space: 4 }) {
                  Row({ space: 8 }) {
                    Text(item.word)
                      .fontSize(18)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(Color.Black)

                    if (item.phonetic) {
                      Text(`[${item.phonetic}]`)
                        .fontSize(14)
                        .fontColor('#999999')
                    }
                  }

                  if (item.translations) {
                    Text(String(item.translations || ''))
                      .fontSize(14)
                      .fontColor('#666666')
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ top: 4 })
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .flexGrow(1)
              }
              .width('100%')
              .padding(16)
              .backgroundColor(Color.White)
              .borderRadius(8)
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/WordDetailPage',
                  params: {
                    wordId: item.id,
                    isCet4: this.storageData.isCet4
                  }
                });
              })
            }
          }, (item: WordItem) => item.id.toString())
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 8, bottom: 16 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FA')
  }
}

