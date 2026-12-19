import 'package:flutter/material.dart';

import '../dictionary/word_repository.dart';
import '../lessons/exercise_result_repository.dart';
import 'catalog_lesson_screen.dart';
import 'installed_catalog.dart';
import '../lessons/lesson_progress.dart';
import 'catalog_lesson_progress.dart';
import 'catalog_practice_screen.dart';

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
  late Stream<List<CompletedExercise>> _completed = widget.results
      .watchCompletedExercises();
  @override
  void didUpdateWidget(CatalogLessonsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.results != widget.results) {
      _completed = widget.results.watchCompletedExercises();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lessons = widget.catalog.lessons
        .where((lesson) => lesson.level == _level)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Уроки HSK 2.0')),
      body: StreamBuilder<List<CompletedExercise>>(
        stream: _completed,
        builder: (context, snapshot) => SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(
                leading: const Icon(Icons.category_outlined),
                title: const Text('Тематические задания'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => CatalogPracticeScreen(
                      catalog: widget.catalog,
                      results: widget.results,
                      mode: CatalogPractice.thematic,
                    ),
                  ),
                ),
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const LinearProgressIndicator(),
              if (snapshot.hasError)
                TextButton(
                  onPressed: () => setState(
                    () => _completed = widget.results.watchCompletedExercises(),
                  ),
                  child: const Text('Не удалось загрузить прогресс. Повторить'),
                ),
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
                _lesson(lesson, snapshot.hasError ? null : snapshot.data),
            ],
          ),
        ),
      ),
    );
  }

  Widget _lesson(CatalogLesson lesson, List<CompletedExercise>? completed) {
    final progress = CatalogLessonProgress(
      lesson,
      widget.catalog.versionId,
      completed ?? [],
    );
    return Card(
      child: ListTile(
        title: Text(lesson.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              completed == null
                  ? 'Прогресс пока недоступен'
                  : progress.isComplete
                  ? 'Урок пройден'
                  : 'Выполнено: ${progress.completed} из ${progress.total}',
            ),
            if (completed != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: LinearProgressIndicator(value: progress.fraction),
              ),
          ],
        ),
        trailing: Icon(
          completed != null && progress.isComplete
              ? Icons.check_circle
              : Icons.chevron_right,
          color: completed != null && progress.isComplete
              ? Theme.of(context).colorScheme.primary
              : null,
        ),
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
    );
  }
}
