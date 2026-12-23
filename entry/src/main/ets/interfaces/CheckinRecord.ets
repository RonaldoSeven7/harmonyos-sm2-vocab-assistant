


export interface CheckinRecordJSON {
  checkin_id?: number;
  user_id?: string;
  checkin_date?: string | Date;
  continuous_days?: number;

  checkinId?: number;
  userId?: string;
  checkinDate?: string | Date;
  continuousDays?: number;
}



export interface CheckinResult {
  success: boolean;
  message: string;
  continuousDays: number;
  checkinDate?: Date;
}



export interface CheckinStats {
  totalDays: number;
  continuousDays: number;
  lastCheckinDate: Date | null;
  hasCheckedInToday: boolean;
}