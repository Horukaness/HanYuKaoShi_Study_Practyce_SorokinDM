import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/storage/app_database.dart';
import 'package:flutter_application_1/srs/local_srs_repository.dart';
import 'package:flutter_application_1/srs/srs_review.dart';
import 'package:flutter_application_1/srs/srs_target.dart';

void main() {
  for (final id in [
    'I01',
    'I02',
    'I03',
    'I04',
    'I05',
    'I06',
    'I07',
    'I08',
    'I09',
    'I10',
    'I11',
    'I12',
    'I13',
  ]) {
    test('$id SQLite review', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final t = DateTime.utc(2026, 12, 14, 9);
      final repo = LocalSrsRepository(db, clock: () => t);
      const target = SrsTarget.character('4e00');
      SrsReview event({
        String key = 'r1',
        int rev = 0,
        SrsRating rating = SrsRating.good,
        DateTime? at,
        SrsTarget item = target,
      }) => SrsReview(
        id: key,
        target: item,
        rating: rating,
        expectedRevision: rev,
        reviewedAt: at ?? t,
      );
      Future<void> reject(SrsReview r) async {
        await expectLater(
          Future.sync(() => repo.review(r)),
          throwsA(isA<SrsReviewConflict>()),
        );
      }

      if (id == 'I01') {
        await reject(event());
        expect((await repo.getOverview()).totalCards, 0);
      } else {
        await repo.addCharacter('4e00');
      }
      switch (id) {
        case 'I02':
          await reject(event(key: ''));
        case 'I03':
          await reject(event(rev: -1));
        case 'I04':
          await reject(event(at: t.subtract(const Duration(seconds: 1))));
        case 'I05':
          await reject(event(rev: 1));
        case 'I06':
          await repo.review(event());
        case 'I07':
          await repo.review(event());
          await repo.review(event());
        case 'I08':
          await repo.review(event());
          await reject(event(rating: SrsRating.easy));
        case 'I09':
          await repo.review(event());
          await reject(event(rev: 1));
        case 'I10':
          await repo.review(event());
          await reject(event(key: 'r2'));
        case 'I11':
          await db.customStatement(
            "CREATE TRIGGER stop_review BEFORE INSERT ON learning_outbox WHEN NEW.kind='srs_review' BEGIN SELECT RAISE(ABORT,'queue blocked'); END",
          );
          await expectLater(
            repo.review(event()),
            throwsA(predicate((e) => e.toString().contains('queue blocked'))),
          );
        case 'I12':
          await repo.review(event());
          await repo.review(
            event(key: 'r2', rev: 1, at: t.add(const Duration(days: 1))),
          );
        case 'I13':
          await repo.addCharacter('4e8c');
          await repo.review(event());
          await reject(event(item: const SrsTarget.character('4e8c')));
          expect(
            (await repo.watchCard(const SrsTarget.character('4e8c')).first)!
                .revision,
            0,
          );
      }
      final n = switch (id) {
        'I01' || 'I02' || 'I03' || 'I04' || 'I05' || 'I11' => 0,
        'I12' => 2,
        _ => 1,
      };
      final history = await db.select(db.srsReviews).get();
      expect(history.length, n);
      final rows = await db
          .customSelect(
            "SELECT event_id FROM learning_outbox WHERE kind='srs_review' ORDER BY sequence",
          )
          .get();
      expect(rows.map((r) => r.read<String>('event_id')), [
        for (int i = 1; i <= n; i++) 'r$i',
      ]);
      if (id != 'I01') {
        final card = (await repo.watchCard(target).first)!;
        expect(
          [card.revision, card.reviewCount, card.dueAt],
          [
            n,
            n,
            t.add(Duration(days: [0, 1, 4][n])),
          ],
        );
      }
    });
  }
}
