import { WordLevel } from '../constants/AppConstants1';
import {BookJSON} from '../interfaces/Book'
import { relationalStore } from '@kit.ArkData';



export class Book {
  private bookId: number = 0;
  private bookName: string = '';
  private level: WordLevel = WordLevel.CET4;
  private totalWords: number = 0;
  private coverImage: string = '';
  private description: string = '';
  private createdTime: Date = new Date();
  private progress: number = 0;
  private isCurrent: boolean = false;
  constructor(data?: Partial<BookJSON> ) {
    if (data) {
      this.bookId = data.bookId ?? data.book_id ?? 0;
      this.bookName = data.bookName ?? data.book_name ?? '';
      this.level = data.level ?? WordLevel.CET4;
      this.totalWords = data.totalWords ?? data.total_words ?? 0;
      this.coverImage = data.coverImage ?? data.cover_image ?? '';
      this.description = data.description ?? '';
      this.createdTime = data.createdTime ? new Date(data.createdTime) : new Date();
      this.progress = data.progress ?? 0;
      this.isCurrent = data.isCurrent ?? data.is_current ?? false;
    }
  }
  

  static fromJSON(json: BookJSON): Book {
    return new Book({
      bookId: json.book_id || json.bookId || 0,
      bookName: json.book_name || json.bookName || '',
      level: json.level || WordLevel.CET4,
      totalWords: json.total_words || json.totalWords || 0,
      coverImage: json.cover_image || json.coverImage || '',
      description: json.description || '',
      createdTime: json.created_time ? new Date(json.created_time) : new Date(),
      progress: json.progress || 0,
      isCurrent: json.is_current || json.isCurrent || false
    });
  }
  

  toJSON(): BookJSON  {
    return {
      bookId: this.bookId,
      bookName: this.bookName,
      level: this.level,
      totalWords: this.totalWords,
      coverImage: this.coverImage,
      description: this.description,
      createdTime: this.createdTime.toISOString(),
      progress: this.progress,
      isCurrent: this.isCurrent
    };
  }
  

  toValuesBucket(): relationalStore.ValuesBucket {
    return {
      book_name: this.bookName,
      level: this.level,
      total_words: this.totalWords,
      cover_image: this.coverImage,
      description: this.description,
      created_time: this.createdTime.toISOString()
    };
  }
  

  getLearnedWords(): number {
    return Math.round(this.totalWords * this.progress);
  }
  

  updateProgress(learnedWords: number): void {
    if (this.totalWords > 0) {
      this.progress = learnedWords / this.totalWords;
    }
  }
  

  getProgressPercentage(): number {
    return Math.round(this.progress * 100);
  }
  

  getRemainingWords(): number {
    return this.totalWords - this.getLearnedWords();
  }
  getBookId(): number {
    return this.bookId;
  }

  getBookName(): string {
    return this.bookName;
  }

  getLevel(): WordLevel {
    return this.level;
  }

  getTotalWords(): number {
    return this.totalWords;
  }

  getCoverImage(): string {
    return this.coverImage;
  }

  getDescription(): string {
    return this.description;
  }

  getCreatedTime(): Date {
    return this.createdTime;
  }

  getProgress(): number {
    return this.progress;
  }

  getIsCurrent(): boolean {
    return this.isCurrent;
  }

  setBookId(bookId: number): void {
    this.bookId = bookId;
  }

  setBookName(bookName: string): void {
    this.bookName = bookName;
  }

  setLevel(level: WordLevel): void {
    this.level = level;
  }

  setTotalWords(totalWords: number): void {
    this.totalWords = totalWords;
  }

  setCoverImage(coverImage: string): void {
    this.coverImage = coverImage;
  }

  setDescription(description: string): void {
    this.description = description;
  }

  setCreatedTime(createdTime: Date): void {
    this.createdTime = createdTime;
  }

  setProgress(progress: number): void {
    this.progress = Math.max(0, Math.min(1, progress));
  }

  setIsCurrent(isCurrent: boolean): void {
    this.isCurrent = isCurrent;
  }



  

  getDisplayName(): string {
    return `${this.bookName} (${this.level})`;
  }
}

export default Book;