import 'package:flutter/material.dart';

import '../dictionary/word_repository.dart';
import '../lessons/exercise_result_repository.dart';
import '../lessons/lesson_progress.dart';
import 'catalog_lesson_screen.dart';
import 'course_route.dart';
import 'installed_catalog.dart';
import 'lesson_review_screen.dart';

class CourseRouteScreen extends StatelessWidget {
  const CourseRouteScreen({
    super.key,
    required this.catalog,
    required this.level,
    required this.words,
    required this.results,
  });
  final InstalledCatalog catalog;
  final int level;
  final WordRepository words;
  final ExerciseResultRepository results;

  void _open(BuildContext context, CatalogLesson lesson) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => lesson.isReview
            ? LessonReviewScreen(
                catalog: catalog,
                lesson: lesson,
                results: results,
              )
            : CatalogLessonScreen(
                catalog: catalog,
                lesson: lesson,
                words: words,
                results: results,
                route: CourseRoute(catalog, level),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final route = CourseRoute(catalog, level);
    if (route.steps.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Учебный маршрут HSK $level')),
        body: const Center(
          child: Text('В установленном пакете нет маршрута этого уровня.'),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text('Учебный маршрут HSK $level')),
      body: StreamBuilder<List<CompletedExercise>>(
        stream: results.watchCompletedExercises(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Не удалось прочитать прогресс. Откройте маршрут повторно.',
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final completed = snapshot.data!;
          final count = route.completed(completed);
          final next = route.next(completed);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Пройдено: $count из ${route.steps.length}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              LinearProgressIndicator(
                value: route.steps.isEmpty ? 0 : count / route.steps.length,
              ),
              const SizedBox(height: 12),
              if (next != null)
                FilledButton.icon(
                  onPressed: () => _open(context, next),
                  icon: const Icon(Icons.play_arrow),
                  label: Text(
                    count == 0
                        ? 'Начать обучение'
                        : 'Продолжить: ${next.title}',
                  ),
                )
              else
                const Text('Маршрут завершён. Можно повторить любой блок.'),
              for (final block in route.blocks) ...[
                const SizedBox(height: 20),
                Text(
                  'Блок ${block.number}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (final lesson in block.steps)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        route.complete(lesson, completed)
                            ? Icons.check_circle
                            : lesson.isReview
                            ? Icons.quiz_outlined
                            : Icons.school_outlined,
                      ),
                      title: Text(lesson.title),
                      subtitle: Text(
                        lesson.isReview
                            ? 'Смешанное итоговое занятие'
                            : route.complete(lesson, completed)
                            ? 'Пройдено · можно повторить'
                            : 'Теория и упражнения',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open(context, lesson),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
