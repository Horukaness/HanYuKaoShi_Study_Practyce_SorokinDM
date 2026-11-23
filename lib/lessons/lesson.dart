import 'fill_blank_exercise.dart';

class Lesson {
  const Lesson({
    required this.id,
    required this.hskLevel,
    required this.title,
    required this.theory,
    required this.wordIds,
    required this.exercise,
    required this.contentVersion,
  });

  final String id;
  final int hskLevel;
  final String title;
  final List<String> theory;
  final List<String> wordIds;
  final FillBlankExercise exercise;
  final String contentVersion;
}
