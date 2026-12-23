import { common } from '@kit.AbilityKit';
import { DbHelper } from './DbHelper';
import { CET6WordBean } from './bean/CET6WordBean';
import { CET6WordData } from './bean/CET6WordData';
import { bufferToString } from '../utils/BufferUtil';
import { preferences } from '@kit.ArkData';

const TAG: string = 'CET6WordImporter';
const PREF_KEY_CET6_INITIALIZED = 'cet6_data_initialized';



export class CET6WordImporter {
  

  static async importCET6DataIfNeeded(context: common.UIAbilityContext): Promise<void> {
    try {
      
      const isInitialized = await CET6WordImporter.isDataInitialized(context);
      if (isInitialized) {
        
        const dbHelper = DbHelper.instance(context);
        const cet6Dao = dbHelper.cet6WordDao();
        
        const totalCount = await cet6Dao.getCount();
        
        const firstWord = await cet6Dao.getById(1);
        if (firstWord) {
        } else {
        }
        
        const allWords = await cet6Dao.getAll();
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

      
      const wordsData: CET6WordData[] = await CET6WordImporter.loadJsonData(context);
      if (wordsData.length === 0) {
        return;
      }


      const dbHelper = DbHelper.instance(context);
      const cet6Dao = dbHelper.cet6WordDao();

      const batchSize = 500;
      let importedCount = 0;
      
      for (let i = 0; i < wordsData.length; i += batchSize) {
        const batch: CET6WordData[] = wordsData.slice(i, i + batchSize);
        const beans: CET6WordBean[] = batch.map((item: CET6WordData) => {
          return new CET6WordBean(
            item.word || '',
            item.us || '',
            item.uk || '',
            JSON.stringify(item.translations || []),
            JSON.stringify(item.phrases || []),
            JSON.stringify(item.sentences || [])
          );
        });

        await cet6Dao.addBatchData(beans);
        importedCount += batch.length;
      }

      await CET6WordImporter.markDataAsInitialized(context);

      const totalCount = await cet6Dao.getCount();

      const firstWord = await cet6Dao.getById(1);
      if (firstWord) {
      } else {
      }

    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      throw new Error(`导入CET6数据失败: ${errorMessage}`);
    }
  }

  

  private static async isDataInitialized(context: common.UIAbilityContext): Promise<boolean> {
    try {
      const pref = await preferences.getPreferences(context, 'app_preferences');
      const value = await pref.get(PREF_KEY_CET6_INITIALIZED, false);
      return value === true;
    } catch (error) {
      return false;
    }
  }

  

  private static async markDataAsInitialized(context: common.UIAbilityContext): Promise<void> {
    try {
      const pref = await preferences.getPreferences(context, 'app_preferences');
      await pref.put(PREF_KEY_CET6_INITIALIZED, true);
      await pref.flush();
    } catch (error) {
    }
  }

  

  private static async loadJsonData(context: common.UIAbilityContext): Promise<CET6WordData[]> {
    try {
      const resourceManager = context.resourceManager;
      const rawFile = await resourceManager.getRawFileContent('CET6.json');
      const jsonString = bufferToString(rawFile);
      const data = JSON.parse(jsonString) as CET6WordData[];
      return data || [];
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      return [];
    }
  }
}

