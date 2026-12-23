import { common } from '@kit.AbilityKit';
import { DbHelper } from './DbHelper';
import { CET4WordBean } from './bean/CET4WordBean';
import { CET4WordData } from './bean/CET4WordData';
import { bufferToString } from '../utils/BufferUtil';
import { preferences } from '@kit.ArkData';

const TAG: string = 'CET4WordImporter';
const PREF_KEY_CET4_INITIALIZED = 'cet4_data_initialized';



export class CET4WordImporter {
  

  static async importCET4DataIfNeeded(context: common.UIAbilityContext): Promise<void> {
    try {
      
      const isInitialized = await CET4WordImporter.isDataInitialized(context);
      if (isInitialized) {
        
        const dbHelper = DbHelper.instance(context);
        const cet4Dao = dbHelper.cet4WordDao();
        
        const totalCount = await cet4Dao.getCount();
        
        const firstWord = await cet4Dao.getById(1);
        if (firstWord) {
        } else {
        }
        
        const allWords = await cet4Dao.getAll();
        if (allWords.length > 0) {
          const randomIndices: number[] = [];
          const sampleSize = Math.min(3, allWords.length);
          for (let i = 0; i < sampleSize; i++) {
            const randomIndex = Math.floor(Math.random() * allWords.length);
            randomIndices.push(randomIndex);
          }
          
          for (let i = 0; i < randomIndices.length; i++) {
            const word = allWords[randomIndices[i]];
          }
        }
        
        return;
      }

      
      const wordsData: CET4WordData[] = await CET4WordImporter.loadJsonData(context);
      if (wordsData.length === 0) {
        return;
      }


      const dbHelper = DbHelper.instance(context);
      const cet4Dao = dbHelper.cet4WordDao();

      const batchSize = 500;
      let importedCount = 0;
      
      for (let i = 0; i < wordsData.length; i += batchSize) {
        const batch: CET4WordData[] = wordsData.slice(i, i + batchSize);
        const beans: CET4WordBean[] = batch.map((item: CET4WordData) => {
          return new CET4WordBean(
            item.word || '',
            item.us || '',
            item.uk || '',
            JSON.stringify(item.translations || []),
            JSON.stringify(item.phrases || []),
            JSON.stringify(item.sentences || [])
          );
        });

        await cet4Dao.addBatchData(beans);
        importedCount += batch.length;
      }

      await CET4WordImporter.markDataAsInitialized(context);

      const totalCount = await cet4Dao.getCount();

      const firstWord = await cet4Dao.getById(1);
      if (firstWord) {
      } else {
      }

    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      throw new Error(`导入CET4数据失败: ${errorMessage}`);
    }
  }

  

  private static async isDataInitialized(context: common.UIAbilityContext): Promise<boolean> {
    try {
      const pref = await preferences.getPreferences(context, 'app_preferences');
      const value = await pref.get(PREF_KEY_CET4_INITIALIZED, false);
      return value === true;
    } catch (error) {
      return false;
    }
  }

  

  private static async markDataAsInitialized(context: common.UIAbilityContext): Promise<void> {
    try {
      const pref = await preferences.getPreferences(context, 'app_preferences');
      await pref.put(PREF_KEY_CET4_INITIALIZED, true);
      await pref.flush();
    } catch (error) {
    }
  }

  

  private static async loadJsonData(context: common.UIAbilityContext): Promise<CET4WordData[]> {
    try {
      const resourceManager = context.resourceManager;
      const rawFile = await resourceManager.getRawFileContent('CET4.json');
      const jsonString = bufferToString(rawFile);
      const data = JSON.parse(jsonString) as CET4WordData[];
      return data || [];
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      return [];
    }
  }
}

