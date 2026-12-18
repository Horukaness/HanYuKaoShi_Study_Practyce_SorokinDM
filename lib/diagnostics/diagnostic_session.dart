import 'package:uuid/uuid.dart';

import 'diagnostic_attempt.dart';
import 'diagnostic_question.dart';

class DiagnosticSession {
  DiagnosticSession({
    required List<DiagnosticQuestion> questions,
    DateTime? startedAt,
    String contentVersion = diagnosticContentVersion,
  }) : this._(
         id: const Uuid().v4(),
         startedAt: (startedAt ?? DateTime.now()).toUtc(),
         questions: questions,
         contentVersion: contentVersion,
       );

  DiagnosticSession._({
    required this.id,
    required this.startedAt,
    required List<DiagnosticQuestion> questions,
    this.contentVersion = diagnosticContentVersion,
  }) : questions = List.unmodifiable(
         questions.map((q) => DiagnosticQuestion.fromJson(q.toJson())),
       ) {
    validateDiagnosticQuestions(this.questions);
  }

  final String id;
  final String contentVersion;
  final DateTime startedAt;
  final List<DiagnosticQuestion> questions;
  int revision = 0;
  final _responses = <String, int?>{};
  final _heard = <String>{};
  int _index = 0;
  DiagnosticAttempt? _attempt;

  int get index => _index;
  int get answeredCount => _responses.length;
  DiagnosticQuestion get current => questions[_index];
  DiagnosticAttempt? get attempt => _attempt;
  bool get isFinished => _attempt != null;
  int? selectedFor(String id) => _responses[id];
  bool hasResponse(String id) => _responses.containsKey(id);
  bool wasHeard(String id) => _heard.contains(id);
  bool get canAnswer => current.audioAsset == null || wasHeard(current.id);

  void select(int option) {
    if (isFinished || !canAnswer) return;
    RangeError.checkValidIndex(option, current.options);
    _responses[current.id] = option;
  }

  void markHeard(String questionId) {
    if (isFinished) return;
    final question = questions.firstWhere((q) => q.id == questionId);
    if (question.audioAsset == null) {
      throw ArgumentError.value(questionId, 'questionId');
    }
    _heard.add(questionId);
  }

  void previous() {
    if (!isFinished && _index > 0) _index--;
  }

  void advance({bool skip = false, DateTime? now}) {
    if (isFinished || !canAnswer) return;
    if (skip) _responses[current.id] = null;
    if (!_responses.containsKey(current.id)) return;
    if (_index < questions.length - 1) {
      _index++;
    } else {
      _complete(now ?? DateTime.now());
    }
  }

  void _complete(DateTime now) {
    if (_responses.length != questions.length) {
      throw const FormatException('Не все вопросы диагностики пройдены');
    }
    final responses = [
      for (final question in questions)
        DiagnosticResponse(
          question: question,
          selectedIndex: _responses[question.id],
          heard: wasHeard(question.id),
        ),
    ];
    _attempt = DiagnosticAttempt(
      id: id,
      completedAt: now.isBefore(startedAt) ? startedAt : now.toUtc(),
      contentVersion: contentVersion,
      rubricVersion: diagnosticRubricVersion,
      responses: responses,
      recommendedLevel: recommendDiagnosticLevel(responses),
    );
  }

  Map<String, dynamic> toJson() => {
    'version': 1,
    'contentVersion': contentVersion,
    'rubricVersion': diagnosticRubricVersion,
    'id': id,
    'startedAt': startedAt.toIso8601String(),
    'questions': questions.map((q) => q.toJson()).toList(),
    'responses': Map<String, int?>.of(_responses),
    'heard': _heard.toList(),
    'index': _index,
    'revision': revision,
    'completedAt': _attempt?.completedAt.toIso8601String(),
  };

  factory DiagnosticSession.fromJson(Map<String, dynamic> json) {
    try {
      if (json['version'] != 1 ||
          json['contentVersion'] is! String ||
          (json['contentVersion'] as String).isEmpty ||
          json['rubricVersion'] != diagnosticRubricVersion ||
          json['id'] is! String ||
          (json['id'] as String).isEmpty ||
          json['index'] is! int ||
          json['revision'] is! int ||
          json['revision'] < 0 ||
          json['responses'] is! Map ||
          json['heard'] is! List) {
        throw const FormatException('Неверный формат сохранённой диагностики');
      }
      final session = DiagnosticSession._(
        contentVersion: json['contentVersion'] as String,
        id: json['id'] as String,
        startedAt: DateTime.parse(json['startedAt'] as String).toUtc(),
        questions: (json['questions'] as List)
            .map((q) => DiagnosticQuestion.fromJson(q as Map<String, dynamic>))
            .toList(),
      );
      final index = json['index'] as int;
      if (index < 0 || index >= session.questions.length) {
        throw const FormatException('Неверный номер вопроса');
      }
      session._index = index;
      session.revision = json['revision'] as int;
      for (final id in json['heard'] as List) {
        final matches = session.questions.where(
          (q) => q.id == id && q.audioAsset != null,
        );
        if (matches.isEmpty) {
          throw const FormatException('Неизвестная аудиозапись');
        }
        session._heard.add(id as String);
      }
      for (final entry in (json['responses'] as Map).entries) {
        final matches = session.questions.where((q) => q.id == entry.key);
        if (matches.isEmpty ||
            (entry.value != null &&
                (entry.value is! int ||
                    entry.value < 0 ||
                    entry.value >= matches.single.options.length)) ||
            (matches.single.audioAsset != null &&
                !session.wasHeard(matches.single.id))) {
          throw const FormatException('Неверный сохранённый ответ');
        }
        session._responses[entry.key as String] = entry.value as int?;
      }
      if (session.questions
          .take(index)
          .any((q) => !session.hasResponse(q.id))) {
        throw const FormatException('Пропущены ответы перед текущим вопросом');
      }
      if (json['completedAt'] != null) {
        final completedAt = DateTime.parse(json['completedAt'] as String)
            .toUtc();
        if (index != session.questions.length - 1 ||
            completedAt.isBefore(session.startedAt)) {
          throw const FormatException('Неверное завершение диагностики');
        }
        session._complete(completedAt);
      }
      return session;
    } on TypeError {
      throw const FormatException('Неверные данные сохранённой диагностики');
    } on ArgumentError {
      throw const FormatException('Неверное задание сохранённой диагностики');
    }
  }
}
