import { BaseDao } from '@ohos/dataorm'
import { LearningCalendarBean } from '../bean/LearningCalendarBean'
import DateUtils from '../../utils/DateUtils'

const TAG: string = 'LearningCalendarDao';



export interface MonthInfo {
  year: number;
  month: number;
}



export class LearningCalendarDao {
  private dao: BaseDao<LearningCalendarBean, number>

  constructor(dao: BaseDao<LearningCalendarBean, number>) {
    this.dao = dao
  }

  async addData(data: LearningCalendarBean): Promise<void> {
    if (this.dao) {
      await this.dao.insert(data)
    } else {
    }
  }

  async upData(data: LearningCalendarBean): Promise<void> {
    if (this.dao) {
      await this.dao.update(data)
    } else {
    }
  }

  async delete(data: LearningCalendarBean): Promise<void> {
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

  async getAll(): Promise<Array<LearningCalendarBean>> {
    const result = await this.dao.loadAll()
    return result
  }

  async getById(id: number): Promise<LearningCalendarBean | null> {
    if (this.dao) {
      const result = await this.dao.load(id)
      return result
    } else {
      return null
    }
  }

  async getByUserIdAndDate(userId: string, date: string): Promise<LearningCalendarBean | null> {
    const all = await this.getAll()
    const found = all.find(item => item.userId === userId && item.learningDate === date)
    return found || null
  }

  async getByUserId(userId: string): Promise<Array<LearningCalendarBean>> {
    const all = await this.getAll()
    const result = all.filter(item => item.userId === userId)
      .sort((a, b) => b.learningDate.localeCompare(a.learningDate))
    return result
  }

  async incrementWordCount(userId: string): Promise<void> {
    try {
      const today = DateUtils.formatDate(new Date(), 'yyyy-MM-dd')
      const todayRecord = await this.getByUserIdAndDate(userId, today)
      
      if (todayRecord) {
        todayRecord.wordCount = todayRecord.wordCount + 1
        await this.upData(todayRecord)
      } else {
        const newRecord = new LearningCalendarBean(userId, today, 1)
        await this.addData(newRecord)
      }
    } catch (error) {
      const err = error as Error
    }
  }

  async getRecentDays(userId: string, days: number): Promise<Map<string, number>> {
    const result = new Map<string, number>()
    
    const dates: string[] = []
    for (let i = days - 1; i >= 0; i--) {
      const date = new Date()
      date.setDate(date.getDate() - i)
      dates.push(DateUtils.formatDate(date, 'yyyy-MM-dd'))
    }
    
    const userRecords = await this.getByUserId(userId)
    
    for (const date of dates) {
      result.set(date, 0)
    }
    
    for (const record of userRecords) {
      if (result.has(record.learningDate)) {
        result.set(record.learningDate, record.wordCount)
      }
    }
    
    return result
  }

  async getContinuousLearningDays(userId: string): Promise<number> {
    const userRecords = await this.getByUserId(userId)
    
    if (userRecords.length === 0) {
      return 0
    }

    const sortedRecords = userRecords.sort((a, b) => b.learningDate.localeCompare(a.learningDate))
    
    let continuousDays = 0
    const today = DateUtils.formatDate(new Date(), 'yyyy-MM-dd')
    const todayDate = new Date()
    
    const todayRecord = sortedRecords.find(r => r.learningDate === today)
    if (!todayRecord || todayRecord.wordCount === 0) {
      const yesterday = new Date(todayDate)
      yesterday.setDate(yesterday.getDate() - 1)
      const yesterdayStr = DateUtils.formatDate(yesterday, 'yyyy-MM-dd')
      const yesterdayRecord = sortedRecords.find(r => r.learningDate === yesterdayStr)
      if (!yesterdayRecord || yesterdayRecord.wordCount === 0) {
        return 0
      }
      continuousDays = 1
      let checkDate = yesterday
      
      for (let i = 1; i < sortedRecords.length; i++) {
        checkDate.setDate(checkDate.getDate() - 1)
        const checkDateStr = DateUtils.formatDate(checkDate, 'yyyy-MM-dd')
        const record = sortedRecords.find(r => r.learningDate === checkDateStr)
        if (record && record.wordCount > 0) {
          continuousDays++
        } else {
          break
        }
      }
    } else {
      continuousDays = 1
      let checkDate = new Date(todayDate)
      
      for (let i = 1; i < sortedRecords.length; i++) {
        checkDate.setDate(checkDate.getDate() - 1)
        const checkDateStr = DateUtils.formatDate(checkDate, 'yyyy-MM-dd')
        const record = sortedRecords.find(r => r.learningDate === checkDateStr)
        if (record && record.wordCount > 0) {
          continuousDays++
        } else {
          break
        }
      }
    }
    
    return continuousDays
  }

  async hasLearnedToday(userId: string): Promise<boolean> {
    const today = DateUtils.formatDate(new Date(), 'yyyy-MM-dd')
    const todayRecord = await this.getByUserIdAndDate(userId, today)
    return todayRecord !== null && todayRecord.wordCount > 0
  }

  

  async getMonthsWithLearningRecords(): Promise<Array<MonthInfo>> {
    const allRecords = await this.getAll()
    
    const monthSet = new Set<string>()
    
    for (const record of allRecords) {
      if (record.learningDate && record.wordCount > 0) {
        const parts = record.learningDate.split('-')
        if (parts.length === 3) {
          const year = parseInt(parts[0])
          const month = parseInt(parts[1])
          if (!isNaN(year) && !isNaN(month) && month >= 1 && month <= 12) {
            const monthIndex = month - 1
            const monthKey = `${year}-${monthIndex}`
            monthSet.add(monthKey)
          } else {
          }
        } else {
        }
      }
    }
    
    
    const months: Array<MonthInfo> = []
    for (const monthKey of monthSet) {
      const parts = monthKey.split('-')
      const yearStr = parts[0]
      const monthStr = parts[1]
      const monthInfo: MonthInfo = {
        year: parseInt(yearStr),
        month: parseInt(monthStr)
      }
      months.push(monthInfo)
    }
    
    months.sort((a, b) => {
      if (a.year !== b.year) {
        return a.year - b.year
      }
      return a.month - b.month
    })
    
    return months
  }

  

  async getLearningDatesByMonth(year: number, month: number): Promise<Array<string>> {
    const allRecords = await this.getAll()
    
    const monthPrefix = `${year}-${month.toString().padStart(2, '0')}`
    
    const dates: Array<string> = []
    for (const record of allRecords) {
      if (record.learningDate && record.learningDate.startsWith(monthPrefix) && record.wordCount > 0) {
        dates.push(record.learningDate)
      }
    }
    
    const uniqueDates = Array.from(new Set(dates)).sort()
    
    return uniqueDates
  }
}

