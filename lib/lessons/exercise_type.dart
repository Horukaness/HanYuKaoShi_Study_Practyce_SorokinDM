enum ExerciseType {
  fillBlank('Заполнение пропуска'),
  matching('Сопоставление'),
  sentenceOrder('Составление предложения'),
  pinyinWriting('Ввод иероглифа'),
  listening('Аудирование'),
  dialogue('Мини-диалог'),
  mistakeReview('Работа над ошибками');

  const ExerciseType(this.label);

  final String label;
}
