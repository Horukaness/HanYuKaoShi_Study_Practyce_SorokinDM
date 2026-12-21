import 'package:flutter/material.dart';

import 'dictionary_filter.dart';
import 'word.dart';

class DictionaryFilterPanel extends StatelessWidget {
  const DictionaryFilterPanel({
    super.key,
    required this.filter,
    required this.onChanged,
    required this.onReset,
    required this.canReset,
    this.showLevels = false,
  });

  final DictionaryFilter filter;
  final VoidCallback onChanged;
  final VoidCallback onReset;
  final bool canReset;
  final bool showLevels;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: const Text('Фильтры и сортировка'),
      subtitle: filter.isActive ? const Text('Есть выбранные параметры') : null,
      children: [
        if (showLevels)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final level in [null, ...dictionaryLevels])
                  ChoiceChip(
                    label: Text(level == null ? 'Все уровни' : 'HSK $level'),
                    selected: filter.hskLevel == level,
                    onSelected: (_) {
                      filter.hskLevel = level;
                      onChanged();
                    },
                  ),
              ],
            ),
          ),
        DropdownButtonFormField<int>(
          key: ValueKey(filter.category),
          initialValue: filter.category?.index ?? -1,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Категория'),
          items: [
            const DropdownMenuItem(value: -1, child: Text('Все категории')),
            for (final category in WordCategory.values)
              DropdownMenuItem(
                value: category.index,
                child: Text(category.label, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (index) {
            if (index == null) return;
            filter.category = index == -1 ? null : WordCategory.values[index];
            onChanged();
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<DictionarySort>(
          key: ValueKey(filter.sort),
          initialValue: filter.sort,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Порядок слов'),
          items: [
            for (final sort in DictionarySort.values)
              DropdownMenuItem(value: sort, child: Text(sort.label)),
          ],
          onChanged: (sort) {
            if (sort == null) return;
            filter.sort = sort;
            onChanged();
          },
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: canReset ? onReset : null,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Сбросить всё'),
          ),
        ),
      ],
    );
  }
}
