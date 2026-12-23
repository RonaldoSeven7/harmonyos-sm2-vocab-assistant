

export interface ImportWordData {
  word: string;
  us: string;
  uk: string;
  translations: TranslationItem[];
  sentences: SentenceItem[];
}
export interface WordJSON {
  wordId?: string;
  word: string;
  usPhonetic?: string;
  ukPhonetic?: string;
  translation?: string;
  type?: string;
  sentences: SentenceItem[];
  bookId?: number;
  difficulty: number ;
  word_id?: string;
  book_id?: number;
  us?: string;
  uk?: string;
  translations?: TranslationItem[];
}
export interface SentenceItem  {
  sentence: string;
  translation: string;
}
export interface TranslationItem {
  translation: string;
  type: string;
}
