import { LearningStatus } from '../constants/AppConstants1';



export interface LearningRecordJSON {
  record_id?: number;
  user_id?: string;
  word_id?: string;
  book_id?: number;
  review_count?: number;
  last_review_time?: string | Date | null;
  next_review_time?: string | Date | null;
  is_tested?: number | boolean;
  created_time?: string | Date;
  updated_time?: string | Date;

  recordId?: number;
  userId?: string;
  wordId?: string;
  bookId?: number;
  status?: LearningStatus;
  reviewCount?: number;
  lastReviewTime?: string | Date | null;
  nextReviewTime?: string | Date | null;
  familiarity?: number;
  isTested?: boolean;
  createdTime?: string | Date;
  updatedTime?: string | Date;
}



export interface LearningStats {
  totalWords: number;
  learnedWords: number;
  reviewingWords: number;
  avgFamiliarity: number;
  testedWords: number;
}