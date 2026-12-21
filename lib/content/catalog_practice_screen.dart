import 'package:flutter/material.dart';

import '../lessons/exercise_result_repository.dart';
import '../lessons/lesson_progress.dart';
import 'catalog_lesson_progress.dart';
import 'catalog_lesson_screen.dart';
import 'installed_catalog.dart';

enum CatalogPractice { listening, dialogue, thematic }

class CatalogPracticeScreen extends StatefulWidget {
  const CatalogPracticeScreen({
    super.key,
    required this.catalog,
    required this.results,
    required this.mode,
  });
  final InstalledCatalog catalog;
  final ExerciseResultRepository results;
  final CatalogPractice mode;

  @override
  State<CatalogPracticeScreen> createState() => _CatalogPracticeScreenState();
}

class _CatalogPracticeScreenState extends State<CatalogPracticeScreen> {
  int _level = 1;
  late final _completed = widget.results.watchCompletedExercises();

  bool _include(CatalogLesson lesson, CatalogTask task) =>
      switch (widget.mode) {
        CatalogPractice.listening => task.audio != null,
        CatalogPractice.dialogue => lesson.isDialogue,
        CatalogPractice.thematic => lesson.isThematic,
      };

  @override
  Widget build(BuildContext context) {
    final entries = [
      for (final lesson in widget.catalog.lessons)
        for (final task in lesson.tasks)
          if (task.level == _level && _include(lesson, task)) (lesson, task),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(switch (widget.mode) {
          CatalogPractice.listening => 'Задания на слух',
          CatalogPractice.dialogue => 'Мини-диалоги',
          CatalogPractice.thematic => 'Тематические задания',
        }),
      ),
      body: StreamBuilder<List<CompletedExercise>>(
        stream: _completed,
        builder: (context, snapshot) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final level in [1, 2, 3, 4])
                  ChoiceChip(
                    label: Text('HSK $level'),
                    selected: _level == level,
                    onSelected: (_) => setState(() => _level = level),
                  ),
              ],
            ),
            if (entries.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'В установленном пакете нет заданий этого вида для выбранного уровня.',
                ),
              ),
            for (final (lesson, task) in entries)
              Card(
                child: ListTile(
                  title: Text(lesson.title),
                  subtitle: Text(
                    task.prompt,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Icon(
                    CatalogLessonProgress(
                          lesson,
                          widget.catalog.versionId,
                          snapshot.data ?? [],
                        ).completedIds.contains(task.id)
                        ? Icons.check_circle
                        : Icons.chevron_right,
                  ),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => CatalogTaskScreen(
                        catalog: widget.catalog,
                        lesson: lesson,
                        task: task,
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
