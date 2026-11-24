class MatchingExercise {
  const MatchingExercise({
    required this.id,
    required this.questions,
    required this.answerOptions,
  });

  final String id;
  final List<MatchingQuestion> questions;
  final List<String> answerOptions;

  bool isComplete(Map<int, String> answers) =>
      answers.length == questions.length &&
      answers.values.toSet().length == questions.length &&
      List.generate(
        questions.length,
        (index) => index,
      ).every((index) => answerOptions.contains(answers[index]));
}

class MatchingQuestion {
  const MatchingQuestion({
    required this.text,
    required this.correctAnswer,
    required this.explanation,
  });

  final String text;
  final String correctAnswer;
  final String explanation;
}
