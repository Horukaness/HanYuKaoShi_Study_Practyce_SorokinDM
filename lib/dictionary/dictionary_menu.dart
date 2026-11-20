import 'package:flutter/material.dart';

import 'dictionary_word_list.dart';
import 'word.dart';

class DictionaryMenu extends StatelessWidget {
  const DictionaryMenu({super.key, required this.words});

  final List<Word> words;

  @override
  Widget build(BuildContext context) {
    return _DictionaryMenuPage(
      title: 'Словарь HSK 2.0',
      children: [
        for (final level in [1, 2, 3])
          _DictionaryMenuTile(
            label: 'HSK $level',
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => _WordCategoryMenu(
                  level: level,
                  words: words.where((word) => word.hskLevel == level).toList(),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _WordCategoryMenu extends StatelessWidget {
  const _WordCategoryMenu({required this.level, required this.words});

  final int level;
  final List<Word> words;

  @override
  Widget build(BuildContext context) {
    return _DictionaryMenuPage(
      title: 'Словарь · HSK $level',
      children: [
        _categoryTile(context, 'Все слова', words),
        for (final category in WordCategory.values)
          _categoryTile(
            context,
            category.label,
            words.where((word) => word.categories.contains(category)).toList(),
          ),
      ],
    );
  }

  Widget _categoryTile(BuildContext context, String label, List<Word> entries) {
    return _DictionaryMenuTile(
      label: label,
      description: 'Слов: ${entries.length}',
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) =>
              DictionaryWordList(title: 'HSK $level · $label', words: entries),
        ),
      ),
    );
  }
}

class _DictionaryMenuPage extends StatelessWidget {
  const _DictionaryMenuPage({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

class _DictionaryMenuTile extends StatelessWidget {
  const _DictionaryMenuTile({
    required this.label,
    required this.onTap,
    this.description,
  });

  final String label;
  final VoidCallback onTap;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final subtitle = description;
    return Card(
      child: ListTile(
        title: Text(label),
        subtitle: subtitle == null ? null : Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
