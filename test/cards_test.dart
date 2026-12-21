import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/storage/app_database.dart';
import 'package:flutter_application_1/srs/local_srs_repository.dart';
import 'package:flutter_application_1/srs/srs_review.dart';

void main() {
  late AppDatabase db;
  late LocalSrsRepository repo;
  final t = DateTime.utc(2026, 12, 14, 9);
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LocalSrsRepository(db, clock: () => t);
  });
  tearDown(() => db.close());
  test('A01 unknown word', () async {
    await expectLater(repo.addWord('absent'), throwsStateError);
    expect((await repo.getOverview()).totalCards, 0);
  });
  test('A02 unknown character', () async {
    await expectLater(repo.addCharacter('unknown'), throwsArgumentError);
    expect((await repo.getOverview()).totalCards, 0);
  });
  test('A03 word and duplicate', () async {
    await db
        .into(db.words)
        .insert(
          WordsCompanion.insert(
            id: 'w',
            hanzi: '学习',
            pinyin: 'xué xí',
            translation: 'учиться',
            hskLevel: 1,
            position: 0,
          ),
        );
    await repo.addWord('w');
    await repo.addWord('w');
    final view = await repo.getOverview();
    expect(view.totalCards, 1);
    expect(view.dueCards.single.target.key, 'word:w');
    expect(view.nextReviewAt, isNull);
  });
  test('A04 due and future cards', () async {
    await repo.addCharacter('4e00');
    await repo.addCharacter('4e00');
    final a = await repo.getOverview();
    expect(a.totalCards, 1);
    await repo.review(
      SrsReview(
        id: 'r',
        target: a.dueCards.single.target,
        rating: SrsRating.good,
        expectedRevision: 0,
        reviewedAt: t,
      ),
    );
    await repo.addCharacter('4e8c');
    final b = await repo.getOverview();
    expect(b.totalCards, 2);
    expect(b.dueCards.single.target.itemId, '4e8c');
    expect(b.nextReviewAt, t.add(const Duration(days: 1)));
  });
}
