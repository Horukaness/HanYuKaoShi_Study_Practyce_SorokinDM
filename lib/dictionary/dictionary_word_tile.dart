import 'package:flutter/material.dart';

import 'word.dart';

class DictionaryWordTile extends StatelessWidget {
  const DictionaryWordTile({
    super.key,
    required this.word,
    required this.onTap,
  });

  final Word word;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: ValueKey(word.id),
      child: ListTile(
        title: Text(word.hanzi, locale: const Locale('zh', 'CN')),
        subtitle: Text(
          '${word.pinyin} · ${word.translation} · HSK ${word.hskLevel}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
