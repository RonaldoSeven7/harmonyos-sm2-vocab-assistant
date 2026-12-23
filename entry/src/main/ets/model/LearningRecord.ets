import { LearningStatus } from '../constants/AppConstants1';
import { DateUtils } from '../utils/DateUtils';
import { LearningRecordJSON } from '../interfaces/LearningRecord'
import { relationalStore } from '@kit.ArkData';



export class LearningRecord {
  private recordId: number = 0;
  private userId: string = '';
  private wordId: string = '';
  private bookId: number = 0;
  private status: LearningStatus = LearningStatus.NEW;
  private reviewCount: number = 0;
  private lastReviewTime: Date | null = null;
  private nextReviewTime: Date | null = null;
  private familiarity: number = 1;
  private isTested: boolean = false;
  private createdTime: Date = new Date();
  private updatedTime: Date = new Date();

  constructor(data: Partial<LearningRecordJSON> = {}) {
    if (data) {
      this.recordId = data.recordId || 0;
      this.userId = data.userId || '';
      this.wordId = data.wordId || '';
      this.bookId = data.bookId || 0;
      this.status = data.status || LearningStatus.NEW;
      this.reviewCount = data.reviewCount || 0;
      this.lastReviewTime = data.lastReviewTime ? new Date(data.lastReviewTime) : null;
      this.nextReviewTime = data.nextReviewTime ? new Date(data.nextReviewTime) : null;
      this.familiarity = data.familiarity || 1;
      this.isTested = data.isTested || false;
      this.createdTime = data.createdTime ? new Date(data.createdTime) : new Date();
      this.updatedTime = data.updatedTime ? new Date(data.updatedTime) : new Date();
    }
  }
  

  static fromJSON(json: LearningRecordJSON): LearningRecord {
    return new LearningRecord({
      recordId: json.record_id || json.recordId || 0,
      userId: json.user_id || json.userId || '',
      wordId: json.word_id || json.wordId || '',
      bookId: json.book_id || json.bookId || 0,
      status: json.status || LearningStatus.NEW,
      reviewCount: json.review_count || json.reviewCount || 0,
      lastReviewTime: json.last_review_time ? new Date(json.last_review_time) : null,
      nextReviewTime: json.next_review_time ? new Date(json.next_review_time) : null,
      familiarity: json.familiarity || 1,
      isTested: Boolean(json.is_tested) || json.isTested || false,
      createdTime: json.created_time ? new Date(json.created_time) : new Date(),
      updatedTime: json.updated_time ? new Date(json.updated_time) : new Date()
    });
  }
  

  static createNew(userId: string, wordId: string, bookId: number): LearningRecord {
    const now = new Date();
    return new LearningRecord({
      userId: userId,
      wordId: wordId,
      bookId: bookId,
      status: LearningStatus.NEW,
      reviewCount: 0,
      lastReviewTime: null,
      nextReviewTime: null,
      familiarity: 1,
      isTested: false,
      createdTime: now,
      updatedTime: now
    });
  }
  

  toJSON(): LearningRecordJSON  {
    return {
      recordId: this.recordId,
      userId: this.userId,
      wordId: this.wordId,
      bookId: this.bookId,
      status: this.status,
      reviewCount: this.reviewCount,
      lastReviewTime: this.lastReviewTime ? this.lastReviewTime.toISOString() : null,
      nextReviewTime: this.nextReviewTime ? this.nextReviewTime.toISOString() : null,
      familiarity: this.familiarity,
      isTested: this.isTested,
      createdTime: this.createdTime.toISOString(),
      updatedTime: this.updatedTime.toISOString()
    };
  }
  

  toValuesBucket(): relationalStore.ValuesBucket {
    return {
      user_id: this.userId,
      word_id: this.wordId,
      book_id: this.bookId,
      status: this.status,
      review_count: this.reviewCount,
      last_review_time: this.lastReviewTime ? this.lastReviewTime.toISOString() : null,
      next_review_time: this.nextReviewTime ? this.nextReviewTime.toISOString() : null,
      familiarity: this.familiarity,
      is_tested: this.isTested ? 1 : 0,
      created_time: this.createdTime.toISOString(),
      update_time: this.updatedTime.toISOString()
    };
  }
  getRecordId(): number {
    return this.recordId;
  }
  getUserId(): string {
    return this.userId;
  }
  getWordId(): string {
    return this.wordId;
  }
  getBookId(): number {
    return this.bookId;
  }
  getStatus(): LearningStatus {
    return this.status;
  }
  getReviewCount(): number {
    return this.reviewCount;
  }

  getLastReviewTime(): Date | null {
    return this.lastReviewTime;
  }

  getNextReviewTime(): Date | null {
    return this.nextReviewTime;
  }

  getFamiliarity(): number {
    return this.familiarity;
  }

  getIsTested(): boolean {
    return this.isTested;
  }

  getCreatedTime(): Date {
    return this.createdTime;
  }

  getUpdatedTime(): Date {
    return this.updatedTime;
  }

  setRecordId(recordId: number): void {
    this.recordId = recordId;
  }

  setUserId(userId: string): void {
    this.userId = userId;
  }

  setWordId(wordId: string): void {
    this.wordId = wordId;
  }

  setBookId(bookId: number): void {
    this.bookId = bookId;
  }

  setStatus(status: LearningStatus): void {
    this.status = status;
    this.updatedTime = new Date();
  }

  setReviewCount(reviewCount: number): void {
    this.reviewCount = reviewCount;
    this.updatedTime = new Date();
  }

  setLastReviewTime(lastReviewTime: Date | null): void {
    this.lastReviewTime = lastReviewTime;
    this.updatedTime = new Date();
  }

  setNextReviewTime(nextReviewTime: Date | null): void {
    this.nextReviewTime = nextReviewTime;
    this.updatedTime = new Date();
  }

  setFamiliarity(familiarity: number): void {
    this.familiarity = Math.max(1, Math.min(5, familiarity));
    this.updatedTime = new Date();
  }

  setIsTested(isTested: boolean): void {
    this.isTested = isTested;
    this.updatedTime = new Date();
  }


  

  markAsLearned(): void {
    this.status = LearningStatus.LEARNED;
    this.lastReviewTime = new Date();
    this.reviewCount++;
    this.updatedTime = new Date();
  }

  

  markForReview(): void {
    this.status = LearningStatus.REVIEWING;
    this.lastReviewTime = new Date();
    this.updatedTime = new Date();
  }

  

  markAsTested(): void {
    this.status = LearningStatus.TESTED;
    this.isTested = true;
    this.updatedTime = new Date();
  }

  

  markAsMastered(): void {
    this.status = LearningStatus.MASTERED;
    this.familiarity = 5;
    this.updatedTime = new Date();
  }

  

  increaseFamiliarity(amount: number = 1): void {
    this.familiarity = Math.min(5, this.familiarity + amount);
    this.updatedTime = new Date();
  }

  

  decreaseFamiliarity(amount: number = 1): void {
    this.familiarity = Math.max(1, this.familiarity - amount);
    this.updatedTime = new Date();
  }

  

  isDueForReview(): boolean {
    if (!this.nextReviewTime) {
      return true;
    }

    const now = new Date();
    return now >= this.nextReviewTime;
  }

  

  getDaysToNextReview(): number {
    if (!this.nextReviewTime) {
      return 0;
    }

    const now = new Date();
    const diffTime = this.nextReviewTime.getTime() - now.getTime();
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  }

  

  calculateNextReviewTime(): void {
    const now = new Date();
    let daysToAdd = 0;

    switch (Math.floor(this.familiarity)) {
      case 1: daysToAdd = 1; break;
      case 2: daysToAdd = 3; break;
      case 3: daysToAdd = 7; break;
      case 4: daysToAdd = 14; break;
      case 5: daysToAdd = 30; break;
      default: daysToAdd = 1;
    }

    if (this.reviewCount > 5) {
      daysToAdd *= 2;
    }

    const nextReview = new Date(now);
    nextReview.setDate(nextReview.getDate() + daysToAdd);
    this.nextReviewTime = nextReview;

  }

  

  getFamiliarityLevel(): string {
    if (this.familiarity <= 2) return '生疏';
    if (this.familiarity <= 3) return '一般';
    if (this.familiarity <= 4) return '熟悉';
    return '精通';
  }

  

  getStatusDescription(): string {
    switch (this.status) {
      case LearningStatus.NEW: return '未学习';
      case LearningStatus.LEARNING: return '学习中';
      case LearningStatus.LEARNED: return '已学习';
      case LearningStatus.TESTING: return '测试中';
      case LearningStatus.TESTED: return '已测试';
      case LearningStatus.REVIEWING: return '需复习';
      case LearningStatus.MASTERED: return '已掌握';
      default: return '未知';
    }
  }

  

  getLastReviewTimeFormatted(): string {
    if (!this.lastReviewTime) {
      return '从未复习';
    }
    return DateUtils.formatDate(this.lastReviewTime, 'MM-dd HH:mm');
  }

  

  getNextReviewTimeFormatted(): string {
    if (!this.nextReviewTime) {
      return '未设置';
    }

    const days = this.getDaysToNextReview();
    if (days <= 0) {
      return '立即复习';
    } else if (days === 1) {
      return '明天';
    } else {
      return `${days}天后`;
    }
  }
  

}

export default LearningRecord;