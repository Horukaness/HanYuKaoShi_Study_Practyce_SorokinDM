import 'exams/exam_catalog_screen.dart';
import 'exams/exam_statistics_repository.dart';
import 'profile/learning_profile_repository.dart';
import 'profile/home_progress_card.dart';

import 'package:flutter/material.dart';

import 'dictionary/dictionary_page.dart';
import 'dictionary/word_repository.dart';
import 'lessons/exercise_result_repository.dart';
import 'lessons/lesson_catalog.dart';
import 'profile/learning_profile_screen.dart';
import 'srs/srs_queue_screen.dart';
import 'srs/srs_scope.dart';
import 'characters/character_trainer_screen.dart';
import 'lessons/lesson_topics_screen.dart';
import 'profile/study_activity_repository.dart';
import 'reminders/reminder_controller.dart';
import 'practice/practice_screen.dart';
import 'diagnostics/diagnostic_repository.dart';
import 'diagnostics/diagnostic_draft_repository.dart';
import 'diagnostics/diagnostic_screen.dart';
import 'exams/reading_exam_screen.dart';
import 'exams/reading_draft_repository.dart';

class MainMenu extends StatefulWidget {
  const MainMenu({
    super.key,
    required this.wordRepository,
    required this.resultRepository,
    required this.activityRepository,
    required this.reminders,
    required this.diagnostics,
    required this.diagnosticDrafts,
    required this.readingDrafts,
    required this.profile,
    required this.examStatistics,
  });

  final WordRepository wordRepository;
  final ExerciseResultRepository resultRepository;
  final StudyActivityRepository activityRepository;
  final ReminderController reminders;
  final DiagnosticRepository diagnostics;
  final DiagnosticDraftRepository diagnosticDrafts;
  final ReadingDraftRepository readingDrafts;
  final LearningProfileRepository profile;
  final ExamStatisticsRepository examStatistics;

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  void _popActiveTab(int tab, GlobalKey<NavigatorState> key, Object? result) {
    if (_selectedTab == tab && key.currentState?.canPop() == true) {
      key.currentState!.maybePop(result);
    }
  }

  final _homeNavigator = GlobalKey<NavigatorState>();
  final _lessonNavigator = GlobalKey<NavigatorState>();
  final _profileNavigator = GlobalKey<NavigatorState>();
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedTab,
        children: [
          NavigatorPopHandler<Object?>(
            enabled: _selectedTab == 0,
            onPopWithResult: (result) =>
                _popActiveTab(0, _homeNavigator, result),
            child: Navigator(
              key: _homeNavigator,
              onGenerateRoute: (settings) => MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => _HomeScreen(
                  profile: widget.profile,
                  wordRepository: widget.wordRepository,
                  resultRepository: widget.resultRepository,
                  diagnostics: widget.diagnostics,
                  diagnosticDrafts: widget.diagnosticDrafts,
                  readingDrafts: widget.readingDrafts,
                ),
              ),
            ),
          ),
          NavigatorPopHandler<Object?>(
            enabled: _selectedTab == 1,
            onPopWithResult: (result) =>
                _popActiveTab(1, _lessonNavigator, result),
            child: Navigator(
              key: _lessonNavigator,
              onGenerateRoute: (settings) => MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => LessonCatalog(
                  wordRepository: widget.wordRepository,
                  resultRepository: widget.resultRepository,
                ),
              ),
            ),
          ),
          NavigatorPopHandler<Object?>(
            enabled: _selectedTab == 2,
            onPopWithResult: (result) =>
                _popActiveTab(2, _profileNavigator, result),
            child: Navigator(
              key: _profileNavigator,
              onGenerateRoute: (settings) => MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => LearningProfileScreen(
                  profile: widget.profile,
                  examStatistics: widget.examStatistics,
                  repository: widget.resultRepository,
                  activityRepository: widget.activityRepository,
                  reminders: widget.reminders,
                  diagnostics: widget.diagnostics,
                  diagnosticDrafts: widget.diagnosticDrafts,
                  words: widget.wordRepository,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Главная',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            label: 'Уроки',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}

class _HomeScreen extends StatelessWidget {
  final LearningProfileRepository profile;
  const _HomeScreen({
    required this.profile,
    required this.wordRepository,
    required this.resultRepository,
    required this.diagnostics,
    required this.diagnosticDrafts,
    required this.readingDrafts,
  });

  final WordRepository wordRepository;
  final ExerciseResultRepository resultRepository;
  final DiagnosticRepository diagnostics;
  final DiagnosticDraftRepository diagnosticDrafts;
  final ReadingDraftRepository readingDrafts;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Главная')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                HomeProgressCard(
                  levels: profile.watchLevel(),
                  exercises: resultRepository.watchCompletedExercises(),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.assignment_outlined),
                    title: const Text('Пробные экзамены HSK 2.0'),
                    subtitle: const Text(
                      'Аудирование, чтение и общий результат',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const ExamCatalogScreen(),
                      ),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.timer_outlined),
                    title: const Text('HSK 1 · Чтение'),
                    subtitle: const Text(
                      '20 заданий с таймером и разбором ответов',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => ReadingExamScreen(
                          results: resultRepository,
                          drafts: readingDrafts,
                        ),
                      ),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.fact_check_outlined),
                    title: const Text('Диагностика уровня'),
                    subtitle: const Text('Определить, с каких уроков начать'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => DiagnosticScreen(
                          repository: diagnostics,
                          drafts: diagnosticDrafts,
                          words: wordRepository,
                          results: resultRepository,
                        ),
                      ),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.auto_stories_outlined),
                    title: const Text('Практика'),
                    subtitle: const Text(
                      'Аудирование, диалоги и работа над ошибками',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => PracticeScreen(
                          words: wordRepository,
                          results: resultRepository,
                          srs: SrsScope.of(context),
                        ),
                      ),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.category_outlined),
                    title: const Text('Тематические задания'),
                    subtitle: const Text('Знакомство, еда и учёба'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => LessonTopicsScreen(
                          wordRepository: wordRepository,
                          resultRepository: resultRepository,
                        ),
                      ),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.draw_outlined),
                    title: const Text('Иероглифы'),
                    subtitle: const Text('Порядок черт и практика написания'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const CharacterTrainerScreen(),
                      ),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.repeat),
                    title: const Text('Повторение'),
                    subtitle: const Text('Слова и иероглифы в SRS'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => SrsQueueScreen(
                          repository: SrsScope.of(context),
                          wordRepository: wordRepository,
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  'HanYuKaoShi',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: const Text('Словарь'),
                    subtitle: const Text('HSK 2.0 · Уровни 1–3'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) =>
                            DictionaryPage(repository: wordRepository),
                      ),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.school_outlined),
                    title: const Text('Уроки'),
                    subtitle: const Text('Теория и упражнения HSK 1–3'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => LessonCatalog(
                          wordRepository: wordRepository,
                          resultRepository: resultRepository,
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
