abstract class ScoringStrategy {
  int calculateScore(int correctAnswers, int wrongAnswers);
}

class EasyScoringStrategy implements ScoringStrategy {
  @override
  int calculateScore(int correctAnswers, int wrongAnswers) {
    return correctAnswers * 10;
  }
}

class MediumScoringStrategy implements ScoringStrategy {
  @override
  int calculateScore(int correctAnswers, int wrongAnswers) {
    return correctAnswers * 20;
  }
}

class HardScoringStrategy implements ScoringStrategy {
  @override
  int calculateScore(int correctAnswers, int wrongAnswers) {
    int score = (correctAnswers * 30) - (wrongAnswers * 10);
    return score < 0 ? 0 : score;
  }
}
