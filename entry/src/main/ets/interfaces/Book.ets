import { WordLevel } from '../constants/AppConstants1';
export interface BookJSON {
  book_id?: number;
  book_name?: string;
  level?: WordLevel;
  total_words?: number;
  cover_image?: string;
  description?: string;
  created_time?: string | Date;
  progress?: number;
  is_current?: boolean;

  bookId?: number;
  bookName?: string;
  totalWords?: number;
  coverImage?: string;
  createdTime?: string | Date;
  isCurrent?: boolean;
}