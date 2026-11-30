import 'package:uuid/uuid.dart';

import '../lessons/exercise_answer.dart';
import '../lessons/exercise_result.dart';
import '../lessons/exercise_type.dart';
import 'hsk1_reading.dart';

class ReadingSession {
  ReadingSession({DateTime? startedAt})
    : id = const Uuid().v4(),
      deadline = (startedAt ?? DateTime.now()).toUtc().add(hsk1ReadingDuration);

  ReadingSession._({required this.id, required this.deadline});

  factory ReadingSession.fromJson(Map<String, dynamic> json) {
    if (json['version'] != 1 ||
        json['contentVersion'] != hsk1ReadingVersion ||
        json['id'] is! String ||
        (json['id'] as String).isEmpty ||
        json['deadline'] is! String ||
        json['answers'] is! Map ||
        json['questionIndex'] is! int ||
        (json['finishedAt'] != null && json['finishedAt'] is! String)) {
      throw const FormatException('Не удалось прочитать сохранённую попытку');
    }
    final session = ReadingSession._(
      id: json['id'] as String,
      deadline: DateTime.parse(json['deadline'] as String).toUtc(),
    );
    final index = json['questionIndex'] as int;
    if (index < 0 || index >= hsk1ReadingQuestions.length) {
      throw const FormatException('Неверный номер задания');
    }
    session.questionIndex = index;
    for (final entry in (json['answers'] as Map).entries) {
      final matches = hsk1ReadingQuestions.where((q) => q.id == entry.key);
      if (matches.isEmpty ||
          entry.value is! int ||
          entry.value < 0 ||
          entry.value >= matches.single.options.length) {
        throw const FormatException('Неверный сохранённый ответ');
      }
      session._answers[entry.key as String] = entry.value as int;
    }
    if (json['finishedAt'] != null) {
      final finishedAt = DateTime.parse(json['finishedAt'] as String).toUtc();
      if (finishedAt.isAfter(session.deadline) ||
          finishedAt.isBefore(session.deadline.subtract(hsk1ReadingDuration))) {
        throw const FormatException('Неверное время завершения');
      }
      session.finish(finishedAt);
    }
    return session;
  }

  final String id;
  final DateTime deadline;
  int questionIndex = 0;
  final _answers = <String, int>{};
  ExerciseResult? _result;

  int get answeredCount => _answers.length;
  int? answerFor(String id) => _answers[id];
  bool get isFinished => _result != null;

  Map<String, dynamic> toJson() => {
    'version': 1,
    'contentVersion': hsk1ReadingVersion,
    'id': id,
    'deadline': deadline.toIso8601String(),
    'questionIndex': questionIndex,
    'answers': Map<String, int>.of(_answers),
    'finishedAt': _result?.completedAt.toIso8601String(),
  };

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
          questionId: question.id,
          part: question.part,
          options: question.options,
          unanswered: !_answers.containsKey(question.id),
        ),
    ];
    return _result = ExerciseResult(
      id: id,
      lessonId: hsk1ReadingId,
      exerciseId: hsk1ReadingId,
      contentVersion: hsk1ReadingVersion,
      selectedAnswer: answers.map((item) => item.selectedAnswer).join('\n'),
      correctAnswer: answers.map((item) => item.correctAnswer).join('\n'),
      completedAt:
          (now.isAfter(deadline)
                  ? deadline
                  : now.isBefore(deadline.subtract(hsk1ReadingDuration))
                  ? deadline.subtract(hsk1ReadingDuration)
                  : now)
              .toUtc(),
      exerciseType: ExerciseType.readingExam,
      answers: List.unmodifiable(answers),
    );
  }
}
