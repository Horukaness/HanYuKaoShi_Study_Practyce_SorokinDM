import 'package:flutter/material.dart';

import '../dictionary/word_repository.dart';
import '../lessons/exercise_result_repository.dart';
import 'catalog_lesson_screen.dart';
import 'installed_catalog.dart';

class CatalogLessonsScreen extends StatefulWidget {
  const CatalogLessonsScreen({
    super.key,
    required this.catalog,
    required this.words,
    required this.results,
    this.initialLevel = 1,
  });
  final InstalledCatalog catalog;
  final WordRepository words;
  final ExerciseResultRepository results;
  final int initialLevel;
  @override
  State<CatalogLessonsScreen> createState() => _CatalogLessonsScreenState();
}

class _CatalogLessonsScreenState extends State<CatalogLessonsScreen> {
  late int _level = widget.initialLevel;
  @override
  Widget build(BuildContext context) {
    final lessons = widget.catalog.lessons
        .where((lesson) => lesson.level == _level)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Уроки HSK 2.0')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final level in [1, 2, 3])
                  ChoiceChip(
                    label: Text('HSK $level'),
                    selected: _level == level,
                    onSelected: (_) => setState(() => _level = level),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (lessons.isEmpty)
              const Text('В установленном пакете нет уроков этого уровня.'),
            for (final lesson in lessons)
              Card(
                child: ListTile(
                  title: Text(lesson.title),
                  subtitle: Text('Заданий: ${lesson.tasks.length}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => CatalogLessonScreen(
                        catalog: widget.catalog,
                        lesson: lesson,
                        words: widget.words,
                        results: widget.results,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
