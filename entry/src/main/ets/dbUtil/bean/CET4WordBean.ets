import { Entity, Columns, ColumnType } from "@ohos/dataorm"
import { BaseDbItem } from "./BaseDbItem"



@Entity("CET4WordTable")
export class CET4WordBean extends BaseDbItem {
  @Columns({ columnName: "word", types: ColumnType.str })
  word: string

  @Columns({ columnName: "us", types: ColumnType.str })
  us: string

  @Columns({ columnName: "uk", types: ColumnType.str })
  uk: string

  @Columns({ columnName: "translations", types: ColumnType.str })
  translations: string

  @Columns({ columnName: "phrases", types: ColumnType.str })
  phrases: string

  @Columns({ columnName: "sentences", types: ColumnType.str })
  sentences: string

  constructor(word: string, us: string, uk: string, translations: string, phrases: string, sentences: string) {
    super()
    this.word = word
    this.us = us
    this.uk = uk
    this.translations = translations
    this.phrases = phrases
    this.sentences = sentences
  }
}

