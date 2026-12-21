import 'package:flutter/services.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/storage/app_database.dart';
import 'package:flutter_application_1/profile/learning_profile_repository.dart';
import 'package:flutter_application_1/lessons/local_exercise_result_repository.dart';
import 'package:flutter_application_1/lessons/exercise_result.dart';
import 'package:flutter_application_1/lessons/local_lessons.dart';
import 'package:flutter_application_1/exams/exam_materials.dart';
import 'package:flutter_application_1/exams/hsk3_exam.dart';

class BrokenAsset extends CachingAssetBundle {
  BrokenAsset(this.target);
  final String target;
  @override
  Future<ByteData> load(String key) async {
    if (key == target) return ByteData(8);
    return rootBundle.load(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('G04 level selection', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final profile = LocalLearningProfileRepository(db);
    expect(await profile.watchLevel().first, isNull);
    await profile.selectLevel(2);
    await expectLater(profile.selectLevel(0), throwsRangeError);
    expect(await profile.watchLevel().first, 2);
  });
  test('P02 unfinished lesson and statistics', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LocalExerciseResultRepository(db);
    final l = localLessons.firstWhere((l) => l.exerciseIds.length > 1);
    expect((await repo.watchStatistics().first).attempts, 0);
    await repo.save(ExerciseResult.forAnswer(l, l.exercise.correctAnswer));
    final stats = await repo.watchStatistics().first;
    expect(stats.attempts, 1);
    expect(stats.accuracy, 1);
    final done = await repo.watchCompletedExercises().first;
    expect(done, hasLength(1));
    expect(done.length, lessThan(l.exerciseIds.length));
  });
  final first = hsk3ExamPaper.questions.first;
  for (final audio in [true, false]) {
    test(audio ? 'E03 corrupt audio' : 'E04 corrupt image', () async {
      final target = audio ? first.audio! : first.image!;
      await expectLater(
        const ExamMaterials().verify(
          hsk3ExamPaper,
          bundle: BrokenAsset(target),
        ),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'file',
            contains(target),
          ),
        ),
      );
    });
  }
}
