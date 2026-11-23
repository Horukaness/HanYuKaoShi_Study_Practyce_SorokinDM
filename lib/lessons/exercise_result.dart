import 'package:uuid/uuid.dart';

import 'lesson.dart';

class ExerciseResult {
  const ExerciseResult({
    required this.id,
    required this.lessonId,
    required this.exerciseId,
    required this.contentVersion,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.completedAt,
  });

  factory ExerciseResult.forAnswer(Lesson lesson, String answer) {
    if (!lesson.exercise.options.contains(answer)) {
      throw ArgumentError.value(answer, 'answer');
    }
    return ExerciseResult(
      id: const Uuid().v4(),
      lessonId: lesson.id,
      exerciseId: lesson.exercise.id,
      contentVersion: lesson.contentVersion,
      selectedAnswer: answer,
      correctAnswer: lesson.exercise.correctAnswer,
      completedAt: DateTime.now().toUtc(),
    );
  }

  final String id;
  final String lessonId;
  final String exerciseId;
  final String contentVersion;
  final String selectedAnswer;
  final String correctAnswer;
  final DateTime completedAt;

  bool get isCorrect => selectedAnswer == correctAnswer;
  int get correctAnswers => isCorrect ? 1 : 0;
}
