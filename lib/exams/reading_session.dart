import 'package:uuid/uuid.dart';

import '../lessons/exercise_answer.dart';
import '../lessons/exercise_result.dart';
import '../lessons/exercise_type.dart';
import 'hsk1_reading.dart';

class ReadingSession {
  ReadingSession({DateTime? startedAt})
    : deadline = (startedAt ?? DateTime.now()).toUtc().add(hsk1ReadingDuration);

  final DateTime deadline;
  final _answers = <String, int>{};
  ExerciseResult? _result;

  int get answeredCount => _answers.length;
  int? answerFor(String id) => _answers[id];
  bool get isFinished => _result != null;

  Duration remaining(DateTime now) {
    final value = deadline.difference(now.toUtc());
    return value.isNegative ? Duration.zero : value;
  }

  void select(String id, int option, DateTime now) {
    if (isFinished || remaining(now) == Duration.zero) return;
    final question = hsk1ReadingQuestions.firstWhere((item) => item.id == id);
    if (option < 0 || option >= question.options.length) {
      throw RangeError.index(option, question.options);
    }
    _answers[id] = option;
  }

  ExerciseResult finish(DateTime now) {
    if (_result != null) return _result!;
    final answers = [
      for (final question in hsk1ReadingQuestions)
        ExerciseAnswer(
          question: '${question.instruction}\n${question.prompt}',
          selectedAnswer: _answers.containsKey(question.id)
              ? question.options[_answers[question.id]!]
              : 'Нет ответа',
          correctAnswer: question.options[question.correctIndex],
          explanation: question.explanation,
        ),
    ];
    return _result = ExerciseResult(
      id: const Uuid().v4(),
      lessonId: hsk1ReadingId,
      exerciseId: hsk1ReadingId,
      contentVersion: hsk1ReadingVersion,
      selectedAnswer: answers.map((item) => item.selectedAnswer).join('\n'),
      correctAnswer: answers.map((item) => item.correctAnswer).join('\n'),
      completedAt: (now.isAfter(deadline) ? deadline : now).toUtc(),
      exerciseType: ExerciseType.readingExam,
      answers: List.unmodifiable(answers),
    );
  }
}
