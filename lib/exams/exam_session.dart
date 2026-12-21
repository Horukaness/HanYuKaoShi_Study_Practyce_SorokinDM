import 'package:uuid/uuid.dart';

import '../lessons/exercise_answer.dart';
import '../lessons/exercise_result.dart';
import '../lessons/exercise_type.dart';
import 'exam_paper.dart';

class ExamSectionScore {
  const ExamSectionScore(this.section, this.correct, this.total);
  final ExamSection section;
  final int correct;
  final int total;
  int get maximum => 100;
  double get score => total == 0 ? 0 : (10000 * correct / total).round() / 100;
}

class ExamSession {
  ExamSession(ExamPaper paper, {DateTime? startedAt})
    : this._(
        id: const Uuid().v4(),
        paper: paper,
        startedAt: (startedAt ?? DateTime.now()).toUtc(),
      );

  ExamSession._({
    required this.id,
    required this.paper,
    required this.startedAt,
  }) {
    paper.validate();
  }

  final String id;
  final ExamPaper paper;
  final DateTime startedAt;
  DateTime get deadline => startedAt.add(paper.duration);
  int questionIndex = 0;
  final _written = <String, String>{};
  String? writtenAnswer(String id) => _written[id];
  void write(String id, String text, DateTime now) {
    if (isFinished || remaining(now) == Duration.zero) return;
    final q = paper.questions.singleWhere(
      (q) => q.id == id && q.section == ExamSection.writing,
    );
    if (text.trim().isEmpty) {
      _answers.remove(id);
      _written.remove(id);
      return;
    }
    _written[id] = text.trim();
    _answers[id] = q.gradeWriting(text);
  }

  final _answers = <String, int>{};
  DateTime? _finishedAt;
  DateTime? get finishedAt => _finishedAt;
  bool get isFinished => _finishedAt != null;
  int get answeredCount => _answers.length;
  int? answerFor(String id) => _answers[id];
  ExamQuestion get current => paper.questions[questionIndex];

  Duration remaining(DateTime now) {
    final value = deadline.difference(now.toUtc());
    return value.isNegative ? Duration.zero : value;
  }

  void select(String id, int option, DateTime now) {
    if (isFinished || remaining(now) == Duration.zero) return;
    final question = paper.questions.singleWhere((q) => q.id == id);
    if (question.section == ExamSection.writing) return;
    RangeError.checkValidIndex(option, question.options);
    _answers[id] = option;
  }

  void moveTo(int index, DateTime now) {
    if (isFinished || remaining(now) == Duration.zero) return;
    RangeError.checkValidIndex(index, paper.questions);
    questionIndex = index;
  }

  void finish(DateTime now) {
    if (isFinished) return;
    final time = now.toUtc();
    _finishedAt = time.isAfter(deadline)
        ? deadline
        : time.isBefore(startedAt)
        ? startedAt
        : time;
  }

  List<ExamSectionScore> get scores => [
    for (final section in paper.expectedCounts.keys)
      ExamSectionScore(
        section,
        paper
            .sectionQuestions(section)
            .where((q) => _answers[q.id] == q.correctIndex)
            .length,
        paper.sectionQuestions(section).length,
      ),
  ];
  double get score => scores.fold(0, (sum, s) => sum + s.score);
  int get maximum => scores.length * 100;
  bool correct(ExamQuestion question) =>
      _answers[question.id] == question.correctIndex;

  ExerciseResult get result {
    if (!isFinished) throw StateError('Попытка ещё не завершена');
    final answers = [
      for (final q in paper.questions)
        ExerciseAnswer(
          question:
              '${q.section.label}, часть ${q.part}\n${q.instruction}\n${q.prompt}',
          selectedAnswer: _answers.containsKey(q.id)
              ? _written[q.id] ?? q.options[_answers[q.id]!].text
              : 'Нет ответа',
          correctAnswer: q.options[q.correctIndex].text,
          explanation: [
            if (q.transcript != null) q.transcript!,
            q.explanation,
          ].join('\n'),
          accepted: q.section == ExamSection.writing ? correct(q) : null,
          questionId: q.id,
          part: q.part,
          options: q.options.map((o) => o.text).toList(),
          unanswered: !_answers.containsKey(q.id),
        ),
    ];
    return ExerciseResult(
      id: id,
      lessonId: paper.id,
      exerciseId: paper.id,
      contentVersion: paper.version,
      selectedAnswer: answers.map((a) => a.selectedAnswer).join('\n'),
      correctAnswer: answers.map((a) => a.correctAnswer).join('\n'),
      completedAt: _finishedAt!,
      exerciseType: paper.isSectionPractice
          ? ExerciseType.examSection
          : ExerciseType.mockExam,
      answers: answers,
    );
  }

  Map<String, dynamic> toJson() => {
    'schema': 1,
    'written': Map<String, String>.of(_written),
    'id': id,
    'paper': paper.toJson(),
    'startedAt': startedAt.toIso8601String(),
    'deadline': deadline.toIso8601String(),
    'questionIndex': questionIndex,
    'answers': Map<String, int>.of(_answers),
    'finishedAt': _finishedAt?.toIso8601String(),
  };

  factory ExamSession.fromJson(Map<String, dynamic> json) {
    if (json['schema'] != 1 ||
        json['id'] is! String ||
        (json['id'] as String).isEmpty) {
      throw const FormatException('Неизвестный формат попытки');
    }
    final session = ExamSession._(
      id: json['id'] as String,
      paper: ExamPaper.fromJson(
        Map<String, dynamic>.from(json['paper'] as Map),
      ),
      startedAt: DateTime.parse(json['startedAt'] as String).toUtc(),
    );
    if (session.deadline !=
        DateTime.parse(json['deadline'] as String).toUtc()) {
      throw const FormatException('Неверный срок попытки');
    }
    final index = json['questionIndex'] as int;
    RangeError.checkValidIndex(index, session.paper.questions);
    session.questionIndex = index;
    for (final entry in (json['answers'] as Map).entries) {
      final matches = session.paper.questions
          .where((q) => q.id == entry.key)
          .toList();
      if (matches.length != 1 ||
          entry.value is! int ||
          entry.value < 0 ||
          entry.value >= matches.single.options.length) {
        throw const FormatException('Неверный сохранённый ответ');
      }
      session._answers[entry.key as String] = entry.value as int;
    }
    for (final entry in (json['written'] as Map? ?? {}).entries) {
      session.write(
        entry.key as String,
        entry.value as String,
        session.startedAt,
      );
    }
    if (json['finishedAt'] != null) {
      final value = DateTime.parse(json['finishedAt'] as String).toUtc();
      if (value.isBefore(session.startedAt) ||
          value.isAfter(session.deadline)) {
        throw const FormatException('Неверное время завершения');
      }
      session._finishedAt = value;
    }
    return session;
  }
}
