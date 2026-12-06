import 'exercise_type.dart';

enum AttemptKind {
  fullExam('Полный экзамен'),
  examSection('Раздел экзамена'),
  exercise('Упражнение');

  const AttemptKind(this.label);
  final String label;

  static AttemptKind forType(ExerciseType type) => switch (type) {
    ExerciseType.mockExam => fullExam,
    ExerciseType.readingExam || ExerciseType.examSection => examSection,
    _ => exercise,
  };
}
