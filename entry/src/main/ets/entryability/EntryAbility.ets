import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import  DatabaseManager  from '../service/DatabaseManager';
import BookImporter from '../utils/BookImporter';

export default class EntryAbility extends UIAbility {
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    try {
      const dbManager = DatabaseManager.getInstance();
      const dbInitialized = await dbManager.initialize(this.context);

      if(dbInitialized){
        await BookImporter.importDefaultBooks(this.context);
        await dbManager.initializeAppData(this.context);
      }
    } catch (error) {
    }
  }

  onDestroy(): void {
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/login', (err) => {
      if (err.code) {
        return;
      }
    });
  }

  onWindowStageDestroy(): void {
  }

  onForeground(): void {
  }

  onBackground(): void {
  }
}