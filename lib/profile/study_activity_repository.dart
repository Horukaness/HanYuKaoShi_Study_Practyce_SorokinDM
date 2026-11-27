import 'package:drift/drift.dart';

import '../storage/app_database.dart';

class StudyDay {
  const StudyDay({
    required this.date,
    this.exercises = 0,
    this.reviews = 0,
    this.diagnostics = 0,
  });

  final DateTime date;
  final int exercises;
  final int reviews;
  final int diagnostics;
  bool get hasActivity => exercises + reviews + diagnostics > 0;
}

abstract interface class StudyActivityRepository {
  Stream<List<StudyDay>> watchMonth(DateTime month);
}

class LocalStudyActivityRepository implements StudyActivityRepository {
  LocalStudyActivityRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<List<StudyDay>> watchMonth(DateTime month) {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    return _database
        .customSelect(
          '''SELECT completed_at AS occurred_at, 0 AS kind FROM exercise_results
         WHERE completed_at >= ? AND completed_at < ?
         UNION ALL
         SELECT reviewed_at AS occurred_at, 1 AS kind FROM srs_reviews
         WHERE reviewed_at >= ? AND reviewed_at < ?
         UNION ALL
         SELECT completed_at AS occurred_at, 2 AS kind FROM diagnostic_attempts
         WHERE completed_at >= ? AND completed_at < ?''',
          variables: [
            Variable.withInt(start.toUtc().millisecondsSinceEpoch ~/ 1000),
            Variable.withInt(end.toUtc().millisecondsSinceEpoch ~/ 1000),
            Variable.withInt(start.toUtc().millisecondsSinceEpoch ~/ 1000),
            Variable.withInt(end.toUtc().millisecondsSinceEpoch ~/ 1000),
            Variable.withInt(start.toUtc().millisecondsSinceEpoch ~/ 1000),
            Variable.withInt(end.toUtc().millisecondsSinceEpoch ~/ 1000),
          ],
          readsFrom: {
            _database.exerciseResults,
            _database.srsReviews,
            _database.diagnosticAttempts,
          },
        )
        .watch()
        .map((rows) {
          final days = <int, StudyDay>{};
          for (final row in rows) {
            final date = DateTime.fromMillisecondsSinceEpoch(
              row.read<int>('occurred_at') * 1000,
              isUtc: true,
            ).toLocal();
            final previous = days[date.day];
            days[date.day] = StudyDay(
              diagnostics:
                  (previous?.diagnostics ?? 0) +
                  (row.read<int>('kind') == 2 ? 1 : 0),
              date: DateTime(date.year, date.month, date.day),
              exercises:
                  (previous?.exercises ?? 0) +
                  (row.read<int>('kind') == 0 ? 1 : 0),
              reviews:
                  (previous?.reviews ?? 0) +
                  (row.read<int>('kind') == 1 ? 1 : 0),
            );
          }
          return days.values.toList()
            ..sort((first, second) => first.date.compareTo(second.date));
        });
  }
}
