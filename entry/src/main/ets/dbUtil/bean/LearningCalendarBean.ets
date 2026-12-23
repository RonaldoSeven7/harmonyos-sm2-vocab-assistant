import { Entity, Columns, ColumnType } from "@ohos/dataorm"
import { BaseDbItem } from "./BaseDbItem"



@Entity("LearningCalendarTable")
export class LearningCalendarBean extends BaseDbItem {
  @Columns({ columnName: "user_id", types: ColumnType.str })
  userId: string

  @Columns({ columnName: "learning_date", types: ColumnType.str })
  learningDate: string

  @Columns({ columnName: "word_count", types: ColumnType.num })
  wordCount: number

  constructor(userId: string = '', learningDate: string = '', wordCount: number = 0) {
    super()
    this.userId = userId
    this.learningDate = learningDate
    this.wordCount = wordCount
  }
}

