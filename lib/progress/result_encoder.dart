import 'dart:convert';

import 'package:drift/drift.dart';

import '../storage/app_database.dart';
import 'progress_queue.dart';

class ResultEncoder {
  ResultEncoder(this.database);
  final AppDatabase database;

  Future<Map<String, dynamic>?> encode(ProgressEvent event) async {
    if (!event.hasContentMapping) return null;
    final saved = await database
        .customSelect(
          'SELECT payload_json FROM content_packages WHERE server=? AND version_id=?',
          variables: [Variable(event.server!), Variable(event.versionId!)],
        )
        .getSingleOrNull();
    if (saved == null) return null;
    final package =
        jsonDecode(saved.read<String>('payload_json')) as Map<String, dynamic>;
    List<Map<String, dynamic>> rows(String key) =>
        (package[key] as List? ?? []).cast<Map<String, dynamic>>();
    final tasks = {for (final row in rows('tasks')) row['id'] as String: row};
    final kinds = {
      for (final row in rows('taskTypes')) row['code']: row['answer_kind'],
    };
    String? remote(String kind, String id) {
      final matches = event.references
          .where(
            (r) =>
                r['entity_kind'] == kind &&
                (r['local_id'] == id || r['remote_id'] == id),
          )
          .toList();
      return matches.length == 1 ? matches.single['remote_id'] as String : null;
    }

    List<Map<String, dynamic>> options(String task) =>
        rows('options').where((r) => r['task_id'] == task).toList()..sort(
          (a, b) => (a['position'] as int).compareTo(b['position'] as int),
        );
    Map<String, dynamic>? answer(
      String task, {
      int? index,
      String? option,
      String? text,
      bool skipped = false,
    }) {
      if (!tasks.containsKey(task)) return null;
      if (skipped) return {'taskId': task, 'skipped': true};
      if (kinds[tasks[task]!['type_code']] == 'choice') {
        final choices = options(task);
        if (option == null &&
            index != null &&
            index >= 0 &&
            index < choices.length) {
          option = choices[index]['id'] as String;
        }
        if (option == null || !choices.any((r) => r['id'] == option)) {
          return null;
        }
        return {'taskId': task, 'optionId': option, 'skipped': false};
      }
      if (text == null) return null;
      return {'taskId': task, 'text': text, 'skipped': false};
    }

    final payload = event.payload;
    final answers = <Map<String, dynamic>>[];
    String? lessonId, testId, section;
    String? reviewSourceId;
    late String startedAt, completedAt;
    String time(dynamic value) => DateTime.fromMillisecondsSinceEpoch(
      (value as int) * 1000,
      isUtc: true,
    ).toIso8601String();
    if (event.kind == 'exercise') {
      lessonId = remote('lesson', payload['lesson_id'] as String);
      final task = remote('task', payload['exercise_id'] as String);
      if (lessonId == null || task == null) return null;
      final details = (jsonDecode(payload['answers_json'] as String) as List)
          .cast<Map<String, dynamic>>();
      if (details.length != 1) return null;
      final row = details.single;
      if (payload['exercise_type'] == 'mistakeReview') {
        reviewSourceId = row['sourceResultId'] as String?;
        if (reviewSourceId == null) return null;
      }
      final item = answer(
        task,
        option: row['selectedOptionId'] as String?,
        text: row['selectedAnswer'] as String?,
        skipped: row['unanswered'] == true,
      );
      if (item == null) return null;
      answers.add(item);
      startedAt = completedAt = time(payload['completed_at']);
    } else if (event.kind == 'exam') {
      final session =
          jsonDecode(payload['session_json'] as String) as Map<String, dynamic>;
      final paper = session['paper'] as Map<String, dynamic>;
      testId = remote('test', (paper['sourceTestId'] ?? paper['id']) as String);
      if (testId == null) return null;
      section = paper['mode'] == 'sectionPractice'
          ? paper['practiceSection'] as String?
          : null;
      startedAt = session['startedAt'] as String;
      completedAt = session['finishedAt'] as String;
      final selected = session['answers'] as Map<String, dynamic>;
      for (final question
          in (paper['questions'] as List).cast<Map<String, dynamic>>()) {
        final task = remote('task', question['id'] as String);
        if (task == null) return null;
        final item = answer(
          task,
          index: selected[question['id']] as int?,
          skipped: !selected.containsKey(question['id']),
        );
        if (item == null) return null;
        answers.add(item);
      }
    } else if (event.kind == 'diagnostic') {
      final responses = (jsonDecode(
        payload['responses_json'] as String,
      ) as List).cast<Map<String, dynamic>>();
      completedAt = startedAt = time(payload['completed_at']);
      final ids = <String>{};
      for (final response in responses) {
        final question = response['question'] as Map<String, dynamic>;
        final task = remote('task', question['id'] as String);
        if (task == null) return null;
        ids.add(task);
        final item = answer(
          task,
          index: response['selectedIndex'] as int?,
          skipped: response['selectedIndex'] == null,
        );
        if (item == null) return null;
        answers.add(item);
      }
      final matches = rows('tests')
          .where((t) => t['kind'] == 'diagnostic' && t['is_active'] == true)
          .where((test) {
            final sections = rows('sections')
                .where((s) => s['test_id'] == test['id'])
                .map((s) => s['id'])
                .toSet();
            final expected = rows('testTasks')
                .where((t) => sections.contains(t['section_id']))
                .map((t) => t['task_id'])
                .toSet();
            return expected.length == ids.length && expected.containsAll(ids);
          })
          .toList();
      if (matches.length != 1) return null;
      testId = matches.single['id'] as String;
    } else {
      return null;
    }
    return {
      'eventId': event.id,
      'deviceId': event.deviceId,
      'sourceId': event.sourceId,
      'versionId': event.versionId,
      'kind': event.kind,
      'lessonId': lessonId,
      'testId': testId,
      'section': section,
      'startedAt': startedAt,
      'completedAt': completedAt,
      'answers': answers,
      'snapshot': const <String, dynamic>{},
      'reviewSourceId': ?reviewSourceId,
    };
  }
}
