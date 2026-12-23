import { BaseDao } from '@ohos/dataorm'
import { CET4WordBean } from '../bean/CET4WordBean'

const TAG: string = 'CET4WordDao';



export class CET4WordDao {
  private dao: BaseDao<CET4WordBean, number>

  constructor(dao: BaseDao<CET4WordBean, number>) {
    this.dao = dao
  }

  async addData(data: CET4WordBean): Promise<void> {
    if (this.dao) {
      await this.dao.insert(data)
    } else {
    }
  }

  async addBatchData(dataList: Array<CET4WordBean>): Promise<void> {
    if (this.dao && dataList.length > 0) {
      await this.dao.insertInTxArrAsync(...dataList)
    } else {
    }
  }

  upData(data: CET4WordBean) {
    if (this.dao) {
      this.dao.updateSync(data)
    } else {
    }
  }

  delete(data: CET4WordBean) {
    if (this.dao) {
      this.dao.deleteSync(data)
    } else {
    }
  }

  async deleteById(id: number): Promise<void> {
    if (this.dao) {
      await this.dao.deleteByKey(id)
    } else {
    }
  }

  async getAll(): Promise<Array<CET4WordBean>> {
    const result = await this.dao.loadAll()
    return result
  }

  async getById(id: number): Promise<CET4WordBean | null> {
    if (this.dao) {
      const result = await this.dao.load(id)
      return result
    } else {
      return null
    }
  }

  async getByWord(word: string): Promise<CET4WordBean | null> {
    const all = await this.getAll()
    const found = all.find(item => item.word === word)
    return found || null
  }

  async searchByWord(keyword: string): Promise<Array<CET4WordBean>> {
    const all = await this.getAll()
    const result = all.filter(item => item.word.toLowerCase().includes(keyword.toLowerCase()))
    return result
  }

  async getCount(): Promise<number> {
    const all = await this.getAll()
    const count = all.length
    return count
  }
}

