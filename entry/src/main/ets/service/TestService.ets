import { DatabaseManager } from './DatabaseManager';
import { Word } from '../model/Word';
import { LearningRecord } from '../model/LearningRecord';
import { LearningService } from './LearningService';
import { TestType, LearningStatus } from '../constants/AppConstants1';
import { LearningStats } from '../interfaces/LearningRecord';
import { DatabaseConstants } from '../constants/DatabaseConstants';
import { WordPrefUtil } from '../utils/WordPrefUtil';
import common from '@ohos.app.ability.common';
import { CET4WordDao } from '../dbUtil/dao/CET4WordDao';
import { CET6WordDao } from '../dbUtil/dao/CET6WordDao';
import { CET4WordBean } from '../dbUtil/bean/CET4WordBean';
import { CET6WordBean } from '../dbUtil/bean/CET6WordBean';
import { SentenceItem, TranslationItem } from '../interfaces/Word';
import { DbHelper } from '../dbUtil/DbHelper';

const TAG: string = 'TestService';



export class TestService {
  private static instance: TestService;
  private dbManager: DatabaseManager;
  private learningService: LearningService;

  private constructor() {
    this.dbManager = DatabaseManager.getInstance();
    this.learningService = LearningService.getInstance();
  }

  public static getInstance(): TestService {
    if (!TestService.instance) {
      TestService.instance = new TestService();
    }
    return TestService.instance;
  }

  

  async createTest(
    userId: string,
    bookId: number,
    testType: TestType = TestType.SPELLING,
    questionCount: number = 10,
    difficulty: 'easy' | 'medium' | 'hard' = 'medium',
    context?: common.UIAbilityContext,
    isCet4: boolean = true
  ): Promise<TestSession> {
    try {

      const testWords = await this.selectTestWords(userId, bookId, questionCount, difficulty, context, isCet4);

      if (testWords.length === 0) {
        throw new Error('没有足够的已学习单词用于测试，请先学习一些单词');
      }

      const questions = await this.generateQuestions(testWords, testType);

      const session: TestSession = {
        testId: this.generateTestId(),
        userId: userId,
        bookId: bookId,
        testType: testType,
        difficulty: difficulty,
        questions: questions,
        currentQuestionIndex: 0,
        startTime: new Date(),
        answers: new Array(questions.length).fill(null),
        isCompleted: false,
        statistics: {
          totalQuestions: questions.length,
          answeredQuestions: 0,
          correctAnswers: 0,
          incorrectAnswers: 0,
          timeSpent: 0
        }
      };

      return session;

    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      throw new Error(`无法创建测试: ${errorMessage}`);
    }
  }

  

  async submitTestAnswer(
    session: TestSession,
    questionIndex: number,
    answer: string
  ): Promise<TestAnswerResult> {
    try {
      if (questionIndex < 0 || questionIndex >= session.questions.length) {
        throw new Error(`题目索引越界: ${questionIndex}`);
      }

      const question = session.questions[questionIndex];
      const isCorrect = this.checkAnswer(question, answer);

      session.answers[questionIndex] = {
        answer: answer,
        isCorrect: isCorrect,
        submittedAt: new Date()
      };

      session.statistics.answeredQuestions++;
      if (isCorrect) {
        session.statistics.correctAnswers++;
      } else {
        session.statistics.incorrectAnswers++;
      }

      await this.updateWordAfterTest(session.userId, question.wordId, isCorrect);

      const result: TestAnswerResult = {
        testId: session.testId,
        questionIndex: questionIndex,
        isCorrect: isCorrect,
        correctAnswer: question.correctAnswer,
        explanation: this.getAnswerExplanation(question, answer, isCorrect),
        nextReviewRecommendation: this.getTestReviewRecommendation(isCorrect)
      };


      return result;

    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      return {
        testId: session.testId,
        questionIndex: questionIndex,
        isCorrect: false,
        error: errorMessage
      };
    }
  }

  

  async completeTest(session: TestSession): Promise<TestResult> {
    try {
      session.isCompleted = true;
      session.endTime = new Date();

      const totalTime = session.endTime.getTime() - session.startTime.getTime();
      session.statistics.timeSpent = Math.floor(totalTime / 1000);

      const score = this.calculateScore(session);
      const grade = this.calculateGrade(score);

      const testRecordId = await this.saveTestRecord(session, score, grade);

      await this.updateWordsAfterTestCompletion(session);

      const achievements = this.checkTestAchievements(session, score);

      const result: TestResult = {
        testId: session.testId,
        userId: session.userId,
        bookId: session.bookId,
        testType: session.testType,
        difficulty: session.difficulty,
        startTime: session.startTime,
        endTime: session.endTime,
        statistics: session.statistics,
        score: score,
        grade: grade,
        recordId: testRecordId,
        achievements: achievements,
        recommendations: this.generateTestRecommendations(session, score)
      };


      return result;

    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);

      return {
        testId: session.testId,
        userId: session.userId,
        bookId: session.bookId,
        testType: session.testType,
        difficulty: session.difficulty,
        startTime: session.startTime,
        endTime: new Date(),
        statistics: session.statistics,
        score: 0,
        grade: 'F',
        error: errorMessage
      };
    }
  }

  

  async getTestHistory(userId: string, limit: number = 20): Promise<TestHistoryItem[]> {
    try {
      const history: TestHistoryItem[] = [];


      return history;

    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      return [];
    }
  }

  

  async getTestStatistics(userId: string, period: 'week' | 'month' | 'year' = 'month'): Promise<TestStatistics> {
    try {
      const now = new Date();
      const startDate = this.getPeriodStartDate(period, now);


      const stats: TestStatistics = {
        period: period,
        startDate: startDate,
        endDate: now,
        totalTests: 0,
        averageScore: 0,
        bestScore: 0,
        weakestTestType: null,
        improvementTrend: 0,
      };

      return stats;

    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      return {
        period: period,
        startDate: new Date(),
        endDate: new Date(),
        totalTests: 0,
        averageScore: 0,
        bestScore: 0,
        improvementTrend: 0
      };
    }
  }

  

  async generateSmartTest(
    userId: string,
    bookId: number,
    targetType?: TestType,
    context?: common.UIAbilityContext,
    isCet4: boolean = true
  ): Promise<TestSession> {
    try {
      const learningStats = await this.dbManager.getUserLearningStats(userId, bookId);

      const testType = targetType || this.determineBestTestType(learningStats);

      const difficulty = this.determineAppropriateDifficulty(learningStats);

      const questionCount = this.determineOptimalQuestionCount(learningStats);

      return await this.createTest(userId, bookId, testType, questionCount, difficulty, context, isCet4);

    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      throw new Error(`无法生成智能测试: ${errorMessage}`);
    }
  }

  

  async getWrongAnswers(userId: string, bookId?: number, limit: number = 50): Promise<WrongAnswer[]> {
    try {

      const wrongAnswers: WrongAnswer[] = [];

      return wrongAnswers;

    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      return [];
    }
  }


  

  private async selectTestWords(
    userId: string,
    bookId: number,
    count: number,
    difficulty: 'easy' | 'medium' | 'hard',
    context?: common.UIAbilityContext,
    isCet4: boolean = true
  ): Promise<Word[]> {
    try {
      if (!context) {
        throw new Error('Context 为空');
      }

      const learnedWordIds = await WordPrefUtil.getLearnedWordIdList(isCet4, context);
      

      if (learnedWordIds.length === 0) {
        return [];
      }

      const selectedIds = this.shuffleArray([...learnedWordIds]).slice(0, count);

      const words: Word[] = [];
      for (const wordId of selectedIds) {
        try {
          const word = await this.getWordById(wordId, isCet4, context);
          if (word) {
            words.push(word);
          }
        } catch (error) {
          const errorMessage = error instanceof Error ? error.message : String(error);
        }
      }

      return words;

    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      return [];
    }
  }

  

  private async getWordById(wordId: number, isCet4: boolean, context: common.UIAbilityContext): Promise<Word | null> {
    try {
      const dbHelper = DbHelper.instance(context);
      
      let wordBean: CET4WordBean | CET6WordBean | null = null;
      
      if (isCet4) {
        const cet4Dao = dbHelper.cet4WordDao();
        wordBean = await cet4Dao.getById(wordId);
      } else {
        const cet6Dao = dbHelper.cet6WordDao();
        wordBean = await cet6Dao.getById(wordId);
      }

      if (!wordBean) {
        return null;
      }

      return this.convertBeanToWord(wordBean, isCet4);

    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      return null;
    }
  }

  

  private convertBeanToWord(bean: CET4WordBean | CET6WordBean, isCet4: boolean): Word {
    try {
      let translations: TranslationItem[] = [];
      let translationText = '';
      let type = '';
      
      if (bean.translations) {
        try {
          translations = JSON.parse(bean.translations) as TranslationItem[];
          if (translations && translations.length > 0) {
            translationText = translations.map(t => t.translation).join('；');
            type = translations[0].type || '';
          }
        } catch (e) {
          translationText = bean.translations;
        }
      }

      let sentences: SentenceItem[] = [];
      if (bean.sentences) {
        try {
          sentences = JSON.parse(bean.sentences) as SentenceItem[];
        } catch (e) {
        }
      }

      const word = new Word({
        word: bean.word,
        us: bean.us,
        uk: bean.uk,
        translation: translationText,
        type: type,
        sentences: sentences,
        bookId: isCet4 ? 1 : 2,
        difficulty: 1
      });

      word.generateId();

      return word;

    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      return new Word({
        word: bean.word,
        us: bean.us,
        uk: bean.uk,
        translation: bean.translations || '',
        bookId: isCet4 ? 1 : 2
      });
    }
  }


  

  private async generateQuestions(words: Word[], testType: TestType): Promise<TestQuestion[]> {
    const questions: TestQuestion[] = [];

    for (const word of words) {
      try {
        let question: TestQuestion;

        switch (testType) {
          case TestType.SPELLING:
            question = this.generateSpellingQuestion(word);
            break;

          case TestType.MATCHING:
            question = await this.generateMatchingQuestion(word);
            break;

          case TestType.LISTENING:
            question = this.generateListeningQuestion(word);
            break;

          default:
            question = this.generateSpellingQuestion(word);
            break;
        }

        questions.push(question);
      } catch (error) {
        const errorMessage = error instanceof Error ? error.message : String(error);
        continue;
      }
    }

    return questions;
  }

  

  private generateSpellingQuestion(word: Word): TestQuestion {
    return {
      questionId: this.generateQuestionId(),
      wordId: word.getWordId(),
      questionType: TestType.SPELLING,
      questionText: `${word.getTranslation()} 的正确拼写是什么？`,
      questionContent: word.getTranslation(),
      correctAnswer: word.getWord(),
      options: this.generateSpellingOptions(word),
      difficulty: this.calculateWordDifficulty(word),
      hint: this.generateSpellingHint(word)
    };
  }

  

  private async generateMatchingQuestion(word: Word): Promise<TestQuestion> {
    try {
      const similarWords = await this.getSimilarWordsForMatching(word);

      const options = this.generateMatchingOptions(word, similarWords);

      return {
        questionId: this.generateQuestionId(),
        wordId: word.getWordId(),
        questionType: TestType.MATCHING,
        questionText: `"${word.getWord()}" 的中文意思是什么？`,
        questionContent: word.getWord(),
        correctAnswer: word.getTranslation(),
        options: options,
        difficulty: this.calculateWordDifficulty(word),
        hint: `词性: ${word.getType()}`
      };
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      throw new Error(`生成匹配题目失败: ${errorMessage}`);
    }
  }

  

  private generateListeningQuestion(word: Word): TestQuestion {
    const phonetic = word.getPhonetic('us');

    return {
      questionId: this.generateQuestionId(),
      wordId: word.getWordId(),
      questionType: TestType.LISTENING,
      questionText: `请听发音，选择对应的单词`,
      questionContent: phonetic || `[${word.getWord()}]`,
      correctAnswer: word.getWord(),
      options: this.generateListeningOptions(word),
      difficulty: this.calculateWordDifficulty(word),
      hint: `美式音标: ${phonetic}`
    };
  }

  

  private generateSpellingOptions(word: Word): string[] {
    const wordText = word.getWord().toLowerCase();
    const options: string[] = [wordText];

    const commonErrors = this.getCommonSpellingErrors(wordText);

    for (let i = 0; i < 3 && i < commonErrors.length; i++) {
      options.push(commonErrors[i]);
    }

    while (options.length < 4) {
      const randomError = this.generateRandomSpellingError(wordText);
      if (!options.includes(randomError)) {
        options.push(randomError);
      }
    }

    return this.shuffleArray(options);
  }

  

  private generateMatchingOptions(word: Word, similarWords: Word[]): string[] {
    const correctTranslation = word.getTranslation();
    const options: string[] = [correctTranslation];

    for (let i = 0; i < 3 && i < similarWords.length; i++) {
      const similarTranslation = similarWords[i].getTranslation();
      if (similarTranslation !== correctTranslation && !options.includes(similarTranslation)) {
        options.push(similarTranslation);
      }
    }

    let attempts = 0;
    const maxAttempts = 50;
    while (options.length < 4 && attempts < maxAttempts) {
      attempts++;
      const fakeTranslation = this.generateFakeTranslation(word);
      if (!options.includes(fakeTranslation)) {
        options.push(fakeTranslation);
      }
    }

    const defaultFakeMeanings = ['奔跑', '跳跃', '思考', '学习', '工作', '生活', '梦想', '希望'];
    while (options.length < 4) {
      const defaultOption = defaultFakeMeanings[options.length - 1] || `选项${options.length}`;
      if (!options.includes(defaultOption)) {
        options.push(defaultOption);
      } else {
        options.push(`选项${options.length}`);
      }
    }

    return this.shuffleArray(options);
  }

  

  private generateListeningOptions(word: Word): string[] {
    const correctWord = word.getWord().toLowerCase();
    const options: string[] = [correctWord];

    const similarSoundWords = this.getSimilarSoundWords(correctWord);

    for (let i = 0; i < 3 && i < similarSoundWords.length; i++) {
      if (!options.includes(similarSoundWords[i])) {
        options.push(similarSoundWords[i]);
      }
    }

    while (options.length < 4) {
      const randomWord = this.generateRandomWord(word);
      if (!options.includes(randomWord)) {
        options.push(randomWord);
      }
    }

    return this.shuffleArray(options);
  }

  

  private checkAnswer(question: TestQuestion, answer: string ): boolean {
    switch (question.questionType) {
      case TestType.SPELLING:
        return this.checkSpellingAnswer(question, answer);
      case TestType.MATCHING:
        return this.checkMatchingAnswer(question, answer);
      case TestType.LISTENING:
        return this.checkListeningAnswer(question, answer);
      default:
        return false;
    }
  }

  

  private checkSpellingAnswer(question: TestQuestion, answer: string): boolean {
    const correctAnswer = question.correctAnswer.toLowerCase().trim();
    const userAnswer = answer.toLowerCase().trim();

    if (userAnswer === correctAnswer) {
      return true;
    }
    return false;
  }

  

  private checkMatchingAnswer(question: TestQuestion, answer: string): boolean {
    return answer.trim() === question.correctAnswer.trim();
  }

  

  private checkListeningAnswer(question: TestQuestion, answer: string): boolean {
    const correctAnswer = question.correctAnswer.toLowerCase().trim();
    const userAnswer = answer.toLowerCase().trim();

    return userAnswer === correctAnswer;
  }

  

  private async updateWordAfterTest(userId: string, wordId: string, isCorrect: boolean): Promise<void> {
    try {
      const record = await this.dbManager.getLearningRecord(userId, wordId);

      if (record) {
        const newFamiliarity = isCorrect
          ? Math.min(5, record.getFamiliarity() + 0.5)
          : Math.max(1, record.getFamiliarity() - 0.5);

        record.setFamiliarity(newFamiliarity);

        record.setIsTested(true);

        if (record.getStatus() === LearningStatus.LEARNED) {
          record.markAsTested();
        }

        await this.dbManager.updateLearningRecord(record);
      }
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
    }
  }

  

  private async updateWordsAfterTestCompletion(session: TestSession): Promise<void> {
    try {
      for (let i = 0; i < session.questions.length; i++) {
        const question = session.questions[i];
        const answer = session.answers[i];

        if (answer && answer.isCorrect) {
          const record = await this.dbManager.getLearningRecord(session.userId, question.wordId);
          if (record && record.getNextReviewTime()) {
            const nextReview = new Date(record.getNextReviewTime()!);
            nextReview.setDate(nextReview.getDate() + 3);
            record.setNextReviewTime(nextReview);
            await this.dbManager.updateLearningRecord(record);
          }
        }
      }
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
    }
  }

  

  private calculateScore(session: TestSession): number {
    const correctCount = session.statistics.correctAnswers;
    const totalQuestions = session.statistics.totalQuestions;

    if (totalQuestions === 0) return 0;

    let score = (correctCount / totalQuestions) * 100;

    const timeBonus = this.calculateTimeBonus(session);
    score += timeBonus;

    const difficultyBonus = this.calculateDifficultyBonus(session.difficulty);
    score *= difficultyBonus;

    return Math.max(0, Math.min(100, Math.round(score)));
  }

  

  private calculateGrade(score: number): string {
    if (score >= 90) return 'A';
    if (score >= 80) return 'B';
    if (score >= 70) return 'C';
    if (score >= 60) return 'D';
    return 'F';
  }

  

  private async saveTestRecord(session: TestSession, score: number, grade: string): Promise<number> {
    try {
      return Date.now();

    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      return 0;
    }
  }

  

  private generateTestId(): string {
    return `test_${Date.now()}_${Math.random().toString(36).substr(2, 6)}`;
  }

  

  private generateQuestionId(): string {
    return `q_${Date.now()}_${Math.random().toString(36).substr(2, 8)}`;
  }

  

  private async getSimilarWordsForMatching(word: Word): Promise<Word[]> {
    try {
      return [];
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      return [];
    }
  }

  

  private getCommonSpellingErrors(word: string): string[] {
    const errors: string[] = [];

    const patterns = [
      (w: string) => w.replace(/([aeiou])\1/g, '$1'),
      (w: string) => w.replace(/([b-df-hj-np-tv-z])\1/g, '$1'),

      (w: string) => w.replace(/([aeiou])(?![aeiou])/g, '$1$1'),
      (w: string) => w.replace(/([b-df-hj-np-tv-z])(?![b-df-hj-np-tv-z])/g, '$1$1'),

      (w: string) => w.replace(/[ie]/g, (m) => m === 'i' ? 'e' : 'i'),
      (w: string) => w.replace(/[ck]/g, (m) => m === 'c' ? 'k' : 'c'),
    ];

    for (const pattern of patterns) {
      const error = pattern(word);
      if (error !== word && !errors.includes(error)) {
        errors.push(error);
      }
    }

    return errors.slice(0, 3);
  }

  

  private generateRandomSpellingError(word: string): string {
    if (word.length <= 2) return word + 'x';

    const operations = ['insert', 'delete', 'replace', 'swap'];
    const operation = operations[Math.floor(Math.random() * operations.length)];

    let result = word;
    const pos = Math.floor(Math.random() * word.length);

    switch (operation) {
      case 'insert':
        const randomChar = String.fromCharCode(97 + Math.floor(Math.random() * 26));
        result = word.slice(0, pos) + randomChar + word.slice(pos);
        break;

      case 'delete':
        result = word.slice(0, pos) + word.slice(pos + 1);
        break;

      case 'replace':
        const newChar = String.fromCharCode(97 + Math.floor(Math.random() * 26));
        result = word.slice(0, pos) + newChar + word.slice(pos + 1);
        break;

      case 'swap':
        if (pos < word.length - 1) {
          const chars = word.split('');
          let temp=chars[pos];
          chars[pos]=chars[pos + 1];
          chars[pos + 1]=temp;
          result = chars.join('');
        }
        break;
    }

    return result;
  }

  

  private generateFakeTranslation(word: Word): string {
    const translations = word.getTranslation().split('；');
    if (translations.length > 1) {
      return translations[1];
    }

    const fakeMeanings = [
      '奔跑', '跳跃', '思考', '学习', '工作', '生活', '梦想', '希望', '爱情', '友谊',
      '成功', '失败', '快乐', '悲伤', '开始', '结束', '前进', '后退', '上升', '下降'
    ];

    return fakeMeanings[Math.floor(Math.random() * fakeMeanings.length)];
  }

  

  private getSimilarSoundWords(word: string): string[] {
    const soundMap: Record<string, string[]> = {
      'cat': ['bat', 'rat', 'hat', 'mat'],
      'dog': ['log', 'fog', 'bog', 'hog'],
      'run': ['fun', 'sun', 'bun', 'gun'],
    };

    return soundMap[word.toLowerCase()] || [];
  }

  

  private generateRandomWord(originalWord: Word): string {
    const randomWords = [
      'apple', 'banana', 'cherry', 'date', 'elderberry',
      'fig', 'grape', 'honeydew', 'kiwi', 'lemon'
    ];

    let randomWord:string;
    do {
      randomWord = randomWords[Math.floor(Math.random() * randomWords.length)];
    } while (randomWord === originalWord.getWord().toLowerCase());

    return randomWord;
  }

  

 


  

  private calculateWordDifficulty(word: Word): number {
    let difficulty = 1;

    const wordLength = word.getWord().length;
    if (wordLength > 10) difficulty += 2;
    else if (wordLength > 6) difficulty += 1;


    return Math.min(5, difficulty);
  }

  

  private generateSpellingHint(word: Word): string {
    const wordText = word.getWord();

    if (wordText.length <= 4) {
      return `单词较短，只有 ${wordText.length} 个字母`;
    }

    return `以 "${wordText[0].toUpperCase()}" 开头，共 ${wordText.length} 个字母`;
  }

  

  private getAnswerExplanation(question: TestQuestion, answer: string, isCorrect: boolean): string {
    if (isCorrect) {
      return "回答正确！";
    }

    return `正确答案是：${question.correctAnswer}`;
  }

  

  private getTestReviewRecommendation(isCorrect: boolean): string {
    if (isCorrect) {
      return "掌握得很好！可以适当延长复习间隔。";
    } else {
      return "需要加强记忆，建议明天再复习一次。";
    }
  }

  

  private calculateTimeBonus(session: TestSession): number {
    const timeSpent = session.statistics.timeSpent;
    const totalQuestions = session.statistics.totalQuestions;

    const averageTimePerQuestion = 30;
    const expectedTime = totalQuestions * averageTimePerQuestion;

    if (timeSpent <= expectedTime * 0.5) {
      return 5;
    } else if (timeSpent <= expectedTime * 0.8) {
      return 3;
    } else if (timeSpent >= expectedTime * 1.5) {
      return -2;
    }

    return 0;
  }

  

  private calculateDifficultyBonus(difficulty: 'easy' | 'medium' | 'hard'): number {
    switch (difficulty) {
      case 'easy': return 0.9;
      case 'medium': return 1.0;
      case 'hard': return 1.1;
      default: return 1.0;
    }
  }

  

  private checkTestAchievements(session: TestSession, score: number): string[] {
    const achievements: string[] = [];

    if (score === 100) {
      achievements.push("满分学霸");
    }

    if (session.statistics.correctAnswers === session.statistics.totalQuestions) {
      achievements.push("全对王者");
    }

    if (session.statistics.timeSpent < session.statistics.totalQuestions * 15) {
      achievements.push("快速答题手");
    }

    return achievements;
  }

  

  private generateTestRecommendations(session: TestSession, score: number): string[] {
    const recommendations: string[] = [];

    if (score < 60) {
      recommendations.push("基础需要加强，建议从简单的单词开始复习");
    } else if (score < 80) {
      recommendations.push("表现良好，建议巩固薄弱环节");
    } else if (score >= 90) {
      recommendations.push("表现优秀，可以挑战更高难度的测试");
    }

    const errorRate = session.statistics.incorrectAnswers / session.statistics.totalQuestions;
    if (errorRate > 0.5) {
      recommendations.push("错误率较高，建议放慢学习节奏");
    }

    return recommendations;
  }

  

  private determineBestTestType(learningStats: LearningStats): TestType {

    const types = [TestType.SPELLING, TestType.MATCHING, TestType.LISTENING];
    return types[Math.floor(Math.random() * types.length)];
  }

  

  private determineAppropriateDifficulty(learningStats: LearningStats): 'easy' | 'medium' | 'hard' {
    if (learningStats.avgFamiliarity < 2) {
      return 'easy';
    } else if (learningStats.avgFamiliarity < 3.5) {
      return 'medium';
    } else {
      return 'hard';
    }
  }

  

  private determineOptimalQuestionCount(learningStats: LearningStats): number {
    const baseCount = 10;

    if (learningStats.learnedWords < 50) {
      return Math.min(baseCount, learningStats.learnedWords);
    } else if (learningStats.learnedWords < 200) {
      return 15;
    } else {
      return 20;
    }
  }

  

  private getPeriodStartDate(period: 'week' | 'month' | 'year', endDate: Date): Date {
    const startDate = new Date(endDate);

    switch (period) {
      case 'week':
        startDate.setDate(startDate.getDate() - 7);
        break;
      case 'month':
        startDate.setMonth(startDate.getMonth() - 1);
        break;
      case 'year':
        startDate.setFullYear(startDate.getFullYear() - 1);
        break;
    }

    return startDate;
  }

  

  private shuffleArray<T>(array: T[]): T[] {
    const newArray = [...array];
    for (let i = newArray.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      let temp=newArray[i];
      newArray[i]=newArray[j];
      newArray[j]=temp;
    }
    return newArray;
  }
}




export interface TestSession {
  testId: string;
  userId: string;
  bookId: number;
  testType: TestType;
  difficulty: 'easy' | 'medium' | 'hard';
  questions: TestQuestion[];
  currentQuestionIndex: number;
  startTime: Date;
  endTime?: Date;
  answers: (TestAnswer | null)[];
  isCompleted: boolean;
  statistics: TestSessionStatistics;
}



export interface TestQuestion {
  questionId: string;
  wordId: string;
  questionType: TestType;
  questionText: string;
  questionContent: string;
  correctAnswer: string;
  options?: string[];
  difficulty: number;
  hint?: string;
}



export interface TestAnswer {
  answer: string | number | boolean | string[];
  isCorrect: boolean;
  submittedAt: Date;
}



export interface TestSessionStatistics {
  totalQuestions: number;
  answeredQuestions: number;
  correctAnswers: number;
  incorrectAnswers: number;
  timeSpent: number;
}



export interface TestAnswerResult {
  testId: string;
  questionIndex: number;
  isCorrect: boolean;
  correctAnswer?: string;
  explanation?: string;
  nextReviewRecommendation?: string;
  error?: string;
}



export interface TestResult {
  testId: string;
  userId: string;
  bookId: number;
  testType: TestType;
  difficulty: 'easy' | 'medium' | 'hard';
  startTime: Date;
  endTime: Date;
  statistics: TestSessionStatistics;
  score: number;
  grade: string;
  recordId?: number;
  achievements?: string[];
  recommendations?: string[];
  error?: string;
}



export interface TestHistoryItem {
  testId: string;
  testType: TestType;
  score: number;
  grade: string;
  testDate: Date;
  totalQuestions: number;
  correctAnswers: number;
  timeSpent: number;
}



export interface TestStatistics {
  period: 'week' | 'month' | 'year';
  startDate: Date;
  endDate: Date;
  totalTests: number;
  averageScore: number;
  bestScore: number;
  weakestTestType?: TestType | null;
  improvementTrend: number;
  testCountByType?: Record<TestType, number>;
}



export interface WrongAnswer {
  wordId: string;
  word: string;
  translation: string;
  testType: TestType;
  userAnswer: string;
  correctAnswer: string;
  testDate: Date;
  timesWrong: number;
}

export default TestService;