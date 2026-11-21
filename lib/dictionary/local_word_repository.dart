import 'package:drift/drift.dart';

import '../storage/app_database.dart';
import 'local_words.dart';
import 'word.dart';
import 'word_repository.dart';

class LocalWordRepository implements WordRepository {
  LocalWordRepository(this._database, {this.initialWords = localWords});

  final AppDatabase _database;
  final List<Word> initialWords;
  Future<void>? _initialization;

  Future<void> _seedDictionary() {
    return _database.transaction(() async {
      final existingWords = await _database.select(_database.words).get();
      final existingIds = existingWords.map((word) => word.id).toSet();
      await _database.batch((batch) {
        for (var position = 0; position < initialWords.length; position++) {
          final word = initialWords[position];
          if (existingIds.contains(word.id)) continue;
          batch.insert(
            _database.words,
            WordsCompanion.insert(
              id: word.id,
              hanzi: word.hanzi,
              pinyin: word.pinyin,
              translation: word.translation,
              hskLevel: word.hskLevel,
              position: position,
            ),
          );
          for (final category in word.categories) {
            batch.insert(
              _database.wordCategories,
              WordCategoriesCompanion.insert(
                wordId: word.id,
                categoryCode: category.name,
              ),
            );
          }
          for (var index = 0; index < word.examples.length; index++) {
            final example = word.examples[index];
            batch.insert(
              _database.wordExamples,
              WordExamplesCompanion.insert(
                id: '${word.id}-example-${index + 1}',
                wordId: word.id,
                position: index,
                hanzi: example.hanzi,
                pinyin: example.pinyin,
                translation: example.translation,
              ),
            );
          }
        }
      });
    });
  }

  @override
  Future<List<Word>> getWords() async {
    try {
      await (_initialization ??= _seedDictionary());
    } catch (_) {
      _initialization = null;
      rethrow;
    }

    return _database.transaction(() async {
      final words =
          await (_database.select(_database.words)..orderBy([
                (word) => OrderingTerm.asc(word.position),
                (word) => OrderingTerm.asc(word.id),
              ]))
              .get();
      final categories = await _database.select(_database.wordCategories).get();
      final examples = await (_database.select(
        _database.wordExamples,
      )..orderBy([(example) => OrderingTerm.asc(example.position)])).get();
      final categoriesByWord = <String, Set<WordCategory>>{};
      for (final category in categories) {
        categoriesByWord
            .putIfAbsent(category.wordId, () => {})
            .add(WordCategory.values.byName(category.categoryCode));
      }
      final examplesByWord = <String, List<ExampleSentence>>{};
      for (final example in examples) {
        examplesByWord
            .putIfAbsent(example.wordId, () => [])
            .add(
              ExampleSentence(
                hanzi: example.hanzi,
                pinyin: example.pinyin,
                translation: example.translation,
              ),
            );
      }
      return [
        for (final word in words)
          Word(
            id: word.id,
            hanzi: word.hanzi,
            pinyin: word.pinyin,
            translation: word.translation,
            hskLevel: word.hskLevel,
            categories: Set.unmodifiable(categoriesByWord[word.id] ?? {}),
            examples: List.unmodifiable(examplesByWord[word.id] ?? []),
          ),
      ];
    });
  }
}
