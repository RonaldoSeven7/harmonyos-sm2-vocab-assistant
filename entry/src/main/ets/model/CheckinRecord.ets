import { DateUtils } from '../utils/DateUtils';
import {CheckinRecordJSON} from '../interfaces/CheckinRecord';
import { relationalStore } from '@kit.ArkData';



export class CheckinRecord {
  private checkinId: number = 0;
  private userId: string = '';
  private checkinDate: Date = new Date();
  private continuousDays: number = 1;

  constructor(data: Partial<CheckinRecordJSON> = {}) {
    if (data) {
      this.checkinId = data.checkinId || 0;
      this.userId = data.userId || '';
      this.checkinDate = data.checkinDate ? new Date(data.checkinDate) : new Date();
      this.continuousDays = data.continuousDays || 1;
    }
  }
  

  getCheckinDateString(): string {
    return DateUtils.formatDate(this.checkinDate, 'yyyy-MM-dd');
  }
  

  isToday(): boolean {
    const today = new Date();
    return DateUtils.isSameDay(this.checkinDate, today);
  }
  

  isYesterday(): boolean {
    const yesterday = new Date();
    yesterday.setDate(yesterday.getDate() - 1);
    return DateUtils.isSameDay(this.checkinDate, yesterday);
  }
  

  static fromJSON(json: CheckinRecordJSON): CheckinRecord {
    return new CheckinRecord({
      checkinId: json.checkin_id || json.checkinId || 0,
      userId: json.user_id || json.userId || '',
      checkinDate: json.checkin_date ? new Date(json.checkin_date) : new Date(),
      continuousDays: json.continuous_days || json.continuousDays || 1
    });
  }
  

  static createToday(userId: string, continuousDays: number = 1): CheckinRecord {
    return new CheckinRecord({
      userId: userId,
      checkinDate: new Date(),
      continuousDays: continuousDays
    });
  }
  

  toJSON(): CheckinRecordJSON {
    return {
      checkinId: this.checkinId,
      userId: this.userId,
      checkinDate: DateUtils.formatDate(this.checkinDate, 'yyyy-MM-dd'),
      continuousDays: this.continuousDays
    };
  }
  

  toValuesBucket(): relationalStore.ValuesBucket {
    return {
      user_id: this.userId,
      checkin_date: DateUtils.formatDate(this.checkinDate, 'yyyy-MM-dd'),
      continuous_days: this.continuousDays
    };
  }

  getCheckinId(): number {
    return this.checkinId;
  }

  getUserId(): string {
    return this.userId;
  }

  getCheckinDate(): Date {
    return this.checkinDate;
  }

  getContinuousDays(): number {
    return this.continuousDays;
  }

  setCheckinId(checkinId: number): void {
    this.checkinId = checkinId;
  }

  setUserId(userId: string): void {
    this.userId = userId;
  }

  setCheckinDate(checkinDate: Date): void {
    this.checkinDate = checkinDate;
  }

  setContinuousDays(continuousDays: number): void {
    this.continuousDays = continuousDays;
  }


}

export default CheckinRecord;