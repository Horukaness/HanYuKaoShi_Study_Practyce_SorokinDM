class FillBlankExercise {
  const FillBlankExercise({
    required this.id,
    required this.prompt,
    required this.sentence,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
  });

  final String id;
  final String prompt;
  final String sentence;
  final List<String> options;
  final String correctAnswer;
  final String explanation;

  bool isCorrect(String answer) => answer == correctAnswer;

  String get completedSentence => sentence.replaceFirst('___', correctAnswer);
}
