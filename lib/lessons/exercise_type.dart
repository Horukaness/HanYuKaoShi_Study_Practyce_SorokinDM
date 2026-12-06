enum ExerciseType {
  fillBlank('Заполнение пропуска'),
  matching('Сопоставление'),
  sentenceOrder('Составление предложения'),
  pinyinWriting('Ввод иероглифа'),
  listening('Аудирование'),
  dialogue('Мини-диалог'),
  readingExam('Чтение HSK 1'),
  mockExam('Пробный экзамен HSK'),
  examSection('Тренировка раздела HSK'),
  mistakeReview('Работа над ошибками');

  const ExerciseType(this.label);

  final String label;
}
