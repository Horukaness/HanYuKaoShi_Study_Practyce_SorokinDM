class PinyinWritingExercise {
  const PinyinWritingExercise({
    required this.id,
    required this.sentence,
    required this.pinyin,
    required this.correctAnswer,
    required this.explanation,
  });

  final String id;
  final String sentence;
  final String pinyin;
  final String correctAnswer;
  final String explanation;
}
