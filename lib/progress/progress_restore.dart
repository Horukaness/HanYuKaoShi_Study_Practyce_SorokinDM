import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';

import '../accounts/account_repository.dart';
import '../accounts/api_client.dart';
import '../content/content_download_repository.dart';
import '../content/content_version.dart';
import '../content/installed_catalog.dart';
import '../content/installed_content_repository.dart';
import '../storage/app_database.dart';
import '../lessons/exercise_result.dart';
import '../lessons/exercise_answer.dart';
import '../lessons/exercise_type.dart';
import '../lessons/local_exercise_result_repository.dart';
import '../diagnostics/diagnostic_attempt.dart';
import '../diagnostics/diagnostic_repository.dart';
import '../exams/exam_session.dart';
import '../exams/exam_paper.dart';
import '../exams/exam_repository.dart';

class ProgressRestore {
  ProgressRestore(this.database, this.account, this.content, this.storageKey);
  final AppDatabase database;
  final AccountRepository account;
  final InstalledContentRepository content;
  final String storageKey;

  Future<InstalledCatalog> _catalog(String version) async {
    final server = account.session!.server;
    await content.initialize();
    final existing = content.version(version);
    if (existing != null && existing.download.server == server) return existing;
    Future<QueryRow?> stored() => database
        .customSelect(
          'SELECT * FROM content_packages WHERE server=? AND version_id=?',
          variables: [Variable(server.toString()), Variable(version)],
        )
        .getSingleOrNull();
    var row = await stored();
    if (row == null) {
      final manifest = ContentManifest.fromJson(
        await account.authorizedRequest(
          '/api/content/versions/$version/manifest',
          storageKey: storageKey,
          maxResponseBytes: 8 * 1024 * 1024,
        ),
      );
      final downloader = ContentDownloadRepository(
        accessToken: account.session!.tokens!.accessToken,
        directory: () async {
          final root = await getApplicationSupportDirectory();
          return Directory('${root.path}/accounts/$storageKey');
        },
      );
      try {
        final download = await downloader.download(
          server,
          manifest.version,
          cancellation: ApiCancellation(),
          onProgress: (_, _) {},
        );
        await content.install(download, activate: false);
      } finally {
        downloader.dispose();
      }
      row = await stored();
    }
    final download = DownloadedContent(
      server: server,
      directory: Directory(row!.read<String>('directory')),
      manifest: ContentManifest.fromJson(
        jsonDecode(row.read<String>('manifest_json')) as Map<String, dynamic>,
      ),
    );
    return InstalledCatalog(
      download: download,
      payload: row.read<String>('payload_json'),
    );
  }

  Future<void> receive() async {
    await database.customStatement(
      'CREATE TABLE IF NOT EXISTS progress_cursor(id INTEGER PRIMARY KEY CHECK(id=1),sequence INTEGER NOT NULL)',
    );
    var cursor =
        (await database
                .customSelect('SELECT sequence FROM progress_cursor WHERE id=1')
                .getSingleOrNull())
            ?.read<int>('sequence') ??
        0;
    while (true) {
      final response = await account.authorizedRequest(
        '/api/progress/results?after=$cursor&limit=20',
        storageKey: storageKey,
        maxResponseBytes: 16 * 1024 * 1024,
      );
      if (response['userId'] != account.session!.profile.id) {
        throw const ApiException('История принадлежит другой учётной записи.');
      }
      final items = (response['items'] as List).cast<Map<String, dynamic>>();
      if (items.isEmpty) return;
      for (final item in items) {
        final request = item['payload'] as Map<String, dynamic>;
        dynamic field(String key) =>
            request[key] ??
            request['${key[0].toUpperCase()}${key.substring(1)}'];
        final catalog = await _catalog(field('versionId') as String);
        final answers = (field('answers') as List)
            .cast<Map<String, dynamic>>()
            .map(
              (row) => {
                for (final entry in row.entries)
                  '${entry.key[0].toLowerCase()}${entry.key.substring(1)}':
                      entry.value,
              },
            )
            .toList();
        final source = field('sourceId') as String,
            kind = field('kind') as String;
        final completed = DateTime.parse(field('completedAt') as String)
            .toUtc();
        await database.transaction(() async {
          await database.customStatement(
            'UPDATE progress_identity SET capture_enabled=0 WHERE id=1',
          );
          try {
            final results = LocalExerciseResultRepository(database);
            if (kind == 'exercise') {
              final lesson = catalog.lessons.singleWhere(
                (l) => l.remoteId == field('lessonId'),
              );
              final answer = answers.single,
                  task = catalog.tasks[answer['taskId']]!;
              final chosen = answer['optionId'] == null
                  ? null
                  : task.options.singleWhere((o) => o.id == answer['optionId']);
              final skipped = answer['skipped'] == true;
              final selected = skipped
                  ? 'Нет ответа'
                  : chosen?.text ?? answer['text'] as String;
              final accepted =
                  (item['result'] as Map<String, dynamic>)['correctCount'] == 1;
              final detail = ExerciseAnswer(
                question: task.prompt,
                selectedAnswer: selected,
                correctAnswer: task.correctAnswer,
                explanation: task.explanation,
                questionId: task.id,
                selectedOptionId: chosen?.id,
                accepted: accepted,
                unanswered: skipped,
                sourceResultId: field('reviewSourceId') as String?,
              );
              await results.save(
                ExerciseResult(
                  id: source,
                  lessonId: lesson.id,
                  exerciseId: task.id,
                  contentVersion: catalog.versionId,
                  selectedAnswer: selected,
                  correctAnswer: task.correctAnswer,
                  completedAt: completed,
                  answers: [detail],
                  exerciseType: field('reviewSourceId') != null
                      ? ExerciseType.mistakeReview
                      : lesson.isDialogue
                      ? ExerciseType.dialogue
                      : task.kind == 'sentence'
                      ? ExerciseType.sentenceOrder
                      : task.kind == 'text'
                      ? ExerciseType.pinyinWriting
                      : task.audio != null
                      ? ExerciseType.listening
                      : task.type == 'fill_blank'
                      ? ExerciseType.fillBlank
                      : ExerciseType.matching,
                ),
              );
            } else if (kind == 'exam') {
              final existing = await (database.select(
                database.examAttempts,
              )..where((row) => row.id.equals(source))).getSingleOrNull();
              if (existing?.status != 'completed') {
                var paper = catalog.papers.singleWhere(
                  (p) => p.id == field('testId'),
                );
                if (field('section') case final String section) {
                  paper = paper.sectionPractice(
                    ExamSection.values.byName(section),
                  );
                }
                final started = DateTime.parse(field('startedAt') as String)
                    .toUtc();
                final selected = <String, int>{};
                for (final answer in answers) {
                  if (answer['skipped'] == true) continue;
                  final task = catalog.tasks[answer['taskId']]!;
                  final index = task.options.indexWhere(
                    (o) => o.id == answer['optionId'],
                  );
                  if (index < 0) {
                    throw const FormatException('Неизвестный ответ');
                  }
                  selected[task.id] = index;
                }
                final session = ExamSession.fromJson({
                  'schema': 1,
                  'id': source,
                  'paper': paper.toJson(),
                  'startedAt': started.toIso8601String(),
                  'deadline': started.add(paper.duration).toIso8601String(),
                  'questionIndex': paper.questions.length - 1,
                  'answers': selected,
                  'finishedAt': completed.toIso8601String(),
                });
                if (session.result.correctAnswers !=
                    (item['result'] as Map)['correctCount']) {
                  throw const FormatException(
                    'Оценка экзамена не совпадает с версией материалов',
                  );
                }
                await LocalExamRepository(database, results).complete(session);
              }
            } else if (kind == 'diagnostic') {
              final responses = [
                for (final answer in answers)
                  DiagnosticResponse(
                    question: catalog.diagnostics.singleWhere(
                      (q) => q.id == answer['taskId'],
                    ),
                    selectedIndex: answer['skipped'] == true
                        ? null
                        : catalog.tasks[answer['taskId']]!.options.indexWhere(
                            (o) => o.id == answer['optionId'],
                          ),
                    heard: true,
                  ),
              ];
              await LocalDiagnosticRepository(database).save(
                DiagnosticAttempt(
                  id: source,
                  completedAt: completed,
                  contentVersion: catalog.versionId,
                  rubricVersion: diagnosticRubricVersion,
                  responses: responses,
                  recommendedLevel: recommendDiagnosticLevel(responses),
                ),
              );
            }
            final device = field('deviceId') as String;
            await database.customStatement(
              '''INSERT OR IGNORE INTO progress_outbox
              (event_id,device_id,profile_key,kind,source_id,content_version,payload_json,created_at,acknowledged_at)
              VALUES(?,?,?,?,?,?,'{}',?,?)''',
              [
                item['eventId'],
                device,
                storageKey,
                kind,
                source,
                catalog.versionId,
                completed.toIso8601String(),
                DateTime.now().toUtc().toIso8601String(),
              ],
            );
            await database.customStatement(
              'UPDATE progress_outbox SET acknowledged_at=? WHERE event_id=?',
              [DateTime.now().toUtc().toIso8601String(), item['eventId']],
            );
            await database.customStatement(
              'INSERT INTO progress_cursor(id,sequence) VALUES(1,?) ON CONFLICT(id) DO UPDATE SET sequence=excluded.sequence',
              [item['sequence']],
            );
          } finally {
            await database.customStatement(
              'UPDATE progress_identity SET capture_enabled=1 WHERE id=1',
            );
          }
        });
        cursor = item['sequence'] as int;
      }
    }
  }
}
