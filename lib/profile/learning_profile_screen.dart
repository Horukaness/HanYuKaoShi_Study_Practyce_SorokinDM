import 'package:flutter/material.dart';

import '../lessons/exercise_history_screen.dart';
import '../lessons/exercise_result_repository.dart';
import '../lessons/learning_statistics.dart';
import '../lessons/lesson_progress.dart';
import '../lessons/local_lessons.dart';
import 'study_activity_repository.dart';
import 'study_calendar_screen.dart';
import '../reminders/reminder_controller.dart';
import '../reminders/reminder_settings_screen.dart';

class LearningProfileScreen extends StatefulWidget {
  const LearningProfileScreen({
    super.key,
    required this.repository,
    required this.activityRepository,
    required this.reminders,
  });

  final ExerciseResultRepository repository;
  final StudyActivityRepository activityRepository;
  final ReminderController reminders;

  @override
  State<LearningProfileScreen> createState() => _LearningProfileScreenState();
}

class _LearningProfileScreenState extends State<LearningProfileScreen> {
  late Stream<LearningStatistics> _statistics;
  late Stream<List<CompletedExercise>> _completedExercises;

  @override
  void initState() {
    super.initState();
    _statistics = widget.repository.watchStatistics();
    _completedExercises = widget.repository.watchCompletedExercises();
  }

  void _reload() {
    setState(() {
      _statistics = widget.repository.watchStatistics();
      _completedExercises = widget.repository.watchCompletedExercises();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.calendar_month_outlined),
                    title: const Text('Календарь занятий'),
                    subtitle: const Text('Задания и повторения по дням'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => StudyCalendarScreen(
                          repository: widget.activityRepository,
                        ),
                      ),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text('Напоминания'),
                    subtitle: const Text('Время повторения SRS'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => ReminderSettingsScreen(
                          controller: widget.reminders,
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  'Статистика занятий',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                StreamBuilder<LearningStatistics>(
                  stream: _statistics,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Text('Не удалось загрузить статистику');
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final statistics = snapshot.data!;
                    return Card.filled(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Попыток: ${statistics.attempts}'),
                            Text(
                              'Верных ответов: ${statistics.correctAnswers} из ${statistics.totalQuestions}',
                            ),
                            Text(
                              'Точность: ${(statistics.accuracy * 100).round()}%',
                            ),
                            Text('Дней с заданиями: ${statistics.studyDays}'),
                            if (statistics.attempts == 0)
                              const Text(
                                'Выполните упражнение, чтобы появились результаты.',
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                StreamBuilder<List<CompletedExercise>>(
                  stream: _completedExercises,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Text('Не удалось загрузить прогресс');
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final completed = localLessons
                        .where(
                          (lesson) => LessonProgress.forLesson(
                            lesson,
                            snapshot.data!,
                          ).isComplete,
                        )
                        .length;
                    return Text(
                      'Пройдено уроков: $completed из ${localLessons.length}',
                    );
                  },
                ),
                TextButton(
                  onPressed: _reload,
                  child: const Text('Обновить данные'),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) =>
                          ExerciseHistoryScreen(repository: widget.repository),
                    ),
                  ),
                  child: const Text('История попыток'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
