import 'exams/exam_repository.dart';
import 'exams/exam_statistics_repository.dart';
import 'profile/learning_profile_repository.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import 'accounts/account_repository.dart';
import 'accounts/account_scope.dart';
import 'accounts/api_client.dart';
import 'storage/study_storage_scope.dart';
import 'progress/progress_sync.dart';
import 'progress/progress_restore.dart';
import 'progress/automatic_sync.dart';

import 'content/installed_content_repository.dart';
import 'content/content_scope.dart';
import 'characters/study_character.dart';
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
  final _account = AccountRepository();
  late Future<void> _loading = _account.initialize();

  @override
  void dispose() {
    _account.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _loading,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done ||
          snapshot.hasError) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: Center(
              child: snapshot.hasError
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Не удалось прочитать данные входа.'),
                        TextButton(
                          onPressed: () =>
                              setState(() => _loading = _account.initialize()),
                          child: const Text('Повторить'),
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(),
            ),
          ),
        );
      }
      return AccountScope(
        repository: _account,
        child: ListenableBuilder(
          listenable: _account,
          builder: (_, _) => StudyStorageScope(
            storageKey: _account.storageKey,
            child: _StudyApp(
              key: ValueKey(_account.storageKey),
              storageKey: _account.storageKey,
              account: _account,
            ),
          ),
        ),
      );
    },
  );
}

Future<void> _closingStudy = Future.value();

class _StudyApp extends StatefulWidget {
  const _StudyApp({super.key, required this.storageKey, required this.account});

  final String storageKey;
  final AccountRepository account;

  @override
  State<_StudyApp> createState() => _StudyAppState();
}

class _StudyAppState extends State<_StudyApp> with WidgetsBindingObserver {
  late final _database = AppDatabase(null, widget.storageKey);
  late final _sync = ProgressSync(_database, widget.account, widget.storageKey);
  late final _automaticSync = AutomaticSync(_database, widget.account, _sync);
  late final _content = InstalledContentRepository(_database);
  late final _contentReady = _content.initialize();
  late final _wordRepository = CatalogWordRepository(_database, _content);
  late final _resultRepository = LocalExerciseResultRepository(_database);
  late final _srsRepository = LocalSrsRepository(
    _database,
    characters: () => _content.catalog?.characters ?? studyCharacters,
  );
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
    WidgetsBinding.instance.addObserver(this);
    _sync.onLearningChanged = _reminders.refresh;
    _sync.onRestore = () => ProgressRestore(
      _database,
      widget.account,
      _content,
      widget.storageKey,
    ).receive();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _closingStudy;
      if (!mounted) return;
      unawaited(_reminders.start());
      unawaited(_refreshAccount());
      await _contentReady;
      if (mounted) _automaticSync.start();
    });
  }

  Future<void> _refreshAccount() async {
    if (widget.account.busy) return;
    try {
      await widget.account.refreshProfile();
    } on ApiException {
      return;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshAccount());
      _automaticSync.resume();
    } else {
      _automaticSync.pause();
    }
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
    WidgetsBinding.instance.removeObserver(this);
    _closingStudy = _closeStudy().catchError((Object _) {});
    super.dispose();
  }

  Future<void> _closeStudy() async {
    try {
      await _automaticSync.shutdown();
      await _reminders.shutdown();
    } finally {
      await _content.shutdown();
      await _sync.shutdown();
      await _database.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContentScope(
      repository: _content,
      child: ProgressSyncScope(
        sync: _sync,
        child: FutureBuilder<void>(
          future: _contentReady,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const MaterialApp(
                home: Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                ),
              );
            }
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
          },
        ),
      ),
    );
  }
}
