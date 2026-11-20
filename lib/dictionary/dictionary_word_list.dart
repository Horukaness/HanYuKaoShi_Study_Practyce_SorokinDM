import 'package:flutter/material.dart';

import 'dictionary_screen.dart';
import 'dictionary_search.dart';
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim();
    final words = query.isEmpty
        ? widget.words
        : searchWords(widget.words, query);

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: DictionarySearchField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                Expanded(
                  child: words.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              query.isEmpty
                                  ? 'В этой группе пока нет слов'
                                  : 'Ничего не найдено',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : ListView.builder(
                          key: PageStorageKey(widget.title),
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
