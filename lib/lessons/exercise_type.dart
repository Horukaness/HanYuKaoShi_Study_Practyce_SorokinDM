enum ExerciseType {
  fillBlank('Заполнение пропуска'),
  matching('Сопоставление'),
  sentenceOrder('Составление предложения'),
  pinyinWriting('Ввод иероглифа');

  const ExerciseType(this.label);

  final String label;
}
