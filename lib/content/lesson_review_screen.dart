import 'package:flutter/material.dart';

import '../lessons/exercise_result.dart';
import '../lessons/exercise_result_repository.dart';
import 'catalog_lesson_screen.dart';
import 'installed_catalog.dart';

class LessonReviewScreen extends StatefulWidget {
  const LessonReviewScreen({
    super.key,
    required this.catalog,
    required this.lesson,
    required this.results,
  });
  final InstalledCatalog catalog;
  final CatalogLesson lesson;
  final ExerciseResultRepository results;
  @override
  State<LessonReviewScreen> createState() => _LessonReviewScreenState();
}

class _LessonReviewScreenState extends State<LessonReviewScreen> {
  final _answers = <String, ExerciseResult>{};
  int _attempt = 0;
  int _index = 0;
  bool _finished = false;

  @override
  Widget build(BuildContext context) {
    final answers = _answers;
    final tasks = widget.lesson.tasks;
    if (_finished) {
      final correct = tasks
          .where((task) => answers[task.id]?.isCorrect == true)
          .length;
      return Scaffold(
        appBar: AppBar(title: const Text('Итог занятия')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              widget.lesson.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            Text('Правильно: $correct из ${tasks.length}'),
            Text('Результат: ${(100 * correct / tasks.length).round()}%'),
            const SizedBox(height: 16),
            for (final task in tasks)
              ListTile(
                leading: Icon(
                  answers[task.id]?.isCorrect == true
                      ? Icons.check_circle
                      : Icons.cancel_outlined,
                ),
                title: Text(task.prompt),
                subtitle: Text(
                  'Ваш ответ: ${answers[task.id]?.selectedAnswer ?? 'Нет ответа'}\nПравильный ответ: ${task.correctAnswer}',
                ),
              ),
            FilledButton(
              onPressed: () => setState(() {
                _answers.clear();
                _attempt++;
                _index = 0;
                _finished = false;
              }),
              child: const Text('Повторить занятие'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Вернуться к урокам'),
            ),
          ],
        ),
      );
    }
    if (tasks.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('В занятии нет заданий.')),
      );
    }
    final task = tasks[_index];
    final saved = answers.containsKey(task.id);
    return Scaffold(
      body: CatalogTaskScreen(
        key: ValueKey('$_attempt/${task.id}'),
        catalog: widget.catalog,
        lesson: widget.lesson,
        task: task,
        results: widget.results,
        onSaved: (result) {
          if (mounted) setState(() => _answers[result.exerciseId] = result);
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Задание ${_index + 1} из ${tasks.length}'),
              FilledButton(
                onPressed: saved
                    ? () => setState(() {
                        if (_index + 1 == tasks.length) {
                          _finished = true;
                        } else {
                          _index++;
                        }
                      })
                    : null,
                child: Text(
                  _index + 1 == tasks.length
                      ? 'Показать результат'
                      : 'Следующее задание',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
