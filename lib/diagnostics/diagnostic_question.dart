enum DiagnosticSkill {
  vocabulary('Лексика'),
  grammar('Грамматика'),
  listening('Аудирование');

  const DiagnosticSkill(this.label);
  final String label;
}

class DiagnosticQuestion {
  const DiagnosticQuestion({
    required this.id,
    required this.level,
    required this.skill,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.audioAsset,
  });

  final String id;
  final int level;
  final DiagnosticSkill skill;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? audioAsset;

  factory DiagnosticQuestion.fromJson(Map<String, dynamic> json) =>
      DiagnosticQuestion(
        id: json['id'] as String,
        level: json['level'] as int,
        skill: DiagnosticSkill.values.byName(json['skill'] as String),
        prompt: json['prompt'] as String,
        options: List<String>.unmodifiable(json['options'] as List),
        correctIndex: json['correctIndex'] as int,
        explanation: json['explanation'] as String,
        audioAsset: json['audioAsset'] as String?,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'level': level,
    'skill': skill.name,
    'prompt': prompt,
    'options': options,
    'correctIndex': correctIndex,
    'explanation': explanation,
    if (audioAsset != null) 'audioAsset': audioAsset,
  };
}

void validateDiagnosticQuestions(List<DiagnosticQuestion> questions) {
  if (questions.length != 18 ||
      questions.map((question) => question.id).toSet().length !=
          questions.length) {
    throw const FormatException('Неверный состав диагностики');
  }
  for (final question in questions) {
    if (question.id.isEmpty ||
        question.prompt.isEmpty ||
        question.level < 1 ||
        question.level > 3 ||
        question.options.length < 2 ||
        question.options.toSet().length != question.options.length ||
        question.correctIndex < 0 ||
        question.correctIndex >= question.options.length) {
      throw const FormatException('Некорректное задание диагностики');
    }
    if (question.skill == DiagnosticSkill.listening &&
        (question.audioAsset == null || question.audioAsset!.isEmpty)) {
      throw const FormatException('Для аудирования нужна запись');
    }
  }
  for (final level in [1, 2, 3]) {
    for (final skill in DiagnosticSkill.values) {
      if (questions
              .where(
                (question) =>
                    question.level == level && question.skill == skill,
              )
              .length !=
          2) {
        throw const FormatException('Не хватает вопросов по уровню или навыку');
      }
    }
  }
}
