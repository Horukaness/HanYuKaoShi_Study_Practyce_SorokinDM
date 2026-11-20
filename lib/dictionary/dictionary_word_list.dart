import 'package:flutter/material.dart';

import 'dictionary_screen.dart';
import 'dictionary_word_tile.dart';
import 'word.dart';

class DictionaryWordList extends StatelessWidget {
  const DictionaryWordList({
    super.key,
    required this.title,
    required this.words,
  });

  final String title;
  final List<Word> words;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: words.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'В этой группе пока нет слов',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    key: PageStorageKey(title),
                    padding: const EdgeInsets.all(16),
                    itemCount: words.length,
                    itemBuilder: (context, index) => DictionaryWordTile(
                      word: words[index],
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => DictionaryScreen(
                            title: title,
                            words: words,
                            initialWordIndex: index,
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
