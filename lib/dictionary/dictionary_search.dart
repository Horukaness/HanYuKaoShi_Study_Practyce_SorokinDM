import 'word.dart';

List<Word> searchWords(Iterable<Word> words, String query) {
  final term = query.trim().toLowerCase();
  if (term.isEmpty) {
    return [];
  }

  final pinyinTerm = _normalizePinyin(term);
  return words.where((word) {
    return word.hanzi.contains(term) ||
        word.translation.toLowerCase().contains(term) ||
        (pinyinTerm.isNotEmpty &&
            _normalizePinyin(word.pinyin).contains(pinyinTerm));
  }).toList();
}

const _pinyinToneGroups = {
  'a': 'āáǎà',
  'e': 'ēéěè',
  'i': 'īíǐì',
  'o': 'ōóǒò',
  'u': 'ūúǔù',
  'ü': 'ǖǘǚǜ',
  'm': 'ḿ',
  'n': 'ńňǹ',
};

final _pinyinToneLetters = {
  for (final group in _pinyinToneGroups.entries)
    for (final letter in group.value.split('')) letter: group.key,
};
final _markedPinyinLetters = RegExp('[${_pinyinToneLetters.keys.join()}]');
final _pinyinSeparatorsAndMarks = RegExp(r"[\s'’\u0300\u0301\u0304\u030c]");

String _normalizePinyin(String text) {
  return text
      .toLowerCase()
      .replaceAll(_pinyinSeparatorsAndMarks, '')
      .replaceAll('u\u0308', 'ü')
      .replaceAllMapped(
        _markedPinyinLetters,
        (match) => _pinyinToneLetters[match.group(0)]!,
      );
}
