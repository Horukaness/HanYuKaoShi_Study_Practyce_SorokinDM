import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/dictionary/dictionary_search.dart';
import 'package:flutter_application_1/dictionary/word.dart';
import 'package:flutter_application_1/srs/srs_card.dart';
import 'package:flutter_application_1/srs/srs_review.dart';
import 'package:flutter_application_1/srs/srs_scheduler.dart';
import 'package:flutter_application_1/srs/srs_target.dart';

void main() {
  const words = [
    Word(
      id: '1',
      hanzi: '学习',
      pinyin: 'xué xí',
      translation: 'учиться',
      hskLevel: 1,
      categories: {WordCategory.verb},
      examples: [],
    ),
    Word(
      id: '2',
      hanzi: '学校',
      pinyin: 'xué xiào',
      translation: 'школа',
      hskLevel: 1,
      categories: {WordCategory.noun},
      examples: [],
    ),
  ];
  for (final (id, q, ids) in [
    ('D01', '   ', ''),
    ('D02', '习', '1'),
    ('D03', ' ШКО ', '2'),
    ('D04', 'XUEXI', '12'),
    ('D05', 'xué xí', '12'),
    ('D06', 'zz', ''),
    ('D07', "'", ""),
    ('D08', '学', '12'),
  ]) {
    test('$id search [$q]', () {
      expect(searchWords(words, q).map((w) => w.id).join(), ids);
    });
  }
  final t = DateTime.utc(2026, 12, 14, 9);
  for (final (id, r, d, e, n, days, factor, count) in [
    ('S01', SrsRating.again, 3.0, 1.4, 2, 0.0, 1.3, 0),
    ('S02', SrsRating.hard, 0.0, 2.5, 0, 0.5, 2.35, 1),
    ('S03', SrsRating.hard, 2.0, 2.5, 2, 2.4, 2.35, 3),
    ('S04', SrsRating.good, 0.0, 2.5, 0, 1.0, 2.5, 1),
    ('S05', SrsRating.good, 1.0, 2.5, 1, 3.0, 2.5, 2),
    ('S06', SrsRating.good, 3.0, 2.5, 2, 7.5, 2.5, 3),
    ('S07', SrsRating.easy, 0.0, 2.5, 0, 4.0, 2.65, 1),
    ('S08', SrsRating.easy, 2.0, 2.5, 1, 6.5, 2.65, 2),
    ('S09', SrsRating.easy, 3000.0, 2.95, 9, 3650.0, 3.0, 10),
    ('S10', SrsRating.good, 0.5, 1.3, 2, 1.5, 1.3, 3),
  ]) {
    test('$id ${r.name} $d $e $n', () {
      final a = SrsCard(
        target: const SrsTarget.word('1'),
        dueAt: t,
        intervalDays: d,
        easeFactor: e,
        successfulReviews: n,
        reviewCount: 10,
        revision: 10,
      );
      final b = const SrsScheduler().schedule(a, r, t);
      expect(b.intervalDays, closeTo(days, 1e-8));
      expect(b.easeFactor, closeTo(factor, 1e-8));
      expect(b.successfulReviews, count);
      expect(
        b.dueAt,
        t.add(Duration(minutes: days == 0 ? 10 : (days * 1440).round())),
      );
      expect(
        [b.target, b.reviewCount, b.revision, b.lastReviewedAt],
        [a.target, 11, 11, t],
      );
    });
  }
}
