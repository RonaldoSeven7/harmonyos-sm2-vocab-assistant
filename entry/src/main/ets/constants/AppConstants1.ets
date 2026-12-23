import { UserSettings } from "../interfaces/User";



export class AppConstants1 {
  static readonly DB_NAME: string = 'harmony_vocabulary.db';
  static readonly DB_VERSION: number = 2;

  static readonly DEFAULT_DAILY_GOAL: number = 20;
  static readonly DEFAULT_REVIEW_GOAL: number = 10;
  static readonly MAX_DAILY_GOAL: number = 100;
  static readonly MIN_DAILY_GOAL: number = 5;

  static readonly DEFAULT_TEST_COUNT: number = 10;
  static readonly MIN_TEST_COUNT: number = 5;
  static readonly MAX_TEST_COUNT: number = 50;

  static readonly RAW_FILE_PATH: string = 'resources/rawfile/';
  static readonly BOOKS_PATH: string = 'resources/rawfile/books/';

  static readonly PREFERENCES_NAME: string = 'app_preferences';
  static readonly KEY_DATA_INITIALIZED: string = 'data_initialized';
  static readonly KEY_USER_ID: string = 'user_id';
  static readonly KEY_USERNAME: string = 'username';
  static readonly KEY_DAILY_GOAL: string = 'daily_goal';
  static readonly KEY_REVIEW_GOAL: string = 'review_goal';
  static readonly KEY_PRONUNCIATION: string = 'pronunciation';
  static readonly KEY_THEME_MODE: string = 'theme_mode';
  static readonly KEY_AUTO_PLAY: string = 'auto_play';
  static readonly KEY_LAST_CHECKIN: string = 'last_checkin';
  static readonly KEY_STREAK_DAYS: string = 'streak_days';
  static readonly KEY_FIRST_LAUNCH: string = 'first_launch';

  static readonly DEFAULT_SETTINGS :UserSettings= {
    dailyGoal: 20,
    reviewGoal: 10,
    pronunciation: 'us',
    themeMode: 'light',
    autoPlay: false
  };
}



export enum LearningStatus {
  NEW = 'new',
  LEARNING = 'learning',
  LEARNED = 'learned',
  TESTING = 'testing',
  TESTED = 'tested',
  REVIEWING = 'reviewing',
  MASTERED = 'mastered'
}



export enum WordLevel {
  CET4 = 'CET4',
  CET6 = 'CET6'
}



export enum LearningMode {
  NEW_WORDS = 'new_words',
  REVIEW = 'review',
  REINFORCEMENT = 'reinforcement',
  TEST = 'test'
}



export enum TestType {
  SPELLING = 'spelling',
  MATCHING = 'matching',
  LISTENING = 'listening'
}
