import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_application_1/storage/app_database.dart';
import 'package:flutter_application_1/lessons/local_exercise_result_repository.dart';
import 'package:flutter_application_1/exams/exam_session.dart';
import 'package:flutter_application_1/exams/exam_repository.dart';
import 'package:flutter_application_1/exams/exam_materials.dart';
import 'package:flutter_application_1/exams/exam_paper.dart';
import 'package:flutter_application_1/exams/hsk3_exam.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('HSK3 media and structure', () async {
    expect(hsk3ExamPaper.questions.length, 80);
    await const ExamMaterials().verify(hsk3ExamPaper);
  });
  test('HSK3 SQLite draft, deadline and completion', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LocalExamRepository(db, LocalExerciseResultRepository(db));
    final now = DateTime.utc(2026, 12, 18);
    final s = ExamSession(hsk3ExamPaper, startedAt: now);
    for (final q in s.paper.questions) {
      if (q.section == ExamSection.writing) {
        s.write(q.id, q.options.first.text, now);
      } else {
        s.select(q.id, q.correctIndex, now);
      }
    }
    s.write('hsk3-71', '他 正在 看书。', now);
    expect(s.score, 300);
    s.write('hsk3-80', '错', now);
    await repo.save(s);
    final a = (await repo.draft(s.paper.id))!;
    expect(a.writtenAnswer('hsk3-80'), '错');
    expect(a.deadline, now.add(const Duration(minutes: 85)));
    a.write('hsk3-80', '贵', a.deadline);
    expect(a.score, 290);
    a.finish(a.deadline);
    expect(a.result.correctAnswers, 79);
    await repo.complete(a);
    await repo.complete(a);
    expect((await repo.load(a.id))!.score, 290);
    expect(await repo.draft(s.paper.id), isNull);
  });
}
