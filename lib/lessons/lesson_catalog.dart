import 'package:flutter/material.dart';

import '../content/content_scope.dart';
import '../content/catalog_lessons_screen.dart';
import '../content/catalog_practice_screen.dart';

import '../dictionary/word_repository.dart';
import 'exercise_result_repository.dart';
import 'lesson_screen.dart';
import 'local_lessons.dart';
import 'lesson_progress.dart';
import 'lesson_topics_screen.dart';

class LessonCatalog extends StatefulWidget {
  const LessonCatalog({
    super.key,
    required this.wordRepository,
    required this.resultRepository,
    this.topic,
    this.initialLevel = 1,
  });

  final WordRepository wordRepository;
  final ExerciseResultRepository resultRepository;
  final String? topic;
  final int initialLevel;

  @override
  State<LessonCatalog> createState() => _LessonCatalogState();
}

class _LessonCatalogState extends State<LessonCatalog> {
  int _hskLevel = 1;
  late Stream<List<CompletedExercise>> _completedExercises;

  @override
  void initState() {
    super.initState();
    _hskLevel = widget.initialLevel;
    if (widget.topic != null) {
      final matches = localLessons.where(
        (lesson) => lesson.topic == widget.topic,
      );
      if (matches.isNotEmpty) _hskLevel = matches.first.hskLevel;
    }
    _completedExercises = widget.resultRepository.watchCompletedExercises();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ContentScope.maybeOf(context)?.catalog;
    if (catalog != null && widget.topic != null) {
      return CatalogPracticeScreen(
        catalog: catalog,
        results: widget.resultRepository,
        mode: CatalogPractice.thematic,
      );
    }
    if (catalog != null) {
      return CatalogLessonsScreen(
        catalog: catalog,
        words: widget.wordRepository,
        results: widget.resultRepository,
        initialLevel: widget.initialLevel,
      );
    }
    return StreamBuilder<List<CompletedExercise>>(
      stream: _completedExercises,
      builder: _buildCatalog,
    );
  }

  Widget _buildCatalog(
    BuildContext context,
    AsyncSnapshot<List<CompletedExercise>> snapshot,
  ) {
    final lessons = localLessons.where(
      (lesson) =>
          lesson.hskLevel == _hskLevel &&
          (widget.topic == null || lesson.topic == widget.topic),
    );
    return Scaffold(
      appBar: AppBar(title: Text(widget.topic ?? 'Уроки HSK 2.0')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (widget.topic == null)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.category_outlined),
                      title: const Text('Тематические задания'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => LessonTopicsScreen(
                            wordRepository: widget.wordRepository,
                            resultRepository: widget.resultRepository,
                          ),
                        ),
                      ),
                    ),
                  ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final level in [1, 2, 3])
                      if (widget.topic == null ||
                          localLessons.any(
                            (lesson) =>
                                lesson.topic == widget.topic &&
                                lesson.hskLevel == level,
                          ))
                        ChoiceChip(
                          label: Text('HSK $level'),
                          selected: level == _hskLevel,
                          onSelected: (_) => setState(() => _hskLevel = level),
                        ),
                  ],
                ),
                const SizedBox(height: 16),
                if (lessons.isEmpty)
                  const Text('Для выбранного уровня заданий пока нет'),
                if (snapshot.hasError) ...[
                  const Text('Не удалось загрузить прогресс'),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _completedExercises = widget.resultRepository
                            .watchCompletedExercises();
                      });
                    },
                    child: const Text('Повторить загрузку прогресса'),
                  ),
                ] else if (!snapshot.hasData)
                  const LinearProgressIndicator(
                    semanticsLabel: 'Загрузка прогресса',
                  ),
                for (final lesson in lessons)
                  Card(
                    child: ListTile(
                      title: Text(lesson.title),
                      subtitle: snapshot.hasData && !snapshot.hasError
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Выполнено верно: ${LessonProgress.forLesson(lesson, snapshot.data!).completed} из ${lesson.exerciseIds.length} упражнений',
                                ),
                                LinearProgressIndicator(
                                  value: LessonProgress.forLesson(
                                    lesson,
                                    snapshot.data!,
                                  ).fraction,
                                  semanticsLabel: 'Прогресс урока',
                                ),
                                if (LessonProgress.forLesson(
                                  lesson,
                                  snapshot.data!,
                                ).isComplete)
                                  const Text('Урок пройден'),
                              ],
                            )
                          : Text(
                              'HSK ${lesson.hskLevel} · Теория и упражнения',
                            ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => LessonScreen(
                            lesson: lesson,
                            wordRepository: widget.wordRepository,
                            resultRepository: widget.resultRepository,
                          ),
                        ),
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
