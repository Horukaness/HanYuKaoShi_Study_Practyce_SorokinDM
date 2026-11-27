import 'package:uuid/uuid.dart';

import 'diagnostic_question.dart';

const diagnosticContentVersion = 'diagnostic-v1';
const diagnosticRubricVersion = 'foundation-v1';
const diagnosticRuleDescription =
    'Для перехода к следующему уровню нужно не менее 4 верных ответов из 6 и хотя бы один верный ответ в каждом навыке текущего уровня. Сначала учитывается HSK 1, затем HSK 2. Уровни выше HSK 3 не оцениваются.';

int recommendDiagnosticLevel(List<DiagnosticResponse> responses) {
  var recommended = 1;
  for (final level in [1, 2]) {
    final score = DiagnosticLevelScore(
      level,
      responses.where((response) => response.question.level == level).toList(),
    );
    if (!score.readyForNext) break;
    recommended = level + 1;
  }
  return recommended;
}

class DiagnosticResponse {
  const DiagnosticResponse({
    required this.question,
    required this.selectedIndex,
    this.heard = false,
  });
  final DiagnosticQuestion question;
  final int? selectedIndex;
  final bool heard;
  bool get isCorrect => selectedIndex == question.correctIndex;
  String get selectedAnswer =>
      selectedIndex == null ? 'Не знаю' : question.options[selectedIndex!];

  factory DiagnosticResponse.fromJson(Map<String, dynamic> json) =>
      DiagnosticResponse(
        question: DiagnosticQuestion.fromJson(
          json['question'] as Map<String, dynamic>,
        ),
        selectedIndex: json['selectedIndex'] as int?,
        heard: json['heard'] as bool,
      );
  Map<String, dynamic> toJson() => {
    'question': question.toJson(),
    'selectedIndex': selectedIndex,
    'heard': heard,
  };
}

class DiagnosticLevelScore {
  const DiagnosticLevelScore(this.level, this.responses);
  final int level;
  final List<DiagnosticResponse> responses;
  int get correct => responses.where((response) => response.isCorrect).length;
  int correctFor(DiagnosticSkill skill) => responses
      .where(
        (response) => response.question.skill == skill && response.isCorrect,
      )
      .length;
  bool get readyForNext =>
      correct >= 4 &&
      DiagnosticSkill.values.every((skill) => correctFor(skill) >= 1);
}

class DiagnosticAttempt {
  DiagnosticAttempt({
    required this.id,
    required this.completedAt,
    required this.contentVersion,
    required this.rubricVersion,
    required List<DiagnosticResponse> responses,
    required this.recommendedLevel,
  }) : responses = List.unmodifiable(responses) {
    validateDiagnosticQuestions(
      this.responses.map((response) => response.question).toList(),
    );
    if (id.isEmpty ||
        contentVersion.isEmpty ||
        rubricVersion.isEmpty ||
        recommendedLevel < 1 ||
        recommendedLevel > 3) {
      throw const FormatException('Некорректный результат диагностики');
    }
    for (final response in this.responses) {
      if (response.selectedIndex != null &&
          (response.selectedIndex! < 0 ||
              response.selectedIndex! >= response.question.options.length)) {
        throw const FormatException('Неверный вариант ответа');
      }
      if (response.question.skill == DiagnosticSkill.listening &&
          !response.heard) {
        throw const FormatException('Запись не прослушана');
      }
    }
    if (rubricVersion == diagnosticRubricVersion &&
        recommendedLevel != recommendDiagnosticLevel(this.responses)) {
      throw const FormatException('Рекомендация не соответствует ответам');
    }
  }

  factory DiagnosticAttempt.complete(List<DiagnosticResponse> responses) {
    return DiagnosticAttempt(
      id: const Uuid().v4(),
      completedAt: DateTime.now().toUtc(),
      contentVersion: diagnosticContentVersion,
      rubricVersion: diagnosticRubricVersion,
      responses: responses,
      recommendedLevel: recommendDiagnosticLevel(responses),
    );
  }

  final String id;
  final DateTime completedAt;
  final String contentVersion;
  final String rubricVersion;
  final List<DiagnosticResponse> responses;
  final int recommendedLevel;
  int get correct => responses.where((response) => response.isCorrect).length;
  List<DiagnosticLevelScore> get scores => [
    for (final level in [1, 2, 3])
      DiagnosticLevelScore(
        level,
        responses
            .where((response) => response.question.level == level)
            .toList(),
      ),
  ];
  String get recommendation {
    if (rubricVersion != diagnosticRubricVersion) {
      return 'Сохранённая учебная рекомендация: начать с HSK $recommendedLevel. Подробные правила этой версии недоступны.';
    }
    if (recommendedLevel == 1) {
      return 'Начните с уроков HSK 1: сначала закрепите базовую лексику, грамматику и восприятие речи на слух.';
    }
    if (recommendedLevel == 2) {
      return 'Начните с уроков HSK 2. По ответам на вопросы HSK 1 можно перейти к следующему разделу и закрепить его материал.';
    }
    if (scores.last.readyForNext) {
      return 'Продолжайте закреплять HSK 3. По этой подборке вы справились с заданиями всех трёх уровней; уровни выше HSK 3 здесь не оцениваются.';
    }
    return 'Начните с уроков HSK 3. По ответам на вопросы HSK 1 и HSK 2 можно перейти к этому разделу; уделите внимание ошибкам уровня HSK 3.';
  }
}
