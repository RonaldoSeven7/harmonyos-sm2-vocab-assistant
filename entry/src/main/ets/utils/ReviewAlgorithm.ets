import { DateUtils } from './DateUtils';
import { NextReviewCalculation,ReviewWordItem,PrioritizedReviewWordItem,WordGroups,
  ReviewQueue,ReviewStrategy,ReviewRecommendation,
  weightedReviewWordItem } from '../interfaces/ReviewAlgorithm';

const TAG: string = 'ReviewAlgorithm';



export class ReviewAlgorithm {

  private static readonly INTERVAL_MAP: Map<number, number[]> = new Map([
    [1, [1, 1, 2, 3, 5]],
    [2, [1, 2, 4, 7, 10]],
    [3, [2, 4, 7, 14, 21]],
    [4, [3, 7, 14, 30, 45]],
    [5, [7, 14, 30, 60, 90]]
  ]);

  

  static calculateNextReviewTime(
    currentFamiliarity: number,
    reviewCount: number,
    lastReviewTime: Date,
    performance: number = 0.5
  ): NextReviewCalculation {

    try {
      const familiarity = Math.max(1, Math.min(5, currentFamiliarity));
      const count = Math.max(0, Math.min(4, reviewCount));
      const perf = Math.max(0, Math.min(1, performance));

      const intervals = ReviewAlgorithm.INTERVAL_MAP.get(familiarity) || [1, 1, 2, 3, 5];
      let baseInterval = intervals[count];

      let adjustmentFactor = 1.0;

      if (perf >= 0.9) {
        adjustmentFactor = 1.5;
      } else if (perf >= 0.7) {
        adjustmentFactor = 1.2;
      } else if (perf <= 0.3) {
        adjustmentFactor = 0.5;
      } else if (perf <= 0.5) {
        adjustmentFactor = 0.8;
      }

      const finalInterval = Math.round(baseInterval * adjustmentFactor);

      const safeInterval = Math.max(0.5, Math.min(90, finalInterval));

      const nextTime = DateUtils.addDays(lastReviewTime, safeInterval);

      const confidence = ReviewAlgorithm.calculateConfidence(familiarity, count, perf);


      return {
        nextReviewTime: nextTime,
        daysInterval: safeInterval,
        confidence: confidence,
        recommendation: ReviewAlgorithm.getReviewRecommendation(familiarity, count, perf)
      };

    } catch (error) {
      const defaultTime = DateUtils.addDays(new Date(), 1);
      return {
        nextReviewTime: defaultTime,
        daysInterval: 1,
        confidence: 0.5,
        recommendation: 'default'
      };
    }
  }

  

  static updateFamiliarity(
    currentFamiliarity: number,
    isKnown: boolean,
    responseTime: number,
    history: number[] = []
  ): number {

    try {
      let newFamiliarity = currentFamiliarity;

      if (isKnown) {
        let increment = 1.0;

        if (responseTime < 2) {
          increment = 1.5;
        } else if (responseTime < 5) {
          increment = 1.2;
        } else if (responseTime > 10) {
          increment = 0.8;
        }

        if (history.length > 0) {
          const recentAccuracy = ReviewAlgorithm.calculateRecentAccuracy(history);
          if (recentAccuracy >= 0.8) {
            increment *= 1.2;
          } else if (recentAccuracy <= 0.4) {
            increment *= 0.8;
          }
        }

        newFamiliarity += increment;

      } else {
        let decrement = 1.0;

        if (currentFamiliarity <= 2) {
          decrement = 0.5;
        } else if (currentFamiliarity >= 4) {
          decrement = 1.5;
        }

        if (history.length > 0) {
          const recentAccuracy = ReviewAlgorithm.calculateRecentAccuracy(history);
          if (recentAccuracy >= 0.8) {
            decrement *= 1.5;
          }
        }

        newFamiliarity -= decrement;
      }

      const finalFamiliarity = Math.max(1.0, Math.min(5.0, newFamiliarity));
      const roundedFamiliarity = Math.round(finalFamiliarity * 10) / 10;


      return roundedFamiliarity;

    } catch (error) {
      return currentFamiliarity;
    }
  }

  

  static generateReviewQueue(
    wordItems: ReviewWordItem[],
    dailyGoal: number,
    strategy: ReviewStrategy = 'balanced'
  ): ReviewQueue {

    try {
      const now = new Date();

      const dueWords = wordItems.filter(word => {
        if (!word.nextReviewTime) return true;
        return word.nextReviewTime <= now;
      });

      const prioritizedWords = dueWords.map(word => {
        const priority = ReviewAlgorithm.calculateWordPriority(word, now);
        return {
          wordId: word.wordId,
          word: word.word,
          translation: word.translation,
          familiarity: word.familiarity,
          reviewCount: word.reviewCount,
          lastReviewTime: word.lastReviewTime,
          nextReviewTime: word.nextReviewTime,
          history: word.history,
          status: word.status,
          priority:priority } as PrioritizedReviewWordItem;
      });

      let selectedWords: ReviewWordItem[];

      switch (strategy) {
        case 'weak_first':
          selectedWords = ReviewAlgorithm.selectWeakFirst(prioritizedWords, dailyGoal);
          break;

        case 'urgent_first':
          selectedWords = ReviewAlgorithm.selectUrgentFirst(prioritizedWords, dailyGoal);
          break;

        case 'random':
          selectedWords = ReviewAlgorithm.selectRandom(prioritizedWords, dailyGoal);
          break;

        case 'balanced':
        default:
          selectedWords = ReviewAlgorithm.selectBalanced(prioritizedWords, dailyGoal);
          break;
      }

      const shuffledWords = ReviewAlgorithm.shuffleArray(selectedWords);


      return {
        words: shuffledWords,
        totalDue: dueWords.length,
        selectedCount: shuffledWords.length,
        strategy: strategy,
        generatedAt: now
      };

    } catch (error) {
      return {
        words: [],
        totalDue: 0,
        selectedCount: 0,
        strategy: 'balanced',
        generatedAt: new Date()
      };
    }
  }

  

  private static calculateWordPriority(word: ReviewWordItem, now: Date): number {
    let priority = 0;

    if (word.nextReviewTime) {
      const overdueDays = DateUtils.getDaysBetween(word.nextReviewTime, now);
      priority += Math.max(0, overdueDays) * 10;
    }

    priority += (6 - word.familiarity) * 8;

    priority += Math.max(0, 10 - word.reviewCount) * 3;

    if (word.history && word.history.length > 0) {
      const recentAccuracy = ReviewAlgorithm.calculateRecentAccuracy(word.history);
      priority += (1 - recentAccuracy) * 12;
    }

    if (word.lastReviewTime) {
      const daysSinceLastReview = DateUtils.getDaysBetween(word.lastReviewTime, now);
      if (daysSinceLastReview > 30) {
        priority += 15;
      } else if (daysSinceLastReview > 7) {
        priority += 8;
      }
    }

    return priority;
  }

  

  private static calculateRecentAccuracy(history: number[]): number {
    if (history.length === 0) return 0.5;

    const recentCount = Math.min(5, history.length);
    const recentHistory = history.slice(-recentCount);
    const correctCount = recentHistory.filter(score => score >= 0.7).length;

    return correctCount / recentCount;
  }

  

  private static calculateConfidence(
    familiarity: number,
    reviewCount: number,
    performance: number
  ): number {
    let confidence = 0.5;

    const familiarityConfidence = (familiarity - 1) / 4 * 0.4;

    const countConfidence = Math.min(1, reviewCount / 5) * 0.3;

    const performanceConfidence = performance * 0.3;

    confidence = familiarityConfidence + countConfidence + performanceConfidence;

    return Math.min(1, Math.max(0, confidence));
  }

  

  private static getReviewRecommendation(
    familiarity: number,
    reviewCount: number,
    performance: number
  ): ReviewRecommendation {
    if (familiarity <= 2) {
      return 'need_focus';
    } else if (performance <= 0.4) {
      return 'more_review';
    } else if (familiarity >= 4 && performance >= 0.8) {
      return 'reduce_frequency';
    } else {
      return 'maintain';
    }
  }

  

  private static selectBalanced(
    words: PrioritizedReviewWordItem[],
    goal: number
  ): ReviewWordItem[] {
    const groups: WordGroups = {
      weak: [],
      medium: [],
      strong: []
    };

    for (const word of words) {
      if (word.familiarity <= 2) groups.weak.push(word);
      else if (word.familiarity === 3) groups.medium.push(word);
      else groups.strong.push(word);
    }

    const weakCount = Math.min(groups.weak.length, Math.ceil(goal * 0.5));
    const mediumCount = Math.min(groups.medium.length, Math.ceil(goal * 0.3));
    const strongCount = Math.min(groups.strong.length, Math.ceil(goal * 0.2));

    const selectedWords: ReviewWordItem[] = [];

    selectedWords.push(
      ...groups.weak.sort((a, b) => b.priority - a.priority).slice(0, weakCount),
      ...groups.medium.sort((a, b) => b.priority - a.priority).slice(0, mediumCount),
      ...groups.strong.sort((a, b) => b.priority - a.priority).slice(0, strongCount)
    );

    if (selectedWords.length < goal) {
      const remaining = words
        .filter(word => !selectedWords.includes(word))
        .sort((a, b) => b.priority - a.priority)
        .slice(0, goal - selectedWords.length);

      selectedWords.push(...remaining);
    }

    return selectedWords;
  }

  

  private static selectWeakFirst(
    words: PrioritizedReviewWordItem[],
    goal: number
  ): ReviewWordItem[] {
    const weakWords = words
      .filter(word => word.familiarity <= 2)
      .sort((a, b) => b.priority - a.priority)
      .slice(0, goal);

    let selectedWords: ReviewWordItem[] = weakWords;

    if (selectedWords.length < goal) {
      const mediumWords = words
        .filter(word => word.familiarity === 3 && !selectedWords.includes(word))
        .sort((a, b) => b.priority - a.priority)
        .slice(0, goal - selectedWords.length);

      selectedWords.push(...mediumWords);
    }

    return selectedWords;
  }

  

  private static selectUrgentFirst(
    words: PrioritizedReviewWordItem[],
    goal: number
  ): ReviewWordItem[] {
    return words
      .sort((a, b) => b.priority - a.priority)
      .slice(0, goal);
  }

  

  private static selectRandom(
    words: PrioritizedReviewWordItem[],
    goal: number
  ): ReviewWordItem[] {
    const weightedWords:weightedReviewWordItem[] = words.map(word => ({
      word,
      weight: word.priority + 1
    } as weightedReviewWordItem));

    const selected: ReviewWordItem[] = [];
    let totalWeight = weightedWords.reduce((sum, item) => sum + item.weight, 0);

    while (selected.length < goal && weightedWords.length > 0) {
      let random = Math.random() * totalWeight;

      for (let i = 0; i < weightedWords.length; i++) {
        random -= weightedWords[i].weight;
        if (random <= 0) {
          selected.push(weightedWords[i].word);
          totalWeight -= weightedWords[i].weight;
          weightedWords.splice(i, 1);
          break;
        }
      }
    }

    return selected;
  }

  

  private static shuffleArray<T>(array: T[]): T[] {
    const newArray = [...array];
    for (let i = newArray.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      const temp = newArray[i];
      newArray[i] = newArray[j];
      newArray[j] = temp;
    }
    return newArray;
  }

  

  static predictRetentionRate(
    familiarity: number,
    daysSinceLastReview: number
  ): number {
    const halfLife = ReviewAlgorithm.getHalfLife(familiarity);
    const retention = Math.pow(0.5, daysSinceLastReview / halfLife);

    return Math.max(0, Math.min(1, retention));
  }

  

  private static getHalfLife(familiarity: number): number {
    const halfLifeMap: Record<number, number> = {
      1: 0.5,
      2: 1,
      3: 3,
      4: 7,
      5: 30
    };

    return halfLifeMap[familiarity] || 1;
  }
}


export default ReviewAlgorithm;