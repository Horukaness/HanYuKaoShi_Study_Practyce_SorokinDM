import 'exams/exam_repository.dart';
import 'exams/exam_statistics_repository.dart';
import 'profile/learning_profile_repository.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import 'dictionary/local_word_repository.dart';
import 'lessons/local_exercise_result_repository.dart';
import 'main_menu.dart';
import 'storage/app_database.dart';
import 'srs/local_srs_repository.dart';
import 'srs/srs_scope.dart';
import 'srs/srs_queue_screen.dart';
import 'profile/study_activity_repository.dart';
import 'reminders/reminder_repository.dart';
import 'reminders/reminder_controller.dart';
import 'reminders/notification_gateway.dart';
import 'diagnostics/diagnostic_repository.dart';
import 'diagnostics/diagnostic_draft_repository.dart';
import 'exams/reading_draft_repository.dart';
import 'exams/exam_review_repository.dart';
import 'exams/exam_review_scope.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HanYuKaoShiApp());
}

class HanYuKaoShiApp extends StatefulWidget {
  const HanYuKaoShiApp({super.key});

  @override
  State<HanYuKaoShiApp> createState() => _HanYuKaoShiAppState();
}

class _HanYuKaoShiAppState extends State<HanYuKaoShiApp> {
  final _database = AppDatabase();
  late final _wordRepository = LocalWordRepository(_database);
  late final _resultRepository = LocalExerciseResultRepository(_database);
  late final _srsRepository = LocalSrsRepository(_database);
  late final _activityRepository = LocalStudyActivityRepository(_database);
  late final _diagnosticRepository = LocalDiagnosticRepository(_database);
  late final _diagnosticDrafts = LocalDiagnosticDraftRepository(_database);
  late final _readingDrafts = LocalReadingDraftRepository(_database);
  late final _readingReviews = LocalExamReviewRepository(_database);
  late final _exams = LocalExamRepository(_database, _resultRepository);
  late final _profile = LocalLearningProfileRepository(_database);
  late final _examStatistics = LocalExamStatisticsRepository(_database);
  final _navigator = GlobalKey<NavigatorState>();
  late final _reminders = ReminderController(
    repository: LocalReminderRepository(_database),
    notifications: AndroidNotificationGateway(onTap: _openReviews),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_reminders.start());
  }

  void _openReviews() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _navigator.currentState?.push<void>(
        MaterialPageRoute(
          builder: (_) => SrsQueueScreen(
            repository: _srsRepository,
            wordRepository: _wordRepository,
          ),
        ),
      );
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    _reminders.dispose();
    unawaited(_database.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SrsScope(
      repository: _srsRepository,
      child: ExamStoreScope(
        repository: _exams,
        child: ExamReviewScope(
          repository: _readingReviews,
          child: MaterialApp(
            navigatorKey: _navigator,
            title: '汉语考试 (HanYuKaoShi)-Тренажёр',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF98372A),
              ),
            ),
            home: MainMenu(
              profile: _profile,
              examStatistics: _examStatistics,
              wordRepository: _wordRepository,
              resultRepository: _resultRepository,
              activityRepository: _activityRepository,
              reminders: _reminders,
              diagnostics: _diagnosticRepository,
              diagnosticDrafts: _diagnosticDrafts,
              readingDrafts: _readingDrafts,
            ),
          ),
        ),
      ),
    );
  }
}
