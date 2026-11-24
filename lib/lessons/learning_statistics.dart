class LearningStatistics {
  const LearningStatistics({
    required this.attempts,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.studyDays,
  });

  final int attempts;
  final int correctAnswers;
  final int totalQuestions;
  final int studyDays;

  double get accuracy =>
      totalQuestions == 0 ? 0 : correctAnswers / totalQuestions;
}
