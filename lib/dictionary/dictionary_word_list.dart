import 'package:flutter/material.dart';

import 'dictionary_screen.dart';
import 'dictionary_filter.dart';
import 'dictionary_filter_panel.dart';
import 'dictionary_search_field.dart';
import 'dictionary_word_tile.dart';
import 'word.dart';

class DictionaryWordList extends StatefulWidget {
  const DictionaryWordList({
    super.key,
    required this.title,
    required this.words,
  });

  final String title;
  final List<Word> words;

  @override
  State<DictionaryWordList> createState() => _DictionaryWordListState();
}

class _DictionaryWordListState extends State<DictionaryWordList> {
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
    final words = _filter.apply(widget.words, query);

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: CustomScrollView(
              key: PageStorageKey(widget.title),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DictionarySearchField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                        ),
                        DictionaryFilterPanel(
                          filter: _filter,
                          canReset:
                              _searchController.text.isNotEmpty ||
                              _filter.isActive,
                          onChanged: () => setState(() {}),
                          onReset: _reset,
                        ),
                        const SizedBox(height: 12),
                        Text('Найдено слов: ${words.length}'),
                      ],
                    ),
                  ),
                ),
                if (words.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          widget.words.isEmpty
                              ? 'В этой группе пока нет слов'
                              : 'Ничего не найдено',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: SliverList.builder(
                      itemCount: words.length,
                      itemBuilder: (context, index) => DictionaryWordTile(
                        word: words[index],
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => DictionaryScreen(
                                title: widget.title,
                                words: words,
                                initialWordIndex: index,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
