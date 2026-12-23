

export class DatabaseConstants {
  static readonly TABLE_USERS: string = 'users';
  static readonly TABLE_BOOKS: string = 'books';
  static readonly TABLE_WORDS: string = 'words';
  static readonly TABLE_USER_BOOKS: string = 'user_books';
  static readonly TABLE_LEARNING_RECORDS: string = 'learning_records';
  static readonly TABLE_CHECKIN_RECORDS: string = 'checkin_records';
  static readonly TABLE_TEST_RECORDS: string = 'test_records';

  static readonly COL_USER_ID: string = 'user_id';
  static readonly COL_USERNAME: string = 'username';
  static readonly COL_AVATAR: string = 'avatar';
  static readonly COL_PHONE_NUMBER: string = 'phone_number';
  static readonly COL_CREATED_TIME: string = 'created_time';
  static readonly COL_LAST_LOGIN_TIME: string = 'last_login_time';

  static readonly COL_BOOK_ID: string = 'book_id';
  static readonly COL_BOOK_NAME: string = 'book_name';
  static readonly COL_LEVEL: string = 'level';
  static readonly COL_TOTAL_WORDS: string = 'total_words';
  static readonly COL_DESCRIPTION: string = 'description';
  static readonly COL_COVER_IMAGE: string = 'cover_image';

  static readonly COL_WORD_ID: string = 'word_id';
  static readonly COL_WORD: string = 'word';
  static readonly COL_US_PHONETIC: string = 'us_phonetic';
  static readonly COL_UK_PHONETIC: string = 'uk_phonetic';
  static readonly COL_TRANSLATION: string = 'translation';
  static readonly COL_TYPE: string = 'type';
  static readonly COL_SENTENCE: string = 'sentence';
  static readonly COL_SENTENCE_TRANSLATION: string = 'sentences';
  static readonly COL_DIFFICULTY: string = 'difficulty';

  static readonly COL_USER_BOOK_ID: string = 'user_book_id';
  static readonly COL_IS_CURRENT: string = 'is_current';
  static readonly COL_ADDED_TIME: string = 'added_time';
  static readonly COL_LAST_STUDIED_TIME: string = 'last_studied_time';
  static readonly COL_PROGRESS: string = 'progress';
  static readonly COL_DAILY_GOAL: string = 'daily_goal';
  static readonly COL_REVIEW_GOAL: string = 'review_goal';

  static readonly COL_RECORD_ID: string = 'record_id';
  static readonly COL_STATUS: string = 'status';
  static readonly COL_REVIEW_COUNT: string = 'review_count';
  static readonly COL_LAST_REVIEW_TIME: string = 'last_review_time';
  static readonly COL_NEXT_REVIEW_TIME: string = 'next_review_time';
  static readonly COL_FAMILIARITY: string = 'familiarity';
  static readonly COL_IS_TESTED: string = 'is_tested';
  static readonly COL_UPDATED_TIME:string='update_time'

  static readonly COL_CHECKIN_ID: string = 'checkin_id';
  static readonly COL_CHECKIN_DATE: string = 'checkin_date';
  static readonly COL_CONTINUOUS_DAYS: string = 'continuous_days';

  static readonly INDEX_WORDS_BOOK: string = 'idx_words_book';
  static readonly INDEX_LEARNING_USER_BOOK: string = 'idx_learning_user_book';
  static readonly INDEX_LEARNING_STATUS: string = 'idx_learning_status';
  static readonly INDEX_LEARNING_NEXT_REVIEW: string = 'idx_learning_next_review';
  static readonly INDEX_USER_BOOKS_USER: string = 'idx_user_books_user';
  static readonly INDEX_USER_BOOKS_CURRENT: string = 'idx_user_books_current';
  static readonly INDEX_CHECKIN_USER_DATE: string = 'idx_checkin_user_date';


}

export default DatabaseConstants;