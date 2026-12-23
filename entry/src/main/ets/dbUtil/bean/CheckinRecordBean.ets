import { Entity, Columns, ColumnType } from "@ohos/dataorm"
import { BaseDbItem } from "./BaseDbItem"



@Entity("CheckinRecordTable")
export class CheckinRecordBean extends BaseDbItem {
  @Columns({ columnName: "user_id", types: ColumnType.str })
  userId: string

  @Columns({ columnName: "checkin_date", types: ColumnType.str })
  checkinDate: string

  @Columns({ columnName: "continuous_days", types: ColumnType.num })
  continuousDays: number

  constructor(userId: string = '', checkinDate: string = '', continuousDays: number = 1) {
    super()
    this.userId = userId
    this.checkinDate = checkinDate
    this.continuousDays = continuousDays
  }
}

