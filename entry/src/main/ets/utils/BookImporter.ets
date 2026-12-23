import { DatabaseManager, ImportResult } from '../service/DatabaseManager';
import { WordLevel } from '../constants/AppConstants1';
import common from '@ohos.app.ability.common';
import { ImportWordData } from '../interfaces/Word';
import { bufferToString } from './BufferUtil';

const TAG: string = 'BookImporter';



export class BookImporter {
  

  static async importDefaultBooks(context: common.UIAbilityContext): Promise<ImportResult[]> {
    const results: ImportResult[] = [];

    try {
      const dbManager = DatabaseManager.getInstance();

      const bookCount = await dbManager.getBookCount();
      if (bookCount >= 2) {
        return results;
      }


      const cet4Result = await BookImporter.importCET4Book(context);
      results.push(cet4Result);

      const cet6Result = await BookImporter.importCET6Book(context);
      results.push(cet6Result);

      return results;

    } catch (error) {
      return results;
    }
  }

  

  private static async importCET4Book(context: common.UIAbilityContext): Promise<ImportResult> {
    try {
      const dbManager = DatabaseManager.getInstance();

      const wordsData = await BookImporter.loadJsonData('CET4.json', context);

      if (wordsData.length === 0) {
        return {
          success: false,
          message: '四级词书数据为空',
          importedCount: 0,
          totalCount: 0
        };
      }

      return await dbManager.importBookData('四级考纲词汇', WordLevel.CET4, wordsData,'app.media.cover_image_cet4');

    } catch (error) {
      return {
        success: false,
        message: `导入四级词书失败: ${error.message}`,
        importedCount: 0,
        totalCount: 0
      };
    }
  }

  

  private static async importCET6Book(context: common.UIAbilityContext): Promise<ImportResult> {
    try {
      const dbManager = DatabaseManager.getInstance();

      const wordsData = await BookImporter.loadJsonData('CET6.json', context);

      if (wordsData.length === 0) {
        return {
          success: false,
          message: '六级词书数据为空',
          importedCount: 0,
          totalCount: 0
        };
      }

      return await dbManager.importBookData('六级考纲词汇', WordLevel.CET6, wordsData,'app.media.cover_image_cet6');

    } catch (error) {
      return {
        success: false,
        message: `导入六级词书失败: ${error.message}`,
        importedCount: 0,
        totalCount: 0
      };
    }
  }

  

  private static async loadJsonData(filename: string, context: common.UIAbilityContext): Promise<ImportWordData[] > {
    try {
      const resourceManager = context.resourceManager;
      const rawFile = await resourceManager.getRawFileContent(filename);
      return JSON.parse(bufferToString(rawFile)) as ImportWordData[] || [];

    } catch (error) {
      return [];
    }
  }
}

export default BookImporter;