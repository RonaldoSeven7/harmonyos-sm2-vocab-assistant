import { DaoSession, OpenHelper, Database, DaoMaster, GlobalContext }
  from "@ohos/dataorm"
import { CET4WordBean } from "./bean/CET4WordBean"
import { CET4WordDao } from "./dao/CET4WordDao"
import { CET6WordBean } from "./bean/CET6WordBean"
import { CET6WordDao } from "./dao/CET6WordDao"
import { CheckinRecordBean } from "./bean/CheckinRecordBean"
import { CheckinRecordDao } from "./dao/CheckinRecordDao"
import { LearningCalendarBean } from "./bean/LearningCalendarBean"
import { LearningCalendarDao } from "./dao/LearningCalendarDao"
import { common } from "@kit.AbilityKit"

const TAG: string = 'DbHelper';



export class DbHelper extends OpenHelper {
  private static sInstance: DbHelper
  private daoSession?: DaoSession
  private _cet4WordDao?: CET4WordDao
  private _cet6WordDao?: CET6WordDao
  private _checkinRecordDao?: CheckinRecordDao
  private _learningCalendarDao?: LearningCalendarDao

  onUpgradeDatabase(db: Database, oldVersion: number, newVersion: number): Promise<void> {
    return new Promise<void>((resolve) => {
      resolve()
    })
  }

  onDowngradeDatabase(db: Database, oldVersion: number, newVersion: number): Promise<void> {
    return new Promise<void>((resolve) => {
      resolve()
    })
  }

  private constructor(context: common.UIAbilityContext) {
    super(context, "db_flc_novel", "db_flc_novel")
  }

  static instance(context: common.UIAbilityContext): DbHelper {
    if (!DbHelper.sInstance) {
      DbHelper.sInstance = new DbHelper(context)
    } else {
    }
    return DbHelper.sInstance
  }

  async init() {
    await this.setVersionAsync(1)
    this.setEntities(CET4WordBean, CET6WordBean, CheckinRecordBean, LearningCalendarBean)

    const db = await this.getWritableDb()
    this.daoSession = new DaoMaster(db).newSession()

    if (!this.daoSession) {
    } else {
    }

    if (this.daoSession) {
      GlobalContext.getContext().setValue("daoSession", this.daoSession)
    }
  }


  cet4WordDao(): CET4WordDao {
    if (!this._cet4WordDao) {
      if (this.daoSession) {
        this._cet4WordDao = new CET4WordDao(this.daoSession.getBaseDao(CET4WordBean)!)
      } else {
      }
    }
    return this._cet4WordDao!
  }

  cet6WordDao(): CET6WordDao {
    if (!this._cet6WordDao) {
      if (this.daoSession) {
        this._cet6WordDao = new CET6WordDao(this.daoSession.getBaseDao(CET6WordBean)!)
      } else {
      }
    }
    return this._cet6WordDao!
  }

  checkinRecordDao(): CheckinRecordDao {
    if (!this._checkinRecordDao) {
      if (this.daoSession) {
        this._checkinRecordDao = new CheckinRecordDao(this.daoSession.getBaseDao(CheckinRecordBean)!)
      } else {
      }
    }
    return this._checkinRecordDao!
  }

  learningCalendarDao(): LearningCalendarDao {
    if (!this._learningCalendarDao) {
      if (this.daoSession) {
        this._learningCalendarDao = new LearningCalendarDao(this.daoSession.getBaseDao(LearningCalendarBean)!)
      } else {
      }
    }
    return this._learningCalendarDao!
  }
}

