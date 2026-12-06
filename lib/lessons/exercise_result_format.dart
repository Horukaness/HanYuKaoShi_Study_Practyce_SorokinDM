import 'local_lessons.dart';
import '../practice/local_practice_tasks.dart';

String lessonTitleFor(String id) {
  if (id == 'hsk1-exam') return 'HSK 1 · Полный экзамен';
  if (id == 'hsk2-exam') return 'HSK 2 · Полный экзамен';
  if (id == 'hsk2-exam-listening-practice') return 'HSK 2 · Аудирование';
  if (id == 'hsk2-exam-reading-practice') return 'HSK 2 · Чтение';
  if (id == 'hsk1-reading') return 'HSK 1 · Чтение';
  for (final lesson in localLessons) {
    if (lesson.id == id) return lesson.title;
  }
  return practiceTaskFor(id)?.title ?? 'Урок $id';
}

String formatAttemptDate(DateTime value) {
  final date = value.toLocal();
  String pad(int number) => number.toString().padLeft(2, '0');
  return '${pad(date.day)}.${pad(date.month)}.${date.year} ${pad(date.hour)}:${pad(date.minute)}';
}
