




export interface TranslationItem {
  translation: string;
  type: string;
}



export interface PhraseItem {
  phrase: string;
  translation: string;
}



export interface SentenceItem {
  sentence: string;
  translation: string;
}



export interface CET6WordData {
  word: string;
  us: string;
  uk: string;
  translations: TranslationItem[];
  phrases: PhraseItem[];
  sentences: SentenceItem[];
}

