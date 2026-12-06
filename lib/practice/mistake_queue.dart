import 'package:uuid/uuid.dart';

import '../lessons/exercise_answer.dart';
import '../lessons/exercise_result.dart';
import '../lessons/exercise_type.dart';
import '../lessons/local_lessons.dart';

String normalizeReviewAnswer(String value) => value
    .trim()
    .toLowerCase()
    .replaceAll(RegExp(r'\s+'), '')
    .replaceAll(RegExp(r'[。！？.!?]+$'), '');

class MistakeEntry {
  const MistakeEntry({
    required this.source,
    required this.answer,
    required this.mastered,
  });

  final ExerciseResult source;
  final ExerciseAnswer answer;
  final bool mastered;

  String get prompt {
    if (source.exerciseType == ExerciseType.fillBlank) {
      for (final lesson in localLessons) {
        if (lesson.id == source.lessonId &&
            lesson.contentVersion == source.contentVersion &&
            lesson.exercise.id == source.exerciseId) {
          return lesson.exercise.sentence;
        }
      }
      if (answer.correctAnswer.isNotEmpty) {
        return answer.question.replaceFirst(answer.correctAnswer, '___');
      }
    }
    return answer.question;
  }

  ExerciseResult correct(String value) {
    final accepted =
        normalizeReviewAnswer(value) ==
        normalizeReviewAnswer(answer.correctAnswer);
    return ExerciseResult(
      id: const Uuid().v4(),
      lessonId: source.lessonId,
      exerciseId: source.exerciseId,
      contentVersion: source.contentVersion,
      selectedAnswer: value,
      correctAnswer: answer.correctAnswer,
      completedAt: DateTime.now().toUtc(),
      exerciseType: ExerciseType.mistakeReview,
      answers: [
        ExerciseAnswer(
          question: answer.question,
          selectedAnswer: value,
          correctAnswer: answer.correctAnswer,
          explanation: answer.explanation,
          sourceResultId: source.id,
          accepted: accepted,
        ),
      ],
    );
  }
}

List<MistakeEntry> buildMistakeQueue(List<ExerciseResult> newestFirst) {
  final corrected = <(String, String)>{};
  for (final result in newestFirst.where(
    (result) => result.exerciseType == ExerciseType.mistakeReview,
  )) {
    for (final answer in result.answerDetails) {
      if (answer.isCorrect && answer.sourceResultId != null) {
        corrected.add((answer.sourceResultId!, answer.question));
      }
    }
  }
  final seen = <(String, String, String, String)>{};
  final entries = <MistakeEntry>[];
  for (final result in newestFirst.where(
    (result) =>
        result.exerciseType != ExerciseType.mistakeReview &&
        result.exerciseType != ExerciseType.readingExam &&
        result.exerciseType != ExerciseType.mockExam &&
        result.exerciseType != ExerciseType.examSection,
  )) {
    for (final answer in result.answerDetails) {
      final key = (
        result.lessonId,
        result.exerciseId,
        result.contentVersion,
        result.exerciseType == ExerciseType.fillBlank ? '' : answer.question,
      );
      if (!seen.add(key) || answer.isCorrect) continue;
      entries.add(
        MistakeEntry(
          source: result,
          answer: answer,
          mastered: corrected.contains((result.id, answer.question)),
        ),
      );
    }
  }
  return entries;
}
