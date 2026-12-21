import 'package:flutter/material.dart';

import '../dictionary/dictionary_search.dart';
import 'study_character.dart';

class CharacterPicker extends StatefulWidget {
  const CharacterPicker({
    super.key,
    required this.characters,
    required this.selected,
  });
  final List<StudyCharacter> characters;
  final String selected;

  @override
  State<CharacterPicker> createState() => _CharacterPickerState();
}

class _CharacterPickerState extends State<CharacterPicker> {
  String _query = '';
  int? _level;

  @override
  Widget build(BuildContext context) {
    final query = normalizePinyin(_query.trim());
    final items = widget.characters
        .where(
          (item) =>
              (_level == null || item.hskLevel == _level) &&
              (query.isEmpty ||
                  normalizePinyin(
                    '${item.hanzi} ${item.pinyin} ${item.translation}',
                  ).contains(query)),
        )
        .toList();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Иероглиф, пиньинь или перевод',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Все'),
                  selected: _level == null,
                  onSelected: (_) => setState(() => _level = null),
                ),
                for (final level in [1, 2, 3, 4])
                  ChoiceChip(
                    label: Text('HSK $level'),
                    selected: _level == level,
                    onSelected: (_) => setState(() => _level = level),
                  ),
              ],
            ),
            Text('Найдено иероглифов: ${items.length}'),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    leading: Text(
                      item.hanzi,
                      style: const TextStyle(fontSize: 30),
                    ),
                    title: Text(item.pinyin),
                    subtitle: Text(item.translation),
                    selected: item.id == widget.selected,
                    onTap: () => Navigator.of(context).pop(item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
