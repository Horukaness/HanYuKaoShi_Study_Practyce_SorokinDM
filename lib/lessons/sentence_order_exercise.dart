class SentenceOrderExercise {
  const SentenceOrderExercise({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctOrder,
    required this.explanation,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final List<String> correctOrder;
  final String explanation;

  bool isComplete(List<int> selectedIndices) =>
      selectedIndices.length == correctOrder.length &&
      selectedIndices.toSet().length == selectedIndices.length &&
      selectedIndices.every((index) => index >= 0 && index < options.length);

  String get correctAnswer => correctOrder.join();
}
