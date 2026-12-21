import 'package:flutter/material.dart';

import 'dictionary_screen.dart';
import 'dictionary_filter.dart';
import 'dictionary_filter_panel.dart';
import 'dictionary_search_field.dart';
import 'dictionary_word_list.dart';
import 'dictionary_word_tile.dart';
import 'word.dart';

class DictionaryMenu extends StatefulWidget {
  const DictionaryMenu({super.key, required this.words});

  final List<Word> words;

  @override
  State<DictionaryMenu> createState() => _DictionaryMenuState();
}

class _DictionaryMenuState extends State<DictionaryMenu> {
  final _searchController = TextEditingController();
  final _filter = DictionaryFilter();

  void _reset() {
    FocusScope.of(context).unfocus();
    setState(() {
      _searchController.clear();
      _filter.reset();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim();
    final matches = _filter.apply(widget.words, query);
    final showResults = query.isNotEmpty || _filter.isActive;

    return _DictionaryMenuPage(
      title: 'Словарь HSK 2.0',
      children: [
        DictionarySearchField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
        ),
        DictionaryFilterPanel(
          filter: _filter,
          showLevels: true,
          canReset: _searchController.text.isNotEmpty || _filter.isActive,
          onChanged: () => setState(() {}),
          onReset: _reset,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            showResults
                ? 'Найдено слов: ${matches.length}'
                : 'Всего слов: ${widget.words.length}',
          ),
        ),
        if (!showResults)
          for (final level in dictionaryLevels)
            _DictionaryMenuTile(
              label: 'HSK $level',
              onTap: () => _openLevel(level),
            ),
        if (showResults && matches.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Ничего не найдено', textAlign: TextAlign.center),
          ),
        if (showResults)
          for (var index = 0; index < matches.length; index++)
            DictionaryWordTile(
              word: matches[index],
              onTap: () => _openWord(matches, index),
            ),
      ],
    );
  }

  void _openLevel(int level) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _WordCategoryMenu(
          level: level,
          words: widget.words.where((word) => word.hskLevel == level).toList(),
        ),
      ),
    );
  }

  void _openWord(List<Word> words, int index) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => DictionaryScreen(words: words, initialWordIndex: index),
      ),
    );
  }
}

class _WordCategoryMenu extends StatefulWidget {
  const _WordCategoryMenu({required this.level, required this.words});

  final int level;
  final List<Word> words;

  @override
  State<_WordCategoryMenu> createState() => _WordCategoryMenuState();
}

class _WordCategoryMenuState extends State<_WordCategoryMenu> {
  final _searchController = TextEditingController();
  final _filter = DictionaryFilter();

  void _reset() {
    FocusScope.of(context).unfocus();
    setState(() {
      _searchController.clear();
      _filter.reset();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim();
    final matches = _filter.apply(widget.words, query);
    final showResults = query.isNotEmpty || _filter.isActive;

    return _DictionaryMenuPage(
      title: 'Словарь · HSK ${widget.level}',
      children: [
        DictionarySearchField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
        ),
        DictionaryFilterPanel(
          filter: _filter,
          canReset: _searchController.text.isNotEmpty || _filter.isActive,
          onChanged: () => setState(() {}),
          onReset: _reset,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            showResults
                ? 'Найдено слов: ${matches.length}'
                : 'Всего слов: ${widget.words.length}',
          ),
        ),
        if (!showResults) ...[
          _categoryTile(context, 'Все слова', widget.words),
          for (final category in WordCategory.values)
            _categoryTile(
              context,
              category.label,
              widget.words
                  .where((word) => word.categories.contains(category))
                  .toList(),
            ),
        ],
        if (showResults && matches.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Ничего не найдено', textAlign: TextAlign.center),
          ),
        if (showResults)
          for (var index = 0; index < matches.length; index++)
            DictionaryWordTile(
              word: matches[index],
              onTap: () {
                FocusScope.of(context).unfocus();
                Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => DictionaryScreen(
                      title: 'Словарь · HSK ${widget.level}',
                      words: matches,
                      initialWordIndex: index,
                    ),
                  ),
                );
              },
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
          builder: (_) => DictionaryWordList(
            title: 'HSK ${widget.level} · $label',
            words: entries,
          ),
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
