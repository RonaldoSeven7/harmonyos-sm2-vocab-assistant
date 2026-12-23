import relationalStore from '@ohos.data.relationalStore';
import common from '@ohos.app.ability.common';
import { AppConstants1, LearningStatus, WordLevel } from '../constants/AppConstants1';
import DatabaseConstants from '../constants/DatabaseConstants';
import { Word } from '../model/Word';
import { Book } from '../model/Book';
import { User } from '../model/User';
import { LearningRecord } from '../model/LearningRecord';
import { preferences } from '@kit.ArkData';
import { ImportWordData, SentenceItem } from '../interfaces/Word';
import { LearningStats } from '../interfaces/LearningRecord'
import DateUtils from '../utils/DateUtils';

const TAG: string = 'DatabaseManager';



export class DatabaseManager {
  private static instance: DatabaseManager;
  private rdbStore: relationalStore.RdbStore | null = null;
  private readonly DB_CONFIG: relationalStore.StoreConfig = {
    name: AppConstants1.DB_NAME,
    securityLevel: relationalStore.SecurityLevel.S1
  };

  

  private constructor() {
  }

  

  public static getInstance(): DatabaseManager {
    if (!DatabaseManager.instance) {
      DatabaseManager.instance = new DatabaseManager();
    }
    return DatabaseManager.instance;
  }

  

  public async initialize(context: common.UIAbilityContext): Promise<boolean> {
    try {

      this.rdbStore = await relationalStore.getRdbStore(context, this.DB_CONFIG);

      try {
        await this.rdbStore.executeSql('PRAGMA foreign_keys = ON;');
      } catch (error) {
      }

      await this.createTables();

      await this.createIndexes();

      if (this.rdbStore != undefined) {
        (this.rdbStore as relationalStore.RdbStore).version = AppConstants1.DB_VERSION;
      }
      return true;

    } catch (error) {
      this.rdbStore = null;
      return false;
    }
  }

  

  private async createTables(): Promise<void> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    const usersSql = `
    CREATE TABLE IF NOT EXISTS ${DatabaseConstants.TABLE_USERS} (
      ${DatabaseConstants.COL_USER_ID} TEXT PRIMARY KEY,
      ${DatabaseConstants.COL_USERNAME} TEXT NOT NULL,
      ${DatabaseConstants.COL_AVATAR} TEXT,
      ${DatabaseConstants.COL_PHONE_NUMBER} TEXT DEFAULT '',
      ${DatabaseConstants.COL_CREATED_TIME} TEXT NOT NULL DEFAULT '',
      ${DatabaseConstants.COL_LAST_LOGIN_TIME} TEXT NOT NULL DEFAULT ''
    )`;
    await this.rdbStore.executeSql(usersSql);

    const booksSql = `
    CREATE TABLE IF NOT EXISTS ${DatabaseConstants.TABLE_BOOKS} (
      ${DatabaseConstants.COL_BOOK_ID} INTEGER PRIMARY KEY AUTOINCREMENT,
      ${DatabaseConstants.COL_BOOK_NAME} TEXT NOT NULL,
      ${DatabaseConstants.COL_LEVEL} TEXT NOT NULL CHECK(${DatabaseConstants.COL_LEVEL} IN ('CET4', 'CET6')),
      ${DatabaseConstants.COL_TOTAL_WORDS} INTEGER NOT NULL DEFAULT 0,
      ${DatabaseConstants.COL_COVER_IMAGE} TEXT,
      ${DatabaseConstants.COL_DESCRIPTION} TEXT,
      ${DatabaseConstants.COL_CREATED_TIME} TEXT DEFAULT ''
    )`;
    await this.rdbStore.executeSql(booksSql);

    const wordsSql = `
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.TABLE_WORDS} (
        ${DatabaseConstants.COL_WORD_ID} TEXT PRIMARY KEY,
        ${DatabaseConstants.COL_WORD} TEXT NOT NULL,
        ${DatabaseConstants.COL_US_PHONETIC} TEXT,
        ${DatabaseConstants.COL_UK_PHONETIC} TEXT,
        ${DatabaseConstants.COL_TRANSLATION} TEXT NOT NULL,
        ${DatabaseConstants.COL_TYPE} TEXT,
        ${DatabaseConstants.COL_SENTENCE} TEXT DEFAULT '',
        ${DatabaseConstants.COL_SENTENCE_TRANSLATION} TEXT DEFAULT '',
        ${DatabaseConstants.COL_BOOK_ID} INTEGER NOT NULL,
        ${DatabaseConstants.COL_DIFFICULTY} INTEGER DEFAULT 1 CHECK(${DatabaseConstants.COL_DIFFICULTY} BETWEEN 1 AND 5),
        FOREIGN KEY (${DatabaseConstants.COL_BOOK_ID}) REFERENCES ${DatabaseConstants.TABLE_BOOKS}(${DatabaseConstants.COL_BOOK_ID})
      )
    `;
    await this.rdbStore.executeSql(wordsSql);

    const userBooksSql = `
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.TABLE_USER_BOOKS} (
        ${DatabaseConstants.COL_USER_BOOK_ID} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.COL_USER_ID} TEXT NOT NULL,
        ${DatabaseConstants.COL_BOOK_ID} INTEGER NOT NULL,
        ${DatabaseConstants.COL_IS_CURRENT} INTEGER NOT NULL DEFAULT 0 CHECK(${DatabaseConstants.COL_IS_CURRENT} IN (0, 1)),
        ${DatabaseConstants.COL_ADDED_TIME} TEXT NOT NULL DEFAULT '',
        ${DatabaseConstants.COL_LAST_STUDIED_TIME} TEXT,
        ${DatabaseConstants.COL_PROGRESS} REAL DEFAULT 0.0 CHECK(${DatabaseConstants.COL_PROGRESS} BETWEEN 0.0 AND 1.0),
        ${DatabaseConstants.COL_DAILY_GOAL} INTEGER DEFAULT ${AppConstants1.DEFAULT_DAILY_GOAL},
        ${DatabaseConstants.COL_REVIEW_GOAL} INTEGER DEFAULT ${AppConstants1.DEFAULT_REVIEW_GOAL},
        UNIQUE(${DatabaseConstants.COL_USER_ID}, ${DatabaseConstants.COL_BOOK_ID}),
        FOREIGN KEY (${DatabaseConstants.COL_USER_ID}) REFERENCES ${DatabaseConstants.TABLE_USERS}(${DatabaseConstants.COL_USER_ID}),
        FOREIGN KEY (${DatabaseConstants.COL_BOOK_ID}) REFERENCES ${DatabaseConstants.TABLE_BOOKS}(${DatabaseConstants.COL_BOOK_ID})
      )
    `;
    await this.rdbStore.executeSql(userBooksSql);

    const learningRecordsSql = `
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.TABLE_LEARNING_RECORDS} (
        ${DatabaseConstants.COL_RECORD_ID} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.COL_USER_ID} TEXT NOT NULL,
        ${DatabaseConstants.COL_WORD_ID} TEXT NOT NULL,
        ${DatabaseConstants.COL_BOOK_ID} INTEGER NOT NULL,
        ${DatabaseConstants.COL_STATUS} TEXT NOT NULL CHECK(${DatabaseConstants.COL_STATUS} IN ('new', 'learning', 'learned', 'testing', 'tested', 'reviewing', 'mastered')),
        ${DatabaseConstants.COL_REVIEW_COUNT} INTEGER DEFAULT 0,
        ${DatabaseConstants.COL_LAST_REVIEW_TIME} TEXT,
        ${DatabaseConstants.COL_NEXT_REVIEW_TIME} TEXT,
        ${DatabaseConstants.COL_FAMILIARITY} INTEGER DEFAULT 1 CHECK(${DatabaseConstants.COL_FAMILIARITY} BETWEEN 1 AND 5),
        ${DatabaseConstants.COL_IS_TESTED} INTEGER DEFAULT 0 CHECK(${DatabaseConstants.COL_IS_TESTED} IN (0, 1)),
        ${DatabaseConstants.COL_CREATED_TIME} TEXT DEFAULT '' ,
        ${DatabaseConstants.COL_UPDATED_TIME} TEXT DEFAULT '',
        UNIQUE(${DatabaseConstants.COL_USER_ID}, ${DatabaseConstants.COL_WORD_ID}),
        FOREIGN KEY (${DatabaseConstants.COL_USER_ID}) REFERENCES ${DatabaseConstants.TABLE_USERS}(${DatabaseConstants.COL_USER_ID}),
        FOREIGN KEY (${DatabaseConstants.COL_WORD_ID}) REFERENCES ${DatabaseConstants.TABLE_WORDS}(${DatabaseConstants.COL_WORD_ID}),
        FOREIGN KEY (${DatabaseConstants.COL_BOOK_ID}) REFERENCES ${DatabaseConstants.TABLE_BOOKS}(${DatabaseConstants.COL_BOOK_ID})
      )
    `;
    await this.rdbStore.executeSql(learningRecordsSql);

    const testRecordsSql = `
      CREATE TABLE IF NOT EXISTS test_records (
        test_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        test_type TEXT NOT NULL,
        total_questions INTEGER NOT NULL,
        correct_count INTEGER NOT NULL,
        time_spent INTEGER NOT NULL,
        test_date TEXT NOT NULL DEFAULT '',
        FOREIGN KEY (user_id) REFERENCES users(user_id)
      )
    `;
    await this.rdbStore.executeSql(testRecordsSql);
  }

  

  private async createIndexes(): Promise<void> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    const indexes = [
      `CREATE INDEX IF NOT EXISTS ${DatabaseConstants.INDEX_WORDS_BOOK} ON ${DatabaseConstants.TABLE_WORDS}(${DatabaseConstants.COL_BOOK_ID})`,
      `CREATE INDEX IF NOT EXISTS ${DatabaseConstants.INDEX_LEARNING_USER_BOOK} ON ${DatabaseConstants.TABLE_LEARNING_RECORDS}(${DatabaseConstants.COL_USER_ID}, ${DatabaseConstants.COL_BOOK_ID})`,
      `CREATE INDEX IF NOT EXISTS ${DatabaseConstants.INDEX_LEARNING_STATUS} ON ${DatabaseConstants.TABLE_LEARNING_RECORDS}(${DatabaseConstants.COL_USER_ID}, ${DatabaseConstants.COL_STATUS})`,
      `CREATE INDEX IF NOT EXISTS ${DatabaseConstants.INDEX_LEARNING_NEXT_REVIEW} ON ${DatabaseConstants.TABLE_LEARNING_RECORDS}(${DatabaseConstants.COL_NEXT_REVIEW_TIME})`,
      `CREATE INDEX IF NOT EXISTS ${DatabaseConstants.INDEX_USER_BOOKS_USER} ON ${DatabaseConstants.TABLE_USER_BOOKS}(${DatabaseConstants.COL_USER_ID})`,
      `CREATE INDEX IF NOT EXISTS ${DatabaseConstants.INDEX_USER_BOOKS_CURRENT} ON ${DatabaseConstants.TABLE_USER_BOOKS}(${DatabaseConstants.COL_USER_ID}, ${DatabaseConstants.COL_IS_CURRENT})`,
    ];

    for (const indexSql of indexes) {
      try {
        await this.rdbStore.executeSql(indexSql);
      } catch (error) {
      }
    }
  }

  

  public async initializeAppData(context: common.UIAbilityContext): Promise<boolean> {
    try {

      const isInitialized = await this.isDataInitialized(context);
      if (isInitialized) {
        return true;
      }

      await this.createDefaultUser();

      await this.createDefaultBooks();


      await this.markDataAsInitialized(context);

      return true;

    } catch (error) {
      return false;
    }
  }

  

  private async isDataInitialized(context: common.UIAbilityContext): Promise<boolean> {
    try {
      const pref = await preferences.getPreferences(context, AppConstants1.PREFERENCES_NAME);
      const value = await pref.get(AppConstants1.KEY_DATA_INITIALIZED, false);
      return value === true;
    } catch (error) {
      return false;
    }
  }

  

  private async markDataAsInitialized(context: common.UIAbilityContext): Promise<void> {
    try {
      const pref = await preferences.getPreferences(context, AppConstants1.PREFERENCES_NAME);
      await pref.put(AppConstants1.KEY_DATA_INITIALIZED, true);
      await pref.flush();
    } catch (error) {
    }
  }

  

  private async setCurrentUserToPreferences(context: common.UIAbilityContext): Promise<void> {
    try {
      const pref = await preferences.getPreferences(context, AppConstants1.PREFERENCES_NAME);
      const currentUserId = await pref.get(AppConstants1.KEY_USER_ID, '');

      if (!currentUserId) {
        const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_USERS);
        const resultSet = await this.rdbStore!.query(predicates);
        if (resultSet.goToNextRow()) {
          const userId = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_USER_ID)) || '';
          const username = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_USERNAME)) || '';
          await pref.put(AppConstants1.KEY_USER_ID, userId);
          await pref.put(AppConstants1.KEY_USERNAME, username);
          await pref.flush();
        }
        resultSet.close();
      }
    } catch (error) {
    }
  }

  

  private async createDefaultUser(): Promise<void> {
    try {
      const userCount = await this.getUserCount();
      if (userCount > 0) {
        return;
      }

      const defaultUser = User.createDefault();
      await this.insertUser(defaultUser);

    } catch (error) {
      throw error as Error;
    }
  }

  

  private async createDefaultBooks(): Promise<void> {
    try {
      const bookCount = await this.getBookCount();
      if (bookCount > 0) {
        return;
      }

      const cet4Book = new Book({
        bookName: '四级考纲词汇',
        level: WordLevel.CET4,
        totalWords: 0,
        description: '大学英语四级考试核心词汇，包含考试高频词汇',
        coverImage: 'app.media.cover_image_cet4'
      });

      const cet6Book = new Book({
        bookName: '六级考纲词汇',
        level: WordLevel.CET6,
        totalWords: 0,
        description: '大学英语六级考试核心词汇，难度较高',
        coverImage: 'app.media.cover_image_cet6'
      });

      await this.insertBook(cet4Book);
      await this.insertBook(cet6Book);

    } catch (error) {
      throw error as Error;
    }
  }


  

  async getUserCount(): Promise<number> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_USERS);
      const resultSet = await this.rdbStore.query(predicates, ['COUNT(*) as count']);

      if (resultSet.goToNextRow()) {
        const count = resultSet.getLong(resultSet.getColumnIndex('count'));
        resultSet.close();
        return Number(count);
      }

      resultSet.close();
      return 0;
    } catch (error) {
      return 0;
    }
  }

  

  async insertUser(user: User): Promise<number> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const valueBucket: relationalStore.ValuesBucket = user.toValuesBucket();
      const insertId = await this.rdbStore.insert(DatabaseConstants.TABLE_USERS, valueBucket);
      return Number(insertId);
    } catch (error) {
      throw error as Error;
    }
  }

  

  async getUser(userId: string): Promise<User | null> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_USERS);
      predicates.equalTo(DatabaseConstants.COL_USER_ID, userId);

      const resultSet = await this.rdbStore.query(predicates);

      if (resultSet.goToNextRow()) {
        const user = this.resultSetToUser(resultSet);
        resultSet.close();
        return user;
      }

      resultSet.close();
      return null;
    } catch (error) {
      return null;
    }
  }

  

  async updateUser(user: User): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const valueBucket: relationalStore.ValuesBucket = user.toValuesBucket();
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_USERS);
      predicates.equalTo(DatabaseConstants.COL_USER_ID, user.getUserId());

      const affectedRows = await this.rdbStore.update(valueBucket, predicates);
      return affectedRows > 0;
    } catch (error) {
      return false;
    }
  }

  

  async deleteUser(userId: string): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_USERS);
      predicates.equalTo(DatabaseConstants.COL_USER_ID, userId);

      const affectedRows = await this.rdbStore.delete(predicates);
      return affectedRows > 0;
    } catch (error) {
      return false;
    }
  }

  

  private resultSetToUser(resultSet: relationalStore.ResultSet): User {
    const userId = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_USER_ID)) || '';
    const username = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_USERNAME)) || '';
    const avatar = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_AVATAR)) || '';
    const phoneNumber = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_PHONE_NUMBER)) || '';
    const createdTime = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_CREATED_TIME)) || '';
    const lastLoginTime = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_LAST_LOGIN_TIME)) || '';

    return new User({
      userId: userId,
      username: username,
      avatar: avatar,
      phoneNumber: phoneNumber,
      createdTime: new Date(createdTime),
      lastLoginTime: new Date(lastLoginTime)
    });
  }


  

  async getBookCount(): Promise<number> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_BOOKS);
      const resultSet = await this.rdbStore.query(predicates, ['COUNT(*) as count']);

      if (resultSet.goToNextRow()) {
        const count = resultSet.getLong(resultSet.getColumnIndex('count'));
        resultSet.close();
        return Number(count);
      }

      resultSet.close();
      return 0;
    } catch (error) {
      return 0;
    }
  }

  

  async insertBook(book: Book): Promise<number> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const valueBucket: relationalStore.ValuesBucket = book.toValuesBucket();
      const insertId = await this.rdbStore.insert(DatabaseConstants.TABLE_BOOKS, valueBucket);

      book.setBookId(Number(insertId));

      return Number(insertId);
    } catch (error) {
      throw error as Error;
    }
  }

  

  async getAllBooks(): Promise<Book[]> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_BOOKS);
      predicates.orderByAsc(DatabaseConstants.COL_LEVEL);

      const resultSet = await this.rdbStore.query(predicates);
      const books: Book[] = [];

      while (resultSet.goToNextRow()) {
        const book = this.resultSetToBook(resultSet);
        books.push(book);
      }

      resultSet.close();
      return books;
    } catch (error) {
      return [];
    }
  }

  

  async getBook(bookId: number): Promise<Book | null> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_BOOKS);
      predicates.equalTo(DatabaseConstants.COL_BOOK_ID, bookId);

      const resultSet = await this.rdbStore.query(predicates);

      if (resultSet.goToNextRow()) {
        const book = this.resultSetToBook(resultSet);
        resultSet.close();
        return book;
      }

      resultSet.close();
      return null;
    } catch (error) {
      return null;
    }
  }

  

  async updateBookWordCount(bookId: number): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const wordCount = await this.getWordCountByBook(bookId);

      const valueBucket: relationalStore.ValuesBucket = {
        total_words: wordCount
      };

      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_BOOKS);
      predicates.equalTo(DatabaseConstants.COL_BOOK_ID, bookId);

      const affectedRows = await this.rdbStore.update(valueBucket, predicates);
      return affectedRows > 0;
    } catch (error) {
      return false;
    }
  }

  

  private resultSetToBook(resultSet: relationalStore.ResultSet): Book {
    const bookId = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_BOOK_ID));
    const bookName = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_BOOK_NAME)) || '';
    const level = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_LEVEL)) as WordLevel;
    const totalWords = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_TOTAL_WORDS));
    const coverImage = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_COVER_IMAGE)) || '';
    const description = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_DESCRIPTION)) || '';
    const createdTime = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_CREATED_TIME)) || '';

    return new Book({
      bookId: Number(bookId),
      bookName: bookName,
      level: level,
      totalWords: Number(totalWords),
      coverImage: coverImage,
      description: description,
      createdTime: new Date(createdTime)
    });
  }


  

  async getWordCountByBook(bookId: number): Promise<number> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_WORDS);
      predicates.equalTo(DatabaseConstants.COL_BOOK_ID, bookId);

      const resultSet = await this.rdbStore.query(predicates, ['COUNT(*) as count']);

      if (resultSet.goToNextRow()) {
        const count = resultSet.getLong(resultSet.getColumnIndex('count'));
        resultSet.close();
        return Number(count);
      }

      resultSet.close();
      return 0;
    } catch (error) {
      return 0;
    }
  }

  

  async insertWord(word: Word): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const valueBucket: relationalStore.ValuesBucket = word.toValuesBucket();
      await this.rdbStore.insert(DatabaseConstants.TABLE_WORDS, valueBucket);

      return true;
    } catch (error) {
      return false;
    }
  }

  

  async insertWords(words: Word[]): Promise<number> {
    if (!this.rdbStore || words.length === 0) {
      return 0;
    }

    let successCount = 0;

    this.rdbStore.beginTransaction();

    try {
      for (const word of words) {
        try {
          const valueBucket: relationalStore.ValuesBucket = word.toValuesBucket();
          await this.rdbStore.insert(DatabaseConstants.TABLE_WORDS, valueBucket);
          successCount++;
        } catch (error) {
        }
      }

      this.rdbStore.commit();

    } catch (error) {
      this.rdbStore.rollBack();
    }

    return successCount;
  }

  

  async getWord(wordId: string): Promise<Word | null> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_WORDS);
      predicates.equalTo(DatabaseConstants.COL_WORD_ID, wordId);

      const resultSet = await this.rdbStore.query(predicates);

      if (resultSet.goToNextRow()) {
        const word = this.resultSetToWord(resultSet);
        resultSet.close();
        return word;
      }

      resultSet.close();
      return null;
    } catch (error) {
      return null;
    }
  }

  

  async getWordsByBook(bookId: number, limit: number = 0, offset: number = 0): Promise<Word[]> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_WORDS);
      predicates.equalTo(DatabaseConstants.COL_BOOK_ID, bookId);
      predicates.orderByAsc(DatabaseConstants.COL_WORD);

      if (limit > 0) {
        predicates.limitAs(limit).offsetAs(offset);
      }

      const resultSet = await this.rdbStore.query(predicates);
      const words: Word[] = [];

      while (resultSet.goToNextRow()) {
        const word = this.resultSetToWord(resultSet);
        words.push(word);
      }

      resultSet.close();
      return words;
    } catch (error) {
      return [];
    }
  }

  

  async searchWords(keyword: string, bookId?: number): Promise<Word[]> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_WORDS);

      const searchPattern = `%${keyword}%`;
      predicates
        .like(DatabaseConstants.COL_WORD, searchPattern)
        .or()
        .like(DatabaseConstants.COL_TRANSLATION, searchPattern);

      if (bookId) {
        predicates.and().equalTo(DatabaseConstants.COL_BOOK_ID, bookId);
      }

      predicates.orderByAsc(DatabaseConstants.COL_WORD);
      predicates.limitAs(50);

      const resultSet = await this.rdbStore.query(predicates);
      const words: Word[] = [];

      while (resultSet.goToNextRow()) {
        const word = this.resultSetToWord(resultSet);
        words.push(word);
      }

      resultSet.close();
      return words;
    } catch (error) {
      return [];
    }
  }

  

  async getRandomWords(bookId: number, count: number, excludeWordIds: string[] = []): Promise<Word[]> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      let excludeClause = '';
      if (excludeWordIds.length > 0) {
        const excludedIds = excludeWordIds.map(id => `'${id}'`).join(',');
        excludeClause = ` AND ${DatabaseConstants.COL_WORD_ID} NOT IN (${excludedIds})`;
      }

      const sql = `
        SELECT * FROM ${DatabaseConstants.TABLE_WORDS}
        WHERE ${DatabaseConstants.COL_BOOK_ID} = ? ${excludeClause}
        ORDER BY RANDOM()
        LIMIT ?
      `;

      const resultSet = await this.rdbStore.querySql(sql, [bookId, count]);
      const words: Word[] = [];

      while (resultSet.goToNextRow()) {
        const word = this.resultSetToWord(resultSet);
        words.push(word);
      }

      resultSet.close();
      return words;
    } catch (error) {
      return [];
    }
  }

  

  private resultSetToWord(resultSet: relationalStore.ResultSet): Word {
    const wordId = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_WORD_ID)) || '';
    const word = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_WORD)) || '';
    const usPhonetic = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_US_PHONETIC)) || '';
    const ukPhonetic = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_UK_PHONETIC)) || '';
    const translation = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_TRANSLATION)) || '';
    const type = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_TYPE)) || '';
    const sentence = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_SENTENCE)) || '';
    const sentenceTranslation =
      resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_SENTENCE_TRANSLATION)) || '';
    const bookId = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_BOOK_ID));
    const difficulty = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_DIFFICULTY));

    let sentences: SentenceItem[] = [];
    if (sentence && sentenceTranslation) {
      sentences = [{
        sentence: sentence,
        translation: sentenceTranslation
      }];
    }
    return new Word({
      wordId: wordId,
      word: word,
      usPhonetic: usPhonetic,
      ukPhonetic: ukPhonetic,
      translation: translation,
      type: type,
      sentences: sentences,
      bookId: Number(bookId),
      difficulty: Number(difficulty)
    });
  }


  

  async addUserBook(userId: string, bookId: number, isCurrent: boolean = false): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_USER_BOOKS);
      predicates.equalTo(DatabaseConstants.COL_USER_ID, userId);
      predicates.equalTo(DatabaseConstants.COL_BOOK_ID, bookId);
      
      const resultSet = await this.rdbStore.query(predicates);
      const exists = resultSet.goToNextRow();
      resultSet.close();

      if (exists) {
        if (isCurrent) {
          await this.clearCurrentUserBook(userId);
          const updateBucket: relationalStore.ValuesBucket = {
            is_current: 1
          };
          const updatePredicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_USER_BOOKS);
          updatePredicates.equalTo(DatabaseConstants.COL_USER_ID, userId);
          updatePredicates.equalTo(DatabaseConstants.COL_BOOK_ID, bookId);
          await this.rdbStore.update(updateBucket, updatePredicates);
        }
        return true;
      }

      if (isCurrent) {
        await this.clearCurrentUserBook(userId);
      }

      const valueBucket: relationalStore.ValuesBucket = {
        user_id: userId,
        book_id: bookId,
        is_current: isCurrent ? 1 : 0,
        added_time: new Date().toISOString(),
        progress: 0.0,
        daily_goal: AppConstants1.DEFAULT_DAILY_GOAL,
        review_goal: AppConstants1.DEFAULT_REVIEW_GOAL
      };

      await this.rdbStore.insert(DatabaseConstants.TABLE_USER_BOOKS, valueBucket);
      return true;
    } catch (error) {
      interface ErrorWithCode {
        code?: number;
        message?: string;
      }
      const errorWithCode = error as ErrorWithCode;
      const errorCode = errorWithCode?.code;
      if (errorCode === 14800032 || errorCode === 206) {
        if (isCurrent) {
          try {
            await this.clearCurrentUserBook(userId);
            const updateBucket: relationalStore.ValuesBucket = {
              is_current: 1
            };
            const updatePredicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_USER_BOOKS);
            updatePredicates.equalTo(DatabaseConstants.COL_USER_ID, userId);
            updatePredicates.equalTo(DatabaseConstants.COL_BOOK_ID, bookId);
            await this.rdbStore.update(updateBucket, updatePredicates);
          } catch (updateError) {
          }
        }
        return true;
      }
      return false;
    }
  }

  

  private async clearCurrentUserBook(userId: string): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const valueBucket: relationalStore.ValuesBucket = {
        is_current: 0
      };

      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_USER_BOOKS);
      predicates.equalTo(DatabaseConstants.COL_USER_ID, userId);
      predicates.equalTo(DatabaseConstants.COL_IS_CURRENT, 1);

      const affectedRows = await this.rdbStore.update(valueBucket, predicates);
      return affectedRows > 0;
    } catch (error) {
      return false;
    }
  }

  

  async getUserBooks(userId: string): Promise<Book[]> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const sql = `
        SELECT b.*, ub.is_current, ub.progress, ub.daily_goal, ub.review_goal
        FROM ${DatabaseConstants.TABLE_BOOKS} b
        INNER JOIN ${DatabaseConstants.TABLE_USER_BOOKS} ub ON b.${DatabaseConstants.COL_BOOK_ID} = ub.${DatabaseConstants.COL_BOOK_ID}
        WHERE ub.${DatabaseConstants.COL_USER_ID} = ?
        ORDER BY ub.is_current DESC, ub.added_time DESC
      `;

      const resultSet = await this.rdbStore.querySql(sql, [userId]);
      const books: Book[] = [];

      while (resultSet.goToNextRow()) {
        const bookId = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_BOOK_ID));
        const bookName = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_BOOK_NAME)) || '';
        const level = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_LEVEL)) as WordLevel;
        const totalWords = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_TOTAL_WORDS));
        const coverImage = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_COVER_IMAGE)) || '';
        const description = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_DESCRIPTION)) || '';
        const createdTime = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_CREATED_TIME)) || '';
        const isCurrent = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_IS_CURRENT)) === 1;
        const progress = resultSet.getDouble(resultSet.getColumnIndex(DatabaseConstants.COL_PROGRESS));

        const book = new Book({
          bookId: Number(bookId),
          bookName: bookName,
          level: level,
          totalWords: Number(totalWords),
          coverImage: coverImage,
          description: description,
          createdTime: new Date(createdTime),
          isCurrent: isCurrent,
          progress: progress
        });

        books.push(book);
      }

      resultSet.close();
      return books;
    } catch (error) {
      return [];
    }
  }

  

  async getCurrentUserBook(userId: string): Promise<Book | null> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const sql = `
        SELECT b.*, ub.is_current, ub.progress, ub.daily_goal, ub.review_goal
        FROM ${DatabaseConstants.TABLE_BOOKS} b
        INNER JOIN ${DatabaseConstants.TABLE_USER_BOOKS} ub ON b.${DatabaseConstants.COL_BOOK_ID} = ub.${DatabaseConstants.COL_BOOK_ID}
        WHERE ub.${DatabaseConstants.COL_USER_ID} = ? AND ub.${DatabaseConstants.COL_IS_CURRENT} = 1
        LIMIT 1
      `;

      const resultSet = await this.rdbStore.querySql(sql, [userId]);

      if (resultSet.goToNextRow()) {
        const bookId = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_BOOK_ID));
        const bookName = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_BOOK_NAME)) || '';
        const level = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_LEVEL)) as WordLevel;
        const totalWords = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_TOTAL_WORDS));
        const coverImage = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_COVER_IMAGE)) || '';
        const description = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_DESCRIPTION)) || '';
        const createdTime = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_CREATED_TIME)) || '';
        const isCurrent = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_IS_CURRENT)) === 1;
        const progress = resultSet.getDouble(resultSet.getColumnIndex(DatabaseConstants.COL_PROGRESS));

        const book = new Book({
          bookId: Number(bookId),
          bookName: bookName,
          level: level,
          totalWords: Number(totalWords),
          coverImage: coverImage,
          description: description,
          createdTime: new Date(createdTime),
          isCurrent: isCurrent,
          progress: progress
        });

        resultSet.close();
        return book;
      }

      resultSet.close();
      return null;
    } catch (error) {
      return null;
    }
  }

  

  async setCurrentUserBook(userId: string, bookId: number): Promise<boolean> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    this.rdbStore.beginTransaction();

    try {
      const clearValueBucket: relationalStore.ValuesBucket = {
        is_current: 0
      };

      const clearPredicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_USER_BOOKS);
      clearPredicates.equalTo(DatabaseConstants.COL_USER_ID, userId);
      clearPredicates.equalTo(DatabaseConstants.COL_IS_CURRENT, 1);

      await this.rdbStore.update(clearValueBucket, clearPredicates);

      const setValueBucket: relationalStore.ValuesBucket = {
        is_current: 1
      };

      const setPredicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_USER_BOOKS);
      setPredicates.equalTo(DatabaseConstants.COL_USER_ID, userId);
      setPredicates.equalTo(DatabaseConstants.COL_BOOK_ID, bookId);

      const affectedRows = await this.rdbStore.update(setValueBucket, setPredicates);

      if (affectedRows === 0) {
        await this.addUserBook(userId, bookId, true);
      }

      this.rdbStore.commit();

      return true;
    } catch (error) {
      this.rdbStore.rollBack();
      return false;
    }
  }


  

  async createLearningRecord(record: LearningRecord): Promise<number> {
    
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const valueBucket: relationalStore.ValuesBucket = record.toValuesBucket();
      
      const insertId = await this.rdbStore.insert(DatabaseConstants.TABLE_LEARNING_RECORDS, valueBucket);

      record.setRecordId(Number(insertId));

      return Number(insertId);
    } catch (error) {
      
      const errorCode = (error as Record<string, number | undefined>).code;
      if (errorCode === 14800032 || error.message?.includes('UNIQUE') || error.message?.includes('unique')) {
        try {
          const existingRecord = await this.getLearningRecord(record.getUserId(), record.getWordId());
          if (existingRecord) {
            return existingRecord.getRecordId();
          }
        } catch (queryError) {
        }
      }
      
      try {
        const userExists = await this.getUser(record.getUserId());
        const wordExists = await this.getWord(record.getWordId());
        if (!userExists) {
        }
        if (!wordExists) {
        }
      } catch (checkError) {
      }
      
      throw error as Error;
    }
  }

  

  async getLearningRecord(userId: string, wordId: string): Promise<LearningRecord | null> {
    
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_LEARNING_RECORDS);
      predicates.equalTo(DatabaseConstants.COL_USER_ID, userId);
      predicates.equalTo(DatabaseConstants.COL_WORD_ID, wordId);

      const resultSet = await this.rdbStore.query(predicates);

      if (resultSet.goToNextRow()) {
        const record = this.resultSetToLearningRecord(resultSet);
        resultSet.close();
        return record;
      }

      resultSet.close();
      return null;
    } catch (error) {
      return null;
    }
  }

  

  async updateLearningRecord(record: LearningRecord): Promise<boolean> {
    
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const valueBucket: relationalStore.ValuesBucket = record.toValuesBucket();
      
      const predicates = new relationalStore.RdbPredicates(DatabaseConstants.TABLE_LEARNING_RECORDS);
      predicates.equalTo(DatabaseConstants.COL_RECORD_ID, record.getRecordId());

      const affectedRows = await this.rdbStore.update(valueBucket, predicates);

      if (affectedRows > 0) {
        return true;
      } else {
        return false;
      }
    } catch (error) {
      return false;
    }
  }

  

  async getUserLearningStats(userId: string, bookId?: number): Promise<LearningStats> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      let whereClause = `WHERE ${DatabaseConstants.COL_USER_ID} = ?`;
      const params: (string | number)[] = [userId];

      if (bookId) {
        whereClause += ` AND ${DatabaseConstants.COL_BOOK_ID} = ?`;
        params.push(bookId);
      }

      const sql = `
        SELECT
          COUNT(*) as total_words,
          SUM(CASE WHEN ${DatabaseConstants.COL_STATUS} IN ('learned', 'tested', 'mastered') THEN 1 ELSE 0 END) as learned_words,
          SUM(CASE WHEN ${DatabaseConstants.COL_STATUS} = 'reviewing' THEN 1 ELSE 0 END) as reviewing_words,
          AVG(${DatabaseConstants.COL_FAMILIARITY}) as avg_familiarity,
          SUM(CASE WHEN ${DatabaseConstants.COL_IS_TESTED} = 1 THEN 1 ELSE 0 END) as tested_words
        FROM ${DatabaseConstants.TABLE_LEARNING_RECORDS}
        ${whereClause}
      `;

      const resultSet = await this.rdbStore.querySql(sql, params);

      if (resultSet.goToNextRow()) {
        const totalWords = resultSet.getLong(resultSet.getColumnIndex('total_words'));
        const learnedWords = resultSet.getLong(resultSet.getColumnIndex('learned_words'));
        const reviewingWords = resultSet.getLong(resultSet.getColumnIndex('reviewing_words'));
        const avgFamiliarity = resultSet.getDouble(resultSet.getColumnIndex('avg_familiarity'));
        const testedWords = resultSet.getLong(resultSet.getColumnIndex('tested_words'));

        resultSet.close();

        return {
          totalWords: Number(totalWords),
          learnedWords: Number(learnedWords),
          reviewingWords: Number(reviewingWords),
          avgFamiliarity: Number(avgFamiliarity),
          testedWords: Number(testedWords)
        };
      }

      resultSet.close();
      return {
        totalWords: 0,
        learnedWords: 0,
        reviewingWords: 0,
        avgFamiliarity: 0,
        testedWords: 0
      };
    } catch (error) {
      return {
        totalWords: 0,
        learnedWords: 0,
        reviewingWords: 0,
        avgFamiliarity: 0,
        testedWords: 0
      };
    }
  }

  

  async getWordsForReview(userId: string, bookId: number, limit: number): Promise<Word[]> {
    if (!this.rdbStore) {
      throw new Error('RdbStore未初始化');
    }

    try {
      const now = new Date().toISOString();
      const sql = `
        SELECT w.*
        FROM ${DatabaseConstants.TABLE_WORDS} w
        INNER JOIN ${DatabaseConstants.TABLE_LEARNING_RECORDS} lr ON w.${DatabaseConstants.COL_WORD_ID} = lr.${DatabaseConstants.COL_WORD_ID}
        WHERE lr.${DatabaseConstants.COL_USER_ID} = ?
          AND w.${DatabaseConstants.COL_BOOK_ID} = ?
          AND (
            lr.${DatabaseConstants.COL_STATUS} = 'reviewing'
            OR lr.${DatabaseConstants.COL_STATUS} = 'learned'
            OR (
              lr.${DatabaseConstants.COL_NEXT_REVIEW_TIME} IS NOT NULL
              AND lr.${DatabaseConstants.COL_NEXT_REVIEW_TIME} <= ?
            )
          )
        ORDER BY 
          CASE WHEN lr.${DatabaseConstants.COL_STATUS} = 'reviewing' THEN 1 ELSE 2 END,
          lr.${DatabaseConstants.COL_FAMILIARITY} ASC,
          lr.${DatabaseConstants.COL_NEXT_REVIEW_TIME} ASC
        LIMIT ?
      `;

      const resultSet = await this.rdbStore.querySql(sql, [userId, bookId, now, limit]);
      const words: Word[] = [];

      while (resultSet.goToNextRow()) {
        const word = this.resultSetToWord(resultSet);
        words.push(word);
      }

      resultSet.close();
      return words;
    } catch (error) {
      return [];
    }
  }

  

  async getNewWordsForLearning(userId: string, bookId: number, limit: number): Promise<Word[]> {
    if (!this.rdbStore) {
      return [];
    }

    try {
      const sql = `
        SELECT w.*
        FROM ${DatabaseConstants.TABLE_WORDS} w
        WHERE w.${DatabaseConstants.COL_BOOK_ID} = ?
          AND w.${DatabaseConstants.COL_WORD_ID} NOT IN (
            SELECT ${DatabaseConstants.COL_WORD_ID}
            FROM ${DatabaseConstants.TABLE_LEARNING_RECORDS}
            WHERE ${DatabaseConstants.COL_USER_ID} = ?
              AND ${DatabaseConstants.COL_STATUS} IN ('learning', 'learned', 'tested', 'reviewing', 'mastered')
          )
        ORDER BY w.${DatabaseConstants.COL_DIFFICULTY} ASC, w.${DatabaseConstants.COL_WORD} ASC
        LIMIT ?
      `;

      const resultSet = await this.rdbStore.querySql(sql, [bookId, userId, limit]);
      const words: Word[] = [];

      while (resultSet.goToNextRow()) {
        const word = this.resultSetToWord(resultSet);
        words.push(word);
      }

      resultSet.close();
      return words;
    } catch (error) {
      return [];
    }
  }

  

  private resultSetToLearningRecord(resultSet: relationalStore.ResultSet): LearningRecord {
    const recordId = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_RECORD_ID));
    const userId = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_USER_ID)) || '';
    const wordId = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_WORD_ID)) || '';
    const bookId = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_BOOK_ID));
    const status = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_STATUS)) as LearningStatus;
    const reviewCount = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_REVIEW_COUNT));
    const lastReviewTime = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_LAST_REVIEW_TIME));
    const nextReviewTime = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_NEXT_REVIEW_TIME));
    const familiarity = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_FAMILIARITY));
    const isTested = resultSet.getLong(resultSet.getColumnIndex(DatabaseConstants.COL_IS_TESTED)) === 1;
    const createdTime = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_CREATED_TIME)) || '';
    const updatedTime = resultSet.getString(resultSet.getColumnIndex(DatabaseConstants.COL_UPDATED_TIME)) || '';

    return new LearningRecord({
      recordId: Number(recordId),
      userId: userId,
      wordId: wordId,
      bookId: Number(bookId),
      status: status,
      reviewCount: Number(reviewCount),
      lastReviewTime: lastReviewTime ? new Date(lastReviewTime) : null,
      nextReviewTime: nextReviewTime ? new Date(nextReviewTime) : null,
      familiarity: Number(familiarity),
      isTested: isTested,
      createdTime: new Date(createdTime),
      updatedTime: new Date(updatedTime)
    });
  }


  

  async importBookData(bookName: string, level: WordLevel, wordsData: ImportWordData[],
    coverImage?: string): Promise<ImportResult> {
    if (!this.rdbStore || wordsData.length === 0) {
      return {
        success: false,
        message: '数据库未初始化或数据为空',
        importedCount: 0,
        totalCount: 0
      };
    }

    this.rdbStore.beginTransaction();

    try {
      const book = new Book({
        bookName: bookName,
        level: level,
        totalWords: wordsData.length,
        coverImage: coverImage,
        description: `${level}考纲词汇，共${wordsData.length}个单词`
      });

      const bookId = await this.insertBook(book);

      const words: Word[] = [];
      for (const wordData of wordsData) {
        const word = Word.fromImportData(wordData, bookId);
        words.push(word);
      }

      const importedCount = await this.insertWords(words);

      await this.updateBookWordCount(bookId);

      this.rdbStore.commit();


      return {
        success: true,
        message: '词书数据导入成功',
        importedCount: importedCount,
        totalCount: wordsData.length,
        bookId: bookId
      };
    } catch (error) {
      this.rdbStore.rollBack();

      return {
        success: false,
        message: `词书数据导入失败: ${error.message}`,
        importedCount: 0,
        totalCount: wordsData.length
      };
    }
  }

  

  async clearTestData(): Promise<boolean> {
    if (!this.rdbStore) {
      return false;
    }

    try {
      const tables = [
        DatabaseConstants.TABLE_LEARNING_RECORDS,
        DatabaseConstants.TABLE_USER_BOOKS,
        DatabaseConstants.TABLE_TEST_RECORDS,
      ];

      for (const table of tables) {
        const predicates = new relationalStore.RdbPredicates(table);
        await this.rdbStore.delete(predicates);
      }

      return true;
    } catch (error) {
      return false;
    }
  }
}



export interface ImportResult {
  success: boolean;
  message: string;
  importedCount: number;
  totalCount: number;
  bookId?: number;
}

export default DatabaseManager;