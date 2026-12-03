import 'package:uuid/uuid.dart';

import 'exercise_answer.dart';
import 'exercise_type.dart';
import 'lesson.dart';
import 'attempt_kind.dart';

class ExerciseResult {
  const ExerciseResult({
    required this.id,
    required this.lessonId,
    required this.exerciseId,
    required this.contentVersion,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.completedAt,
    this.exerciseType = ExerciseType.fillBlank,
    this.answers = const [],
  });

  factory ExerciseResult.forAnswer(Lesson lesson, String answer) {
    if (!lesson.exercise.options.contains(answer)) {
      throw ArgumentError.value(answer, 'answer');
    }
    return ExerciseResult.fromAnswers(
      lesson: lesson,
      exerciseId: lesson.exercise.id,
      exerciseType: ExerciseType.fillBlank,
      answers: [
        ExerciseAnswer(
          question: lesson.exercise.sentence,
          selectedAnswer: answer,
          correctAnswer: lesson.exercise.correctAnswer,
          explanation: lesson.exercise.explanation,
        ),
      ],
    );
  }

  factory ExerciseResult.fromAnswers({
    required Lesson lesson,
    required String exerciseId,
    required ExerciseType exerciseType,
    required List<ExerciseAnswer> answers,
  }) {
    if (answers.isEmpty || !lesson.exerciseIds.contains(exerciseId)) {
      throw ArgumentError('Упражнение или ответы не соответствуют уроку');
    }
    return ExerciseResult(
      id: const Uuid().v4(),
      lessonId: lesson.id,
      exerciseId: exerciseId,
      contentVersion: lesson.contentVersion,
      selectedAnswer: answers.map((answer) => answer.selectedAnswer).join('\n'),
      correctAnswer: answers.map((answer) => answer.correctAnswer).join('\n'),
      completedAt: DateTime.now().toUtc(),
      exerciseType: exerciseType,
      answers: List.unmodifiable(answers),
    );
  }

  final String id;
  final String lessonId;
  final String exerciseId;
  final String contentVersion;
  final String selectedAnswer;
  final String correctAnswer;
  final DateTime completedAt;
  final ExerciseType exerciseType;
  final List<ExerciseAnswer> answers;
  AttemptKind get kind => AttemptKind.forType(exerciseType);

  bool get isCorrect => correctAnswers == totalQuestions;
  int get correctAnswers => answers.isEmpty
      ? (selectedAnswer == correctAnswer ? 1 : 0)
      : answers.where((answer) => answer.isCorrect).length;
  int get totalQuestions => answers.isEmpty ? 1 : answers.length;
  List<ExerciseAnswer> get answerDetails => answers.isNotEmpty
      ? answers
      : [
          ExerciseAnswer(
            question: 'Ответ на задание',
            selectedAnswer: selectedAnswer,
            correctAnswer: correctAnswer,
          ),
        ];
}
