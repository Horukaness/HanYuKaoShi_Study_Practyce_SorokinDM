import 'package:flutter/material.dart';

import '../content/content_scope.dart';
import '../lessons/lesson_progress.dart';
import '../lessons/lesson_summary.dart';

class HomeProgressCard extends StatelessWidget {
  const HomeProgressCard({
    super.key,
    required this.levels,
    required this.exercises,
  });

  final Stream<int?> levels;
  final Stream<List<CompletedExercise>> exercises;

  @override
  Widget build(BuildContext context) {
    final catalog = ContentScope.maybeOf(context)?.catalog;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<int?>(
          stream: levels,
          builder: (context, level) => StreamBuilder<List<CompletedExercise>>(
            stream: exercises,
            builder: (context, results) {
              if (level.hasError || results.hasError) {
                return const Text('Не удалось загрузить прогресс');
              }
              if (level.connectionState == ConnectionState.waiting ||
                  !results.hasData) {
                return const LinearProgressIndicator();
              }
              final progress = lessonSummary(
                results.data!,
                catalog,
                level: level.data,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    level.data == null ? 'Все уровни' : 'HSK ${level.data}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (level.data == null)
                    const Text('Выберите свой уровень в профиле'),
                  const SizedBox(height: 8),
                  if (progress.total == 0)
                    const Text('В этом пакете нет уроков для выбранного уровня')
                  else ...[
                    Text(
                      'Пройдено уроков: ${progress.completed} из ${progress.total}',
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: progress.fraction),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
