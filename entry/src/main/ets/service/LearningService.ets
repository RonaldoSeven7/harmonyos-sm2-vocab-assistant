import { DatabaseManager } from './DatabaseManager';
import { ReviewAlgorithm } from '../utils/ReviewAlgorithm';
import { ReviewQueue, ReviewStrategy, ReviewWordItem } from '../interfaces/ReviewAlgorithm';
import { Word } from '../model/Word';
import { LearningRecord } from '../model/LearningRecord';
import { LearningStatus, LearningMode, AppConstants1 } from '../constants/AppConstants1';
import { UserSettings } from '../interfaces/User';
import { LearningStats } from '../interfaces/LearningRecord';

const TAG: string = 'LearningService';



export class LearningService {
  private static instance: LearningService;
  private dbManager: DatabaseManager;

  private constructor() {
    this.dbManager = DatabaseManager.getInstance();
  }

  public static getInstance(): LearningService {
    if (!LearningService.instance) {
      LearningService.instance = new LearningService();
    }
    return LearningService.instance;
  }

  

  async startLearningSession(
    userId: string,
    bookId: number,
    mode: LearningMode = LearningMode.NEW_WORDS,
    limit: number = 0
  ): Promise<LearningSession> {
    try {

      let words: Word[] = [];
      let totalWords = 0;

      switch (mode) {
        case LearningMode.NEW_WORDS:
          const targetLimit = limit || AppConstants1.DEFAULT_DAILY_GOAL;
          words = await this.dbManager.getNewWordsForLearning(userId, bookId, targetLimit);
          totalWords = await this.dbManager.getWordCountByBook(bookId);
          break;

        case LearningMode.REVIEW:
          const reviewGoal = limit || AppConstants1.DEFAULT_REVIEW_GOAL;
          words = await this.dbManager.getWordsForReview(userId, bookId, reviewGoal);
          break;

        case LearningMode.REINFORCEMENT:
          const learnedWords = await this.getLearnedWords(userId, bookId, 20);
          words = this.selectReinforcementWords(learnedWords, limit || 10);
          break;

        default:
          throw new Error(`不支持的学习模式: ${mode}`);
      }

      if (mode === LearningMode.NEW_WORDS) {
        for (const word of words) {
          await this.initializeLearningRecord(userId, word.getWordId(), bookId);
        }
      }

      const session: LearningSession = {
        sessionId: this.generateSessionId(),
        userId: userId,
        bookId: bookId,
        mode: mode,
        words: words,
        currentIndex: 0,
        startTime: new Date(),
        statistics: {
          totalWords: words.length,
          learnedWords: 0,
          reviewedWords: 0,
          correctCount: 0,
          incorrectCount: 0
        },
        isCompleted: false
      };

      return session;

    } catch (error) {
      throw new Error(`无法开始学习会话: ${error.message}`);
    }
  }

  

  async processWordLearning(
    session: LearningSession,
    wordIndex: number,
    isKnown: boolean,
    responseTime: number = 0,
    difficulty: number = 3
  ): Promise<WordLearningResult> {
    
    try {
      if (wordIndex < 0 || wordIndex >= session.words.length) {
        throw new Error(`单词索引越界: ${wordIndex}`);
      }

      const word = session.words[wordIndex];
      const wordId = word.getWordId();

      let record = await this.dbManager.getLearningRecord(session.userId, wordId);

      if (!record) {
        record = LearningRecord.createNew(session.userId, wordId, session.bookId);
        
        try {
          const recordId = await this.dbManager.createLearningRecord(record);
        } catch (createError) {
          const errorMessage = createError instanceof Error ? createError.message : String(createError);
          const errorCode = (createError as Record<string, number | undefined>).code;
          
          if (errorCode === 14800032 || errorMessage.includes('UNIQUE') || errorMessage.includes('unique') || errorMessage.includes('Insert failed')) {
            record = await this.dbManager.getLearningRecord(session.userId, wordId);
            if (record) {
            } else {
              throw new Error(`创建学习记录失败: ${errorMessage}`);
            }
          } else {
            throw new Error(`创建学习记录失败: ${errorMessage}`);
          }
        }
      } else {
      }

      const previousFamiliarity = record.getFamiliarity();
      const previousStatus = record.getStatus();

      const newFamiliarity = ReviewAlgorithm.updateFamiliarity(
        previousFamiliarity,
        isKnown,
        responseTime,
        []
      );
      record.setFamiliarity(newFamiliarity);

      if (session.mode === LearningMode.NEW_WORDS) {
        if (!record.getStatus() || record.getStatus() === LearningStatus.NEW) {
          record.markAsLearned();
        } else {
        }
      } else if (session.mode === LearningMode.REVIEW) {
        record.setStatus(LearningStatus.LEARNED);
        record.setReviewCount(record.getReviewCount() + 1);
        record.setLastReviewTime(new Date());

        const performance = isKnown ? 1.0 : 0.0;
        const nextReview = ReviewAlgorithm.calculateNextReviewTime(
          newFamiliarity,
          record.getReviewCount(),
          new Date(),
          performance
        );

        record.setNextReviewTime(nextReview.nextReviewTime);
      }

      try {
        const updateResult = await this.dbManager.updateLearningRecord(record);
        if (!updateResult) {
          throw new Error(`更新学习记录失败: recordId=${record.getRecordId()}`);
        }
      } catch (updateError) {
        const updateErrorMessage = updateError instanceof Error ? updateError.message : String(updateError);
        const updateErrorCode = (updateError as Record<string, number | undefined>).code;
        throw new Error(`更新学习记录失败: ${updateErrorMessage}`);
      }

      session.statistics.reviewedWords++;
      if (isKnown) {
        session.statistics.correctCount++;
      } else {
        session.statistics.incorrectCount++;
      }

      if (previousStatus === LearningStatus.NEW && record.getStatus() !== LearningStatus.NEW) {
        session.statistics.learnedWords++;
      }

      const result: WordLearningResult = {
        success: true,
        wordId: wordId,
        word: word.getWord(),
        isKnown: isKnown,
        previousFamiliarity: previousFamiliarity,
        newFamiliarity: newFamiliarity,
        status: record.getStatus(),
        nextReviewTime: record.getNextReviewTime(),
        reviewCount: record.getReviewCount(),
        performanceScore: this.calculatePerformanceScore(isKnown, responseTime, difficulty),
        message: this.getLearningFeedback(isKnown, newFamiliarity, previousFamiliarity)
      };


      return result;

    } catch (error) {
      return {
        success: false,
        wordId: '',
        word: '',
        isKnown: false,
        previousFamiliarity: 0,
        newFamiliarity: 0,
        status: LearningStatus.NEW,
        error: error.message,
        message: '学习记录保存失败'
      };
    }
  }

  

  async completeLearningSession(session: LearningSession): Promise<SessionResult> {
    try {
      session.isCompleted = true;
      session.endTime = new Date();

      const totalTime = session.endTime.getTime() - session.startTime.getTime();
      const accuracy = session.statistics.totalWords > 0
        ? (session.statistics.correctCount / session.statistics.totalWords) * 100
        : 0;

      await this.updateUserProgress(session.userId, session.bookId);

      await this.recordLearningActivity(session);


      const result: SessionResult = {
        sessionId: session.sessionId,
        userId: session.userId,
        bookId: session.bookId,
        mode: session.mode,
        startTime: session.startTime,
        endTime: session.endTime,
        duration: Math.floor(totalTime / 1000),
        statistics: session.statistics,
        accuracy: accuracy,
        efficiency: this.calculateLearningEfficiency(session, totalTime),
        achievements: this.checkAchievements(session)
      };


      return result;

    } catch (error) {

      return {
        sessionId: session.sessionId,
        userId: session.userId,
        bookId: session.bookId,
        mode: session.mode,
        startTime: session.startTime,
        endTime: new Date(),
        duration: 0,
        statistics: session.statistics,
        accuracy: 0,
        error: error.message,
        achievements: []
      };
    }
  }

  

  async getTodayLearningPlan(userId: string, bookId: number, dailyGoal?: number, reviewGoal?: number): Promise<TodayLearningPlan> {
    try {
      const settings: UserSettings = {
        dailyGoal: dailyGoal || AppConstants1.DEFAULT_DAILY_GOAL,
        reviewGoal: reviewGoal || AppConstants1.DEFAULT_REVIEW_GOAL,
        pronunciation: 'us',
        themeMode: 'light',
        autoPlay: false
      };

      const stats = await this.dbManager.getUserLearningStats(userId, bookId);

      const reviewWords = await this.dbManager.getWordsForReview(userId, bookId, settings.reviewGoal);

      const newWords = await this.dbManager.getNewWordsForLearning(userId, bookId, settings.dailyGoal);

      const recommendations = this.generateLearningRecommendations(
        stats,
        reviewWords.length,
        newWords.length,
        settings
      );

      const plan: TodayLearningPlan = {
        date: new Date(),
        userId: userId,
        bookId: bookId,
        dailyGoal: settings.dailyGoal,
        reviewGoal: settings.reviewGoal,
        reviewWords: {
          count: reviewWords.length,
          words: reviewWords.slice(0, 5).map(w => w.getShortDescription())
        },
        newWords: {
          count: newWords.length,
          words: newWords.slice(0, 5).map(w => w.getShortDescription())
        },
        recommendations: recommendations,
        estimatedTime: this.estimateLearningTime(reviewWords.length, newWords.length),
        progress: this.calculateDailyProgress(stats)
      };

      return plan;

    } catch (error) {
      return {
        date: new Date(),
        userId: userId,
        bookId: bookId,
        dailyGoal: 0,
        reviewGoal: 0,
        reviewWords: { count: 0, words: [] },
        newWords: { count: 0, words: [] },
        recommendations: [],
        estimatedTime: 0,
        progress: 0
      };
    }
  }

  

  async getWordDetails(userId: string, wordId: string): Promise<WordDetails> {
    try {
      const word = await this.dbManager.getWord(wordId);
      if (!word) {
        throw new Error(`单词不存在: ${wordId}`);
      }

      const record = await this.dbManager.getLearningRecord(userId, wordId);

      const similarWords = await this.getSimilarWords(word);

      const learningHistory = await this.getLearningHistory(userId, wordId);

      const details: WordDetails = {
        word: word,
        learningRecord: record,
        similarWords: similarWords,
        learningHistory: learningHistory,
        masteryLevel: this.calculateMasteryLevel(record),
        nextReviewRecommendation: this.getNextReviewRecommendation(record)
      };

      return details;

    } catch (error) {
      throw error as Error;
    }
  }

  

  async markWordAsMastered(userId: string, wordId: string): Promise<boolean> {
    try {
      const record = await this.dbManager.getLearningRecord(userId, wordId);
      if (!record) {
        throw new Error(`学习记录不存在: ${wordId}`);
      }

      record.markAsMastered();
      const result = await this.dbManager.updateLearningRecord(record);

      if (result) {
      }

      return result;

    } catch (error) {
      return false;
    }
  }

  

  async resetWordProgress(userId: string, wordId: string): Promise<boolean> {
    try {
      const record = await this.dbManager.getLearningRecord(userId, wordId);
      if (!record) {
        return true;
      }

      record.setStatus(LearningStatus.NEW);
      record.setReviewCount(0);
      record.setFamiliarity(1);
      record.setLastReviewTime(null);
      record.setNextReviewTime(null);
      record.setIsTested(false);

      const result = await this.dbManager.updateLearningRecord(record);

      if (result) {
      }

      return result;

    } catch (error) {
      return false;
    }
  }

  

  async getReviewQueue(
    userId: string,
    bookId: number,
    strategy: ReviewStrategy = 'balanced'
  ): Promise<ReviewQueue> {
    try {
      const reviewWords = await this.dbManager.getWordsForReview(userId, bookId, 100);

      const wordItems = await Promise.all(
        reviewWords.map(async (word) => {
          const record = await this.dbManager.getLearningRecord(userId, word.getWordId());
          const result:ReviewWordItem={
            wordId: word.getWordId(),
            word: word.getWord(),
            translation: word.getTranslation(),
            familiarity: record ? record.getFamiliarity() : 1,
            reviewCount: record ? record.getReviewCount() : 0,
            lastReviewTime: record ? record.getLastReviewTime() : null,
            nextReviewTime: record ? record.getNextReviewTime() : null,
            history: [],
            status: record ? record.getStatus() : LearningStatus.NEW
          };
          return result;
        } )
      );

      const settings: UserSettings = {
        dailyGoal: AppConstants1.DEFAULT_DAILY_GOAL,
        reviewGoal: AppConstants1.DEFAULT_REVIEW_GOAL,
        pronunciation: 'us',
        themeMode: 'light',
        autoPlay: false
      };

      const queue = ReviewAlgorithm.generateReviewQueue(
        wordItems,
        settings.reviewGoal,
        strategy
      );

      return queue;

    } catch (error) {
      return {
        words: [],
        totalDue: 0,
        selectedCount: 0,
        strategy: strategy,
        generatedAt: new Date()
      };
    }
  }


  

  private async initializeLearningRecord(userId: string, wordId: string, bookId: number): Promise<void> {
    try {
      const existingRecord = await this.dbManager.getLearningRecord(userId, wordId);
      if (!existingRecord) {
        const record = LearningRecord.createNew(userId, wordId, bookId);
        await this.dbManager.createLearningRecord(record);
      }
    } catch (error) {
    }
  }

  

  private async getLearnedWords(userId: string, bookId: number, limit: number): Promise<Word[]> {
    try {
      return [];
    } catch (error) {
      return [];
    }
  }

  

  private selectReinforcementWords(words: Word[], limit: number): Word[] {
    if (words.length <= limit) {
      return words;
    }

    const selected: Word[] = [];
    const indices = new Set<number>();

    while (selected.length < limit && indices.size < words.length) {
      const index = Math.floor(Math.random() * words.length);
      if (!indices.has(index)) {
        indices.add(index);
        selected.push(words[index]);
      }
    }

    return selected;
  }

  

  private generateSessionId(): string {
    return `session_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
  }

  

  private calculatePerformanceScore(isKnown: boolean, responseTime: number, difficulty: number): number {
    let score = 0.5;

    if (isKnown) {
      score += 0.3;

      if (responseTime < 2) score += 0.2;
      else if (responseTime < 5) score += 0.1;

      if (difficulty >= 4 && isKnown) score += 0.1;
    }

    return Math.min(1, Math.max(0, score));
  }

  

  private getLearningFeedback(isKnown: boolean, newFamiliarity: number, previousFamiliarity: number): string {
    if (!isKnown) {
      return "别灰心！多复习几次就能记住了。";
    }

    if (newFamiliarity > previousFamiliarity) {
      if (newFamiliarity >= 4) {
        return "太棒了！这个单词你已经掌握得很好了！";
      } else if (newFamiliarity >= 3) {
        return "很好！继续努力，很快就能完全掌握了。";
      } else {
        return "不错！比之前更熟悉了。";
      }
    }

    return "保持得不错，继续加油！";
  }

  

  private async updateUserProgress(userId: string, bookId: number): Promise<void> {
    try {
    } catch (error) {
    }
  }

  

  private async recordLearningActivity(session: LearningSession): Promise<void> {
    try {
    } catch (error) {
    }
  }

  

  private calculateLearningEfficiency(session: LearningSession, totalTime: number): number {
    if (totalTime === 0 || session.statistics.totalWords === 0) {
      return 0;
    }

    const minutes = totalTime / (1000 * 60);
    const efficiency = session.statistics.totalWords / minutes;

    const accuracy = session.statistics.correctCount / session.statistics.totalWords;

    return efficiency * accuracy;
  }

  

  private checkAchievements(session: LearningSession): string[] {
    const achievements: string[] = [];

    if (session.statistics.learnedWords >= 10) {
      achievements.push("快速学习者");
    }

    if (session.statistics.correctCount === session.statistics.totalWords && session.statistics.totalWords > 5) {
      achievements.push("完美掌握");
    }

    if (session.statistics.reviewedWords >= 20) {
      achievements.push("复习达人");
    }

    return achievements;
  }

  

  private generateLearningRecommendations(
    stats: LearningStats,
    reviewCount: number,
    newWordCount: number,
    settings: UserSettings
  ): LearningRecommendation[] {
    const recommendations: LearningRecommendation[] = [];

    if (reviewCount > settings.reviewGoal * 1.5) {
      recommendations.push({
        type: 'priority',
        message: `有 ${reviewCount} 个单词需要复习，建议先完成复习任务`,
        action: 'start_review'
      });
    }

    if (newWordCount < settings.dailyGoal * 0.3) {
      recommendations.push({
        type: 'suggestion',
        message: '新单词数量较少，可以适当降低每日目标',
        action: 'adjust_goal'
      });
    }

    if (stats.avgFamiliarity < 2.5) {
      recommendations.push({
        type: 'improvement',
        message: '平均熟悉度较低，建议增加复习频率',
        action: 'increase_review'
      });
    }

    return recommendations;
  }

  

  private estimateLearningTime(reviewCount: number, newWordCount: number): number {
    return Math.ceil((reviewCount * 30 + newWordCount * 60) / 60);
  }

  

  private calculateDailyProgress(stats: LearningStats): number {
    return 0;
  }

  

  private async getSimilarWords(word: Word): Promise<Word[]> {
    try {
      return [];
    } catch (error) {
      return [];
    }
  }

  

  private async getLearningHistory(userId: string, wordId: string): Promise<LearningHistory[]> {
    try {
      return [];
    } catch (error) {
      return [];
    }
  }

  

  private calculateMasteryLevel(record: LearningRecord | null): MasteryLevel {
    if (!record) {
      return 'new';
    }

    const familiarity = record.getFamiliarity();

    if (record.getStatus() === LearningStatus.MASTERED) {
      return 'mastered';
    } else if (familiarity >= 4) {
      return 'proficient';
    } else if (familiarity >= 3) {
      return 'familiar';
    } else if (familiarity >= 2) {
      return 'learning';
    } else {
      return 'new';
    }
  }

  

  private getNextReviewRecommendation(record: LearningRecord | null): string {
    if (!record || !record.getNextReviewTime()) {
      return '立即开始学习';
    }

    const days = record.getDaysToNextReview();

    if (days <= 0) {
      return '需要立即复习';
    } else if (days <= 1) {
      return '建议今天复习';
    } else if (days <= 3) {
      return `建议 ${days} 天内复习`;
    } else {
      return `可以 ${days} 天后复习`;
    }
  }
}




export interface LearningSession {
  sessionId: string;
  userId: string;
  bookId: number;
  mode: LearningMode;
  words: Word[];
  currentIndex: number;
  startTime: Date;
  endTime?: Date;
  statistics: SessionStatistics;
  isCompleted: boolean;
}



export interface SessionStatistics {
  totalWords: number;
  learnedWords: number;
  reviewedWords: number;
  correctCount: number;
  incorrectCount: number;
}



export interface WordLearningResult {
  success: boolean;
  wordId: string;
  word: string;
  isKnown: boolean;
  previousFamiliarity: number;
  newFamiliarity: number;
  status: LearningStatus;
  nextReviewTime?: Date | null;
  reviewCount?: number;
  performanceScore?: number;
  error?: string;
  message?: string;
}



export interface SessionResult {
  sessionId: string;
  userId: string;
  bookId: number;
  mode: LearningMode;
  startTime: Date;
  endTime: Date;
  duration: number;
  statistics: SessionStatistics;
  accuracy: number;
  efficiency?: number;
  achievements?: string[];
  error?: string;
}



export interface TodayLearningPlan {
  date: Date;
  userId: string;
  bookId: number;
  dailyGoal: number;
  reviewGoal: number;
  reviewWords: WordCountPreview;
  newWords: WordCountPreview;
  recommendations: LearningRecommendation[];
  estimatedTime: number;
  progress: number;
}



export interface WordCountPreview {
  count: number;
  words: string[];
}



export interface LearningRecommendation {
  type: 'priority' | 'suggestion' | 'improvement';
  message: string;
  action: string;
}



export interface WordDetails {
  word: Word;
  learningRecord: LearningRecord | null;
  similarWords: Word[];
  learningHistory: LearningHistory[];
  masteryLevel: MasteryLevel;
  nextReviewRecommendation: string;
}



export interface LearningHistory {
  date: Date;
  action: string;
  result: string;
  familiarityChange?: number;
}



export type MasteryLevel = 'new' | 'learning' | 'familiar' | 'proficient' | 'mastered';

export default LearningService;