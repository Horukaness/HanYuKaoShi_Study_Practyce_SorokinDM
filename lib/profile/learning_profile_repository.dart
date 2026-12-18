import 'package:drift/drift.dart';

import '../storage/app_database.dart';
import '../progress/learning_queue.dart';

class LearningMaterialsCount {
  const LearningMaterialsCount({required this.words, required this.characters});
  final int words;
  final int characters;
}

abstract interface class LearningProfileRepository {
  Stream<int?> watchLevel();
  Future<void> selectLevel(int level);
  Stream<LearningMaterialsCount> watchMaterials();
}

class LocalLearningProfileRepository implements LearningProfileRepository {
  LocalLearningProfileRepository(this._database);
  final AppDatabase _database;

  @override
  Stream<int?> watchLevel() => _database
      .select(_database.learningPreferences)
      .watchSingleOrNull()
      .map((row) => row?.selectedLevel);

  @override
  Future<void> selectLevel(int level) async {
    if (level < 1 || level > 3) throw RangeError.range(level, 1, 3, 'level');
    await _database.transaction(() async {
      await _database
          .into(_database.learningPreferences)
          .insertOnConflictUpdate(
            LearningPreferencesCompanion.insert(
              id: const Value(1),
              selectedLevel: level,
            ),
          );
      await LearningQueue(_database).settings();
    });
  }

  @override
  Stream<LearningMaterialsCount> watchMaterials() => _database
      .customSelect(
        "SELECT COUNT(CASE WHEN item_type = 'word' THEN 1 END) AS words, COUNT(CASE WHEN item_type = 'character' THEN 1 END) AS characters FROM srs_cards",
        readsFrom: {_database.srsCards},
      )
      .watchSingle()
      .map(
        (row) => LearningMaterialsCount(
          words: row.read<int>('words'),
          characters: row.read<int>('characters'),
        ),
      );
}
