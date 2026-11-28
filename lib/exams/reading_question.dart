class ReadingQuestion {
  const ReadingQuestion({
    required this.id,
    required this.part,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final int part;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  String get instruction => switch (part) {
    1 => 'Соответствует ли слово картинке?',
    2 => 'Выберите картинку к предложению.',
    3 => 'Подберите ответ на вопрос.',
    4 => 'Заполните пропуск.',
    _ => throw StateError('Неизвестная часть чтения'),
  };
}
