/** A reference page to read before attempting an exercise. */
export interface LearningResource {
  title: string;
  url: string;
  description: string;
  usage?: string;
}

export interface ExerciseLearning {
  learn: LearningResource[];
  review: LearningResource[];
}
