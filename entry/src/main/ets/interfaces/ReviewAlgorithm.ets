import { LearningStatus } from "../constants/AppConstants1";



export interface NextReviewCalculation {
  nextReviewTime: Date;
  daysInterval: number;
  confidence: number;
  recommendation: ReviewRecommendation;
}



export interface ReviewWordItem {
  wordId: string;
  word: string;
  translation: string;
  familiarity: number;
  reviewCount: number;
  lastReviewTime: Date | null;
  nextReviewTime: Date | null;
  history: number[];
  status: LearningStatus;
}
export interface PrioritizedReviewWordItem extends ReviewWordItem {
  priority: number;
}
export interface weightedReviewWordItem {
  word:PrioritizedReviewWordItem;
  weight:number;
}



export interface ReviewQueue {
  words: ReviewWordItem[];
  totalDue: number;
  selectedCount: number;
  strategy: ReviewStrategy;
  generatedAt: Date;
}



export type ReviewStrategy = 'balanced' | 'weak_first' | 'urgent_first' | 'random';



export type ReviewRecommendation =
  | 'need_focus'
    | 'more_review'
    | 'reduce_frequency'
    | 'maintain'
    | 'default';


export interface WordGroups {
  weak: PrioritizedReviewWordItem[];
  medium: PrioritizedReviewWordItem[];
  strong: PrioritizedReviewWordItem[];
}
