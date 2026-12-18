import 'package:flutter/material.dart';

import '../accounts/account_card.dart';
import '../content/content_download_screen.dart';
import '../content/content_scope.dart';

import '../lessons/exercise_history_screen.dart';
import '../lessons/exercise_result_repository.dart';
import '../lessons/learning_statistics.dart';
import '../lessons/lesson_progress.dart';
import '../lessons/local_lessons.dart';
import 'study_activity_repository.dart';
import 'study_calendar_screen.dart';
import '../reminders/reminder_controller.dart';
import '../reminders/reminder_settings_screen.dart';
import '../diagnostics/diagnostic_attempt.dart';
import '../diagnostics/diagnostic_repository.dart';
import '../diagnostics/diagnostic_draft_repository.dart';
import '../diagnostics/diagnostic_screen.dart';
import '../dictionary/word_repository.dart';
import 'learning_profile_repository.dart';
import 'learning_level_card.dart';
import '../progress/progress_sync_screen.dart';
import '../exams/exam_statistics_repository.dart';
import '../exams/exam_statistics_screen.dart';

class LearningProfileScreen extends StatefulWidget {
  const LearningProfileScreen({
    super.key,
    required this.repository,
    required this.activityRepository,
    required this.reminders,
    required this.diagnostics,
    required this.diagnosticDrafts,
    required this.words,
    required this.profile,
    required this.examStatistics,
  });

  final ExerciseResultRepository repository;
  final StudyActivityRepository activityRepository;
  final ReminderController reminders;
  final DiagnosticRepository diagnostics;
  final DiagnosticDraftRepository diagnosticDrafts;
  final WordRepository words;
  final LearningProfileRepository profile;
  final ExamStatisticsRepository examStatistics;

  @override
  State<LearningProfileScreen> createState() => _LearningProfileScreenState();
}

class _LearningProfileScreenState extends State<LearningProfileScreen> {
  late Stream<LearningStatistics> _statistics;
  late Stream<List<CompletedExercise>> _completedExercises;
  late Stream<List<DiagnosticAttempt>> _diagnosticHistory;
  late Stream<LearningMaterialsCount> _materials;

  @override
  void initState() {
    super.initState();
    _statistics = widget.repository.watchStatistics();
    _completedExercises = widget.repository.watchCompletedExercises();
    _diagnosticHistory = widget.diagnostics.watchHistory(limit: 1);
    _materials = widget.profile.watchMaterials();
  }

  void _reload() {
    setState(() {
      _statistics = widget.repository.watchStatistics();
      _completedExercises = widget.repository.watchCompletedExercises();
      _diagnosticHistory = widget.diagnostics.watchHistory(limit: 1);
      _materials = widget.profile.watchMaterials();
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
                const AccountCard(),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.sync),
                    title: const Text('Синхронизация прогресса'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const ProgressSyncScreen(),
                      ),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.cloud_download_outlined),
                    title: const Text('Учебные материалы'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const ContentDownloadScreen(),
                      ),
                    ),
                  ),
                ),
                LearningLevelCard(
                  profile: widget.profile,
                  words: widget.words,
                  results: widget.repository,
                ),
                StreamBuilder<LearningMaterialsCount>(
                  stream: _materials,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return TextButton(
                        onPressed: _reload,
                        child: const Text(
                          'Не удалось загрузить материалы. Повторить',
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const LinearProgressIndicator();
                    }
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Изучаемые слова: ${snapshot.data!.words}'),
                            Text(
                              'Изучаемые иероглифы: ${snapshot.data!.characters}',
                            ),
                            const Text(
                              'Материалы, добавленные в интервальное повторение.',
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.assessment_outlined),
                    title: const Text('Статистика экзаменов'),
                    subtitle: const Text(
                      'Результаты и изменение баллов по уровням HSK',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => ExamStatisticsScreen(
                          repository: widget.examStatistics,
                        ),
                      ),
                    ),
                  ),
                ),
                StreamBuilder<List<DiagnosticAttempt>>(
                  stream: _diagnosticHistory,
                  builder: (context, snapshot) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.fact_check_outlined),
                      title: const Text('Входная диагностика'),
                      subtitle: Text(
                        snapshot.hasError
                            ? 'Не удалось загрузить рекомендацию'
                            : !snapshot.hasData
                            ? 'Загрузка рекомендации'
                            : snapshot.data!.isEmpty
                            ? 'Диагностика ещё не пройдена'
                            : 'Рекомендуемый старт: HSK ${snapshot.data!.first.recommendedLevel}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => DiagnosticScreen(
                            repository: widget.diagnostics,
                            drafts: widget.diagnosticDrafts,
                            words: widget.words,
                            results: widget.repository,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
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
                    final catalog = ContentScope.maybeOf(context)?.catalog;
                    if (catalog != null) {
                      final completed = catalog.lessons
                          .where(
                            (lesson) =>
                                lesson.tasks.isNotEmpty &&
                                lesson.tasks.every(
                                  (task) => snapshot.data!.any(
                                    (result) =>
                                        result.lessonId == lesson.id &&
                                        result.exerciseId == task.id &&
                                        result.contentVersion ==
                                            catalog.versionId,
                                  ),
                                ),
                          )
                          .length;
                      return Text(
                        'Пройдено уроков: $completed из ${catalog.lessons.length}',
                      );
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
