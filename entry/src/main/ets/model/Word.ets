
import {ImportWordData,WordJSON,SentenceItem,TranslationItem}  from '../interfaces/Word'
import { relationalStore } from '@kit.ArkData';

export class Sentence {
  private sentence: string;
  private translation: string;

  constructor(sentence: string = '', translation: string = '') {
    this.sentence = sentence;
    this.translation = translation;
  }

  

  static fromJSON(json: SentenceItem): Sentence {
    return new Sentence(json.sentence || '', json.translation || '');
  }

  

  toJSON(): SentenceItem {
    return {
      sentence: this.sentence,
      translation: this.translation
    };
  }

  getSentence(): string {
    return this.sentence;
  }

  getTranslation(): string {
    return this.translation;
  }
}



export class Word {
  private wordId: string = '';
  private word: string = '';
  private usPhonetic: string = '';
  private ukPhonetic: string = '';
  private translation: string = '';
  private type: string = '';
  private sentences: Sentence[] = [];
  private bookId: number = 0;
  private difficulty: number = 1;
  

  constructor(data: Partial<WordJSON> = {}) {
    if (data) {
      let sentences:Sentence[];
      if(!data.sentences|| !Array.isArray(data.sentences)){
        sentences=[];
      }else{
        sentences=data.sentences.map((item:SentenceItem)=>Sentence.fromJSON(item));
      }

      this.wordId = data.wordId || this.generateWordId(data.word || '', data.bookId);
      this.word = data.word || '';
      this.usPhonetic = data.us || '';
      this.ukPhonetic = data.uk || '';
      this.translation = data.translation || '';
      this.type = data.type || '';
      this.sentences = sentences;
      this.bookId = data.bookId || 0;
      this.difficulty = data.difficulty || 1;
    }
  }
  

  private generateWordId(word: string,bookId?: number): string {
    const cleanWord = word.toLowerCase().replace(/[^a-z]/g, '');
    if (bookId && bookId > 0) {
      return `${bookId}_${cleanWord}`;
    } else {
      return `word_${cleanWord}`;
    }
  }
  

  generateId(): void {
    this.wordId = this.generateWordId(this.word, this.bookId);
  }
  

  static fromJSON(json: WordJSON): Word {
    try {
      let sentences: SentenceItem[] = [];
      if (json.sentences && Array.isArray(json.sentences)) {
        sentences = json.sentences;
      } else if (typeof json.sentences === 'string') {
        try {
          sentences = JSON.parse(json.sentences);
        } catch (e) {
        }
      }

      let translation = '';
      if (json.translation && typeof json.translation === 'string') {
        translation = json.translation;
      } else if (json.translations && Array.isArray(json.translations)) {
        translation = json.translations
          .map((t: TranslationItem) => t.translation)
          .join('；');
      }

      let type = '';
      if (json.type && typeof json.type === 'string') {
        type = json.type;
      } else if (json.translations && Array.isArray(json.translations) && json.translations.length > 0) {
        type = json.translations[0].type || '';
      }

      return new Word({
        wordId: json.wordId || '',
        word: json.word || '',
        usPhonetic: json.us || json.usPhonetic || '',
        ukPhonetic: json.uk || json.ukPhonetic || '',
        translation: translation,
        type: type,
        sentences: sentences,
        bookId: json.bookId || 0,
        difficulty: json.difficulty || 1
      });
    } catch (error) {
      return new Word();
    }
  }
  

  toJSON(): WordJSON {
    return {
      wordId: this.wordId,
      word: this.word,
      usPhonetic: this.usPhonetic,
      ukPhonetic: this.ukPhonetic,
      translation: this.translation,
      type: this.type,
      sentences: this.sentences.map(s => s.toJSON()),
      bookId: this.bookId,
      difficulty: this.difficulty
    };
  }
  

  toValuesBucket(): relationalStore.ValuesBucket {
    return {
      word_id: this.wordId,
      word: this.word.toLowerCase(),
      us_phonetic: this.usPhonetic,
      uk_phonetic: this.ukPhonetic,
      translation: this.translation,
      type: this.type,
      book_id: this.bookId,
      difficulty: this.difficulty
    };
  }

  

  static fromImportData(data: ImportWordData, bookId: number): Word {
    const word = new Word({
      word: data.word || '',
      us: data.us || '',
      uk: data.uk || '',
      bookId: bookId
    });

    if (data.translations && Array.isArray(data.translations)) {
      const translations = data.translations.map((t: TranslationItem) => t.translation);
      word.setTranslation(translations.join('；'));

      if (data.translations.length > 0 && data.translations[0].type) {
        word.setType(data.translations[0].type);
      }
    }

    if (data.sentences && Array.isArray(data.sentences)) {
      const sentences = data.sentences.map((s: SentenceItem) =>
      new Sentence(s.sentence || '', s.translation || '')
      );
      word.setSentences(sentences);
    }

    word.generateId();

    return word;
  }

  getWordId(): string {
    return this.wordId;
  }

  getWord(): string {
    return this.word;
  }

  getPhonetic(accent: 'us' | 'uk' = 'us'): string {
    return accent === 'us' ? this.usPhonetic : this.ukPhonetic;
  }

  getTranslation(): string {
    return this.translation;
  }

  getType(): string {
    return this.type;
  }

  getSentences(): Sentence[] {
    return this.sentences;
  }

  getExampleSentence(): Sentence | undefined {
    return this.sentences.length > 0 ? this.sentences[0] : undefined;
  }

  getBookId(): number {
    return this.bookId;
  }

  getDifficulty(): number {
    return this.difficulty;
  }

  setWordId(wordId: string): void {
    this.wordId = wordId;
  }

  setWord(word: string): void {
    this.word = word;
  }

  setUsPhonetic(phonetic: string): void {
    this.usPhonetic = phonetic;
  }

  setUkPhonetic(phonetic: string): void {
    this.ukPhonetic = phonetic;
  }

  setTranslation(translation: string): void {
    this.translation = translation;
  }

  setType(type: string): void {
    this.type = type;
  }

  setSentences(sentences: Sentence[]): void {
    this.sentences = sentences;
  }

  setBookId(bookId: number): void {
    this.bookId = bookId;
  }

  setDifficulty(difficulty: number): void {
    this.difficulty = Math.max(1, Math.min(5, difficulty));
  }

  

  addSentence(sentence: Sentence): void {
    this.sentences.push(sentence);
  }

  

  getShortDescription(): string {
    return `${this.word} - ${this.translation.split('；')[0]}`;
  }
}

export default Word;