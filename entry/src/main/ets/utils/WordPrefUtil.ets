import { preferences } from '@kit.ArkData';
import common from '@ohos.app.ability.common';

const TAG: string = 'WordPrefUtil';



export class WordPrefUtil {
  private static readonly PREFERENCES_NAME: string = 'word_preferences';
  
  private static readonly key_cet4_learned_id_list: string = "key_cet4_learned_id_list";
  private static readonly key_cet4_unlearned_id_list: string = "key_cet4_unlearned_id_list";
  private static readonly key_cet4_err_id_list: string = "key_cet4_err_id_list";
  
  private static readonly key_cet6_learned_id_list: string = "key_cet6_learned_id_list";
  private static readonly key_cet6_unlearned_id_list: string = "key_cet6_unlearned_id_list";
  private static readonly key_cet6_err_id_list: string = "key_cet6_err_id_list";

  

  private static async getPreferences(context: common.UIAbilityContext): Promise<preferences.Preferences | null> {
    try {
      if (!context) {
        return null;
      }
      return await preferences.getPreferences(context, WordPrefUtil.PREFERENCES_NAME);
    } catch (error) {
      return null;
    }
  }


  

  public static async saveCet4LearnedWordIdList(list: Array<number>, context: common.UIAbilityContext): Promise<void> {
    const pref = await WordPrefUtil.getPreferences(context);
    if (!pref) {
      return;
    }
    try {
      await pref.put(WordPrefUtil.key_cet4_learned_id_list, JSON.stringify(list));
      await pref.flush();
    } catch (error) {
    }
  }

  

  public static async getCet4LearnedWordIdList(context: common.UIAbilityContext): Promise<Array<number>> {
    const pref = await WordPrefUtil.getPreferences(context);
    if (!pref) {
      return [];
    }
    try {
      const json = await pref.get(WordPrefUtil.key_cet4_learned_id_list, "[]") as string;
      return JSON.parse(json) as Array<number>;
    } catch (error) {
      return [];
    }
  }


  

  public static async saveCet4UnlearnedWordIdList(list: Array<number>, context: common.UIAbilityContext): Promise<void> {
    const pref = await WordPrefUtil.getPreferences(context);
    if (!pref) {
      return;
    }
    try {
      await pref.put(WordPrefUtil.key_cet4_unlearned_id_list, JSON.stringify(list));
      await pref.flush();
    } catch (error) {
    }
  }

  

  public static async getCet4UnlearnedWordIdList(context: common.UIAbilityContext): Promise<Array<number>> {
    const pref = await WordPrefUtil.getPreferences(context);
    if (!pref) {
      return [];
    }
    try {
      const json = await pref.get(WordPrefUtil.key_cet4_unlearned_id_list, "[]") as string;
      return JSON.parse(json) as Array<number>;
    } catch (error) {
      return [];
    }
  }


  

  public static async saveCet4ErrWordIdList(list: Array<number>, context: common.UIAbilityContext): Promise<void> {
    const pref = await WordPrefUtil.getPreferences(context);
    if (!pref) {
      return;
    }
    try {
      await pref.put(WordPrefUtil.key_cet4_err_id_list, JSON.stringify(list));
      await pref.flush();
    } catch (error) {
    }
  }

  

  public static async getCet4ErrWordIdList(context: common.UIAbilityContext): Promise<Array<number>> {
    const pref = await WordPrefUtil.getPreferences(context);
    if (!pref) {
      return [];
    }
    try {
      const json = await pref.get(WordPrefUtil.key_cet4_err_id_list, "[]") as string;
      return JSON.parse(json) as Array<number>;
    } catch (error) {
      return [];
    }
  }


  

  public static async saveCet6LearnedWordIdList(list: Array<number>, context: common.UIAbilityContext): Promise<void> {
    const pref = await WordPrefUtil.getPreferences(context);
    if (!pref) {
      return;
    }
    try {
      await pref.put(WordPrefUtil.key_cet6_learned_id_list, JSON.stringify(list));
      await pref.flush();
    } catch (error) {
    }
  }

  

  public static async getCet6LearnedWordIdList(context: common.UIAbilityContext): Promise<Array<number>> {
    const pref = await WordPrefUtil.getPreferences(context);
    if (!pref) {
      return [];
    }
    try {
      const json = await pref.get(WordPrefUtil.key_cet6_learned_id_list, "[]") as string;
      return JSON.parse(json) as Array<number>;
    } catch (error) {
      return [];
    }
  }


  

  public static async saveCet6UnlearnedWordIdList(list: Array<number>, context: common.UIAbilityContext): Promise<void> {
    const pref = await WordPrefUtil.getPreferences(context);
    if (!pref) {
      return;
    }
    try {
      await pref.put(WordPrefUtil.key_cet6_unlearned_id_list, JSON.stringify(list));
      await pref.flush();
    } catch (error) {
    }
  }

  

  public static async getCet6UnlearnedWordIdList(context: common.UIAbilityContext): Promise<Array<number>> {
    const pref = await WordPrefUtil.getPreferences(context);
    if (!pref) {
      return [];
    }
    try {
      const json = await pref.get(WordPrefUtil.key_cet6_unlearned_id_list, "[]") as string;
      return JSON.parse(json) as Array<number>;
    } catch (error) {
      return [];
    }
  }


  

  public static async saveCet6ErrWordIdList(list: Array<number>, context: common.UIAbilityContext): Promise<void> {
    const pref = await WordPrefUtil.getPreferences(context);
    if (!pref) {
      return;
    }
    try {
      await pref.put(WordPrefUtil.key_cet6_err_id_list, JSON.stringify(list));
      await pref.flush();
    } catch (error) {
    }
  }

  

  public static async getCet6ErrWordIdList(context: common.UIAbilityContext): Promise<Array<number>> {
    const pref = await WordPrefUtil.getPreferences(context);
    if (!pref) {
      return [];
    }
    try {
      const json = await pref.get(WordPrefUtil.key_cet6_err_id_list, "[]") as string;
      return JSON.parse(json) as Array<number>;
    } catch (error) {
      return [];
    }
  }


  

  public static async saveLearnedWordIdList(list: Array<number>, isCet4: boolean, context: common.UIAbilityContext): Promise<void> {
    if (isCet4) {
      await WordPrefUtil.saveCet4LearnedWordIdList(list, context);
    } else {
      await WordPrefUtil.saveCet6LearnedWordIdList(list, context);
    }
  }

  

  public static async getLearnedWordIdList(isCet4: boolean, context: common.UIAbilityContext): Promise<Array<number>> {
    if (isCet4) {
      return await WordPrefUtil.getCet4LearnedWordIdList(context);
    } else {
      return await WordPrefUtil.getCet6LearnedWordIdList(context);
    }
  }

  

  public static async saveUnlearnedWordIdList(list: Array<number>, isCet4: boolean, context: common.UIAbilityContext): Promise<void> {
    if (isCet4) {
      await WordPrefUtil.saveCet4UnlearnedWordIdList(list, context);
    } else {
      await WordPrefUtil.saveCet6UnlearnedWordIdList(list, context);
    }
  }

  

  public static async getUnlearnedWordIdList(isCet4: boolean, context: common.UIAbilityContext): Promise<Array<number>> {
    if (isCet4) {
      return await WordPrefUtil.getCet4UnlearnedWordIdList(context);
    } else {
      return await WordPrefUtil.getCet6UnlearnedWordIdList(context);
    }
  }

  

  public static async saveErrWordIdList(list: Array<number>, isCet4: boolean, context: common.UIAbilityContext): Promise<void> {
    if (isCet4) {
      await WordPrefUtil.saveCet4ErrWordIdList(list, context);
    } else {
      await WordPrefUtil.saveCet6ErrWordIdList(list, context);
    }
  }

  

  public static async getErrWordIdList(isCet4: boolean, context: common.UIAbilityContext): Promise<Array<number>> {
    if (isCet4) {
      return await WordPrefUtil.getCet4ErrWordIdList(context);
    } else {
      return await WordPrefUtil.getCet6ErrWordIdList(context);
    }
  }
}

