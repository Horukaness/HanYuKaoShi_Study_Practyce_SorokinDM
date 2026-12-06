import 'dart:convert';

import 'package:drift/drift.dart';

import '../lessons/exercise_answer.dart';
import '../lessons/exercise_result.dart';
import '../lessons/exercise_type.dart';
import '../storage/app_database.dart';
import 'exam_correction.dart';
import 'reading_result_analysis.dart';

abstract interface class ExamReviewRepository {
  Stream<ExamReviewProgress> watchProgress(String sourceResultId);
  Future<bool> record(ExamCorrection correction);
}

class LocalExamReviewRepository implements ExamReviewRepository {
  LocalExamReviewRepository(this._database);
  final AppDatabase _database;

  @override
  Stream<ExamReviewProgress> watchProgress(String sourceResultId) {
    if (sourceResultId.isEmpty) {
      throw ArgumentError.value(sourceResultId, 'sourceResultId');
    }
    return _database
        .customSelect(
          'SELECT question_id, COUNT(*) AS attempts, MAX(is_correct) AS mastered FROM exam_corrections WHERE source_result_id = ? GROUP BY question_id',
          variables: [Variable.withString(sourceResultId)],
          readsFrom: {_database.examCorrections},
        )
        .watch()
        .map(
          (rows) => ExamReviewProgress(
            mastered: rows
                .where((row) => row.read<int>('mastered') == 1)
                .map((row) => row.read<String>('question_id'))
                .toSet(),
            attempts: rows.fold(
              0,
              (sum, row) => sum + row.read<int>('attempts'),
            ),
          ),
        );
  }

  @override
  Future<bool> record(ExamCorrection correction) async {
    if (correction.id.isEmpty ||
        correction.sourceResultId.isEmpty ||
        correction.questionId.isEmpty ||
        correction.selectedIndex < 0) {
      throw ArgumentError('Неверный ответ для повторения');
    }
    return _database.transaction(() async {
      final previous = await (_database.select(
        _database.examCorrections,
      )..where((row) => row.id.equals(correction.id))).getSingleOrNull();
      if (previous != null) {
        if (previous.sourceResultId != correction.sourceResultId ||
            previous.questionId != correction.questionId ||
            previous.selectedIndex != correction.selectedIndex) {
          throw StateError('Идентификатор повторения уже использован');
        }
        return previous.isCorrect;
      }
      final row =
          await (_database.select(_database.exerciseResults)
                ..where((row) => row.id.equals(correction.sourceResultId)))
              .getSingleOrNull();
      if (row == null ||
          !{
            ExerciseType.readingExam.name,
            ExerciseType.mockExam.name,
            ExerciseType.examSection.name,
          }.contains(row.exerciseType)) {
        throw StateError('Результат экзамена не найден');
      }
      final source = ExerciseResult(
        id: row.id,
        lessonId: row.lessonId,
        exerciseId: row.exerciseId,
        contentVersion: row.contentVersion,
        selectedAnswer: row.selectedAnswer,
        correctAnswer: row.correctAnswer,
        completedAt: row.completedAt,
        exerciseType: ExerciseType.values.byName(row.exerciseType),
        answers: (jsonDecode(row.answersJson) as List)
            .map(
              (json) => ExerciseAnswer.fromJson(json as Map<String, dynamic>),
            )
            .toList(),
      );
      final matches = ReadingResultAnalysis(source).reviewableMistakes
          .where((q) => q.id == correction.questionId)
          .toList();
      if (matches.length != 1) {
        throw StateError('Задание недоступно для повторения');
      }
      final question = matches.single;
      RangeError.checkValidIndex(correction.selectedIndex, question.options!);
      final correct =
          question.options![correction.selectedIndex] ==
          question.answer.correctAnswer;
      await _database
          .into(_database.examCorrections)
          .insert(
            ExamCorrectionsCompanion.insert(
              id: correction.id,
              sourceResultId: source.id,
              questionId: correction.questionId,
              selectedIndex: correction.selectedIndex,
              isCorrect: correct,
              answeredAt: correction.answeredAt.toUtc(),
            ),
          );
      return correct;
    });
  }
}
