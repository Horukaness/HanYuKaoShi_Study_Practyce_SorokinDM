import 'dictionary_search.dart';
import 'word.dart';

enum DictionarySort {
  original('Исходный порядок'),
  pinyinAscending('Пиньинь: A–Z'),
  pinyinDescending('Пиньинь: Z–A');

  const DictionarySort(this.label);

  final String label;
}

class DictionaryFilter {
  int? hskLevel;
  WordCategory? category;
  DictionarySort sort = DictionarySort.original;

  bool get isActive =>
      hskLevel != null || category != null || sort != DictionarySort.original;

  List<Word> apply(Iterable<Word> source, String query) {
    final matches = query.trim().isEmpty ? source : searchWords(source, query);
    final words = matches.where((word) {
      return (hskLevel == null || word.hskLevel == hskLevel) &&
          (category == null || word.categories.contains(category));
    }).toList();
    if (sort != DictionarySort.original) {
      words.sort((first, second) {
        var order = normalizePinyin(first.pinyin)
            .compareTo(normalizePinyin(second.pinyin));
        if (order == 0) order = first.id.compareTo(second.id);
        return sort == DictionarySort.pinyinAscending ? order : -order;
      });
    }
    return words;
  }

  void reset() {
    hskLevel = null;
    category = null;
    sort = DictionarySort.original;
  }
}
