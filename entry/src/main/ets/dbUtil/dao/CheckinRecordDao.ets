import { BaseDao } from '@ohos/dataorm'
import { CheckinRecordBean } from '../bean/CheckinRecordBean'
import DateUtils from '../../utils/DateUtils'

const TAG: string = 'CheckinRecordDao';



export interface CheckinResult {
  success: boolean;
  continuousDays: number;
  message: string;
}



export interface CheckinStats {
  totalDays: number;
  continuousDays: number;
  hasCheckedInToday: boolean;
}



export class CheckinRecordDao {
  private dao: BaseDao<CheckinRecordBean, number>

  constructor(dao: BaseDao<CheckinRecordBean, number>) {
    this.dao = dao
  }

  async addData(data: CheckinRecordBean): Promise<void> {
    if (this.dao) {
      await this.dao.insert(data)
    } else {
    }
  }

  async upData(data: CheckinRecordBean): Promise<void> {
    if (this.dao) {
      await this.dao.update(data)
    } else {
    }
  }

  async delete(data: CheckinRecordBean): Promise<void> {
    if (this.dao) {
      await this.dao.delete(data)
    } else {
    }
  }

  async deleteById(id: number): Promise<void> {
    if (this.dao) {
      await this.dao.deleteByKey(id)
    } else {
    }
  }

  async getAll(): Promise<Array<CheckinRecordBean>> {
    const result = await this.dao.loadAll()
    return result
  }

  async getById(id: number): Promise<CheckinRecordBean | null> {
    if (this.dao) {
      const result = await this.dao.load(id)
      return result
    } else {
      return null
    }
  }

  async getByUserIdAndDate(userId: string, date: string): Promise<CheckinRecordBean | null> {
    const all = await this.getAll()
    const found = all.find(item => item.userId === userId && item.checkinDate === date)
    return found || null
  }

  async getByUserId(userId: string): Promise<Array<CheckinRecordBean>> {
    const all = await this.getAll()
    const result = all.filter(item => item.userId === userId)
      .sort((a, b) => b.checkinDate.localeCompare(a.checkinDate))
    return result
  }

  async getLastCheckinByUserId(userId: string): Promise<CheckinRecordBean | null> {
    const userCheckins = await this.getByUserId(userId)
    const lastCheckin = userCheckins.length > 0 ? userCheckins[0] : null
    return lastCheckin
  }

  async getTotalCheckinDaysByUserId(userId: string): Promise<number> {
    const userCheckins = await this.getByUserId(userId)
    const count = userCheckins.length
    return count
  }

  async hasCheckedInToday(userId: string): Promise<boolean> {
    const today = DateUtils.formatDate(new Date(), 'yyyy-MM-dd')
    const todayCheckin = await this.getByUserIdAndDate(userId, today)
    return todayCheckin !== null
  }

  async checkin(userId: string): Promise<CheckinResult> {
    try {
      const today = DateUtils.formatDate(new Date(), 'yyyy-MM-dd')
      
      const todayCheckin = await this.getByUserIdAndDate(userId, today)
      if (todayCheckin) {
        return {
          success: false,
          continuousDays: todayCheckin.continuousDays,
          message: '今天已经签到过了'
        }
      }

      const lastCheckin = await this.getLastCheckinByUserId(userId)
      let continuousDays = 1

      if (lastCheckin) {
        const lastDate = new Date(lastCheckin.checkinDate)
        const yesterday = new Date()
        yesterday.setDate(yesterday.getDate() - 1)
        
        if (DateUtils.isSameDay(lastDate, yesterday)) {
          continuousDays = lastCheckin.continuousDays + 1
        } else if (DateUtils.isSameDay(lastDate, new Date())) {
          return {
            success: false,
            continuousDays: lastCheckin.continuousDays,
            message: '今天已经签到过了'
          }
        } else {
          continuousDays = 1
        }
      }

      const checkinRecord = new CheckinRecordBean(userId, today, continuousDays)
      await this.addData(checkinRecord)

      return {
        success: true,
        continuousDays: continuousDays,
        message: '签到成功'
      }
    } catch (error) {
      return {
        success: false,
        continuousDays: 0,
        message: `签到失败: ${error.message}`
      }
    }
  }

  async getCheckinStats(userId: string): Promise<CheckinStats> {
    const totalDays = await this.getTotalCheckinDaysByUserId(userId)
    const hasCheckedInToday = await this.hasCheckedInToday(userId)
    
    let continuousDays = 0
    const lastCheckin = await this.getLastCheckinByUserId(userId)
    if (lastCheckin) {
      const lastDate = new Date(lastCheckin.checkinDate)
      const today = new Date()
      const yesterday = new Date()
      yesterday.setDate(yesterday.getDate() - 1)
      
      if (DateUtils.isSameDay(lastDate, today) || DateUtils.isSameDay(lastDate, yesterday)) {
        continuousDays = lastCheckin.continuousDays
      }
    }

    return {
      totalDays: totalDays,
      continuousDays: continuousDays,
      hasCheckedInToday: hasCheckedInToday
    }
  }
}

