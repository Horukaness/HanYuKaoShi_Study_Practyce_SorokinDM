import '../lessons/exercise_answer.dart';
import '../lessons/exercise_result.dart';
import '../lessons/exercise_type.dart';
import 'hsk1_reading.dart';

enum ReadingAnswerFilter {
  all('Все'),
  wrong('Ошибки'),
  unanswered('Без ответа');

  const ReadingAnswerFilter(this.label);
  final String label;
}

class ReadingResultQuestion {
  const ReadingResultQuestion({
    required this.number,
    required this.answer,
    required this.id,
    required this.part,
    required this.options,
  });

  final int number;
  final ExerciseAnswer answer;
  final String? id;
  final int? part;
  final List<String>? options;

  bool get unanswered =>
      answer.unanswered ?? answer.selectedAnswer == 'Нет ответа';
  bool get correct => !unanswered && answer.isCorrect;
  bool get canReview =>
      !correct &&
      id != null &&
      id!.isNotEmpty &&
      options != null &&
      options!.length >= 2 &&
      options!.toSet().length == options!.length &&
      options!.where((option) => option == answer.correctAnswer).length == 1;

  bool matches(ReadingAnswerFilter filter) => switch (filter) {
    ReadingAnswerFilter.all => true,
    ReadingAnswerFilter.wrong => !correct && !unanswered,
    ReadingAnswerFilter.unanswered => unanswered,
  };
}

class ReadingPartScore {
  ReadingPartScore(this.part, List<ReadingResultQuestion> questions)
    : total = questions.length,
      correct = questions.where((q) => q.correct).length,
      unanswered = questions.where((q) => q.unanswered).length;
  final int? part;
  final int total;
  final int correct;
  final int unanswered;
  int get wrong => total - correct - unanswered;
}

class ReadingResultAnalysis {
  ReadingResultAnalysis(ExerciseResult result) {
    if (!{
      ExerciseType.readingExam,
      ExerciseType.mockExam,
      ExerciseType.examSection,
    }.contains(result.exerciseType)) {
      throw ArgumentError('Нужен результат экзамена');
    }
    final entries = <ReadingResultQuestion>[];
    for (var index = 0; index < result.answerDetails.length; index++) {
      final answer = result.answerDetails[index];
      final legacy =
          result.contentVersion == hsk1ReadingVersion &&
              index < hsk1ReadingQuestions.length
          ? hsk1ReadingQuestions[index]
          : null;
      final matchesLegacy =
          legacy != null &&
          answer.question == '${legacy.instruction}\n${legacy.prompt}' &&
          answer.correctAnswer == legacy.options[legacy.correctIndex];
      entries.add(
        ReadingResultQuestion(
          number: index + 1,
          answer: answer,
          id: answer.questionId ?? (matchesLegacy ? legacy.id : null),
          part: answer.part ?? (matchesLegacy ? legacy.part : null),
          options: answer.options ?? (matchesLegacy ? legacy.options : null),
        ),
      );
    }
    questions = List.unmodifiable(entries);
  }

  late final List<ReadingResultQuestion> questions;
  List<ReadingResultQuestion> filter(ReadingAnswerFilter filter) =>
      questions.where((q) => q.matches(filter)).toList();
  List<ReadingResultQuestion> get mistakes =>
      questions.where((q) => !q.correct).toList();
  List<ReadingResultQuestion> get reviewableMistakes => mistakes
      .where(
        (q) =>
            q.canReview &&
            questions.where((other) => other.id == q.id).length == 1,
      )
      .toList();
  List<ReadingPartScore> get parts {
    final known = questions.map((q) => q.part).whereType<int>().toSet().toList()
      ..sort();
    return [
      for (final part in known)
        ReadingPartScore(part, questions.where((q) => q.part == part).toList()),
      if (questions.any((q) => q.part == null))
        ReadingPartScore(null, questions.where((q) => q.part == null).toList()),
    ];
  }
}
