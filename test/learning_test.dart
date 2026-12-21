import 'dart:io';
import 'dart:ui';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/storage/app_database.dart';
import 'package:flutter_application_1/diagnostics/diagnostic_session.dart';
import 'package:flutter_application_1/diagnostics/local_diagnostic_questions.dart';
import 'package:flutter_application_1/diagnostics/diagnostic_repository.dart';
import 'package:flutter_application_1/characters/character_painter.dart';
import 'package:flutter_application_1/characters/character_repository.dart';
import 'package:flutter_application_1/characters/study_character.dart';
import 'package:flutter_application_1/characters/ink_stroke.dart';
import 'package:flutter_application_1/characters/handwriting_repository.dart';

class StrokeLog extends Fake implements Canvas {
  final paths = <Rect>[];
  @override
  void drawPath(Path path, Paint paint) {
    if (path.computeMetrics().isNotEmpty) paths.add(path.getBounds());
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final level in [1, 2, 3]) {
    test('G0$level diagnostic recommendation HSK $level', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = LocalDiagnosticRepository(db);
      final session = DiagnosticSession(questions: diagnosticQuestions);
      for (final q in session.questions) {
        if (q.audioAsset != null) {
          session.select(q.correctIndex);
          expect(session.hasResponse(q.id), isFalse);
          session.markHeard(q.id);
        }
        if (q.level < level) session.select(q.correctIndex);
        session.advance(skip: q.level >= level);
      }
      final result = session.attempt!;
      expect(result.recommendedLevel, level);
      expect(result.correct, (level - 1) * 6);
      await repo.save(result);
      final saved = (await repo.watchHistory().first).single;
      expect(saved.recommendedLevel, level);
      expect(saved.responses, hasLength(18));
    });
  }
  test('C01 ordered strokes', () async {
    final strokes = await CharacterRepository().load(studyCharacters[1]);
    expect(strokes.medians, hasLength(2));
    final canvas = StrokeLog();
    void draw(double progress) => paintCharacter(
      canvas,
      const Rect.fromLTWH(0, 0, 1024, 1024),
      strokes,
      const Color(0xff000000),
      progress: progress,
    );
    draw(1);
    final first = canvas.paths.single;
    canvas.paths.clear();
    draw(2);
    expect(canvas.paths, hasLength(2));
    expect(canvas.paths.first, first);
    expect(first.bottom, lessThan(canvas.paths.last.top));
  });
  test('C02 handwriting persists', () async {
    final dir = await Directory.systemTemp.createTemp('ink');
    addTearDown(() => dir.delete(recursive: true));
    LocalHandwritingRepository open() =>
        LocalHandwritingRepository(directory: () async => dir);
    final ink = [
      InkStroke(0, [const Offset(.2, .3), const Offset(.8, .3)]),
      InkStroke(0, [const Offset(.1, .7), const Offset(.9, .7)]),
    ];
    await open().save('4e8c', ink);
    final saved = await open().load('4e8c');
    expect(saved.map((s) => s.points), ink.map((s) => s.points));
    expect(await open().load('4e00'), isEmpty);
  });
  test('C03 invalid stroke', () {
    expect(
      () => CharacterStrokes.fromJson({
        'medians': [
          [
            [3, 4],
          ],
        ],
      }),
      throwsFormatException,
    );
  });
}
