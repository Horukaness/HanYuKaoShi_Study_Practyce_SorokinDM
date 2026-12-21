import '../content/learning_text.dart';

import 'package:flutter/material.dart';

import '../lessons/exercise_result.dart';
import '../lessons/exercise_result_repository.dart';
import '../lessons/exercise_result_format.dart';
import '../lessons/exercise_type.dart';
import 'audio_prompt.dart';
import 'local_practice_tasks.dart';
import 'mistake_queue.dart';
import 'practice_task.dart';
import '../content/content_scope.dart';
import '../content/catalog_lesson_screen.dart';

class MistakeReviewScreen extends StatefulWidget {
  const MistakeReviewScreen({
    super.key,
    required this.entry,
    required this.repository,
    this.audioFactory,
  });

  final MistakeEntry entry;
  final ExerciseResultRepository repository;
  final StudyAudio Function()? audioFactory;

  @override
  State<MistakeReviewScreen> createState() => _MistakeReviewScreenState();
}

class _MistakeReviewScreenState extends State<MistakeReviewScreen> {
  final _answer = TextEditingController();
  ExerciseResult? _result;
  bool _heard = false;
  bool _saving = false;
  bool _saved = false;
  bool _failed = false;
  int _attempt = 0;

  Future<void> _check() async {
    if (_saving) return;
    _result ??= widget.entry.correct(_answer.text.trim());
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.repository.save(_result!);
      if (mounted) setState(() => _saved = true);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final catalog = ContentScope.maybeOf(context)
        ?.version(entry.source.contentVersion);
    if (catalog != null) {
      final lessons = catalog.lessons.where(
        (lesson) => lesson.id == entry.source.lessonId,
      );
      final task = catalog.tasks[entry.source.exerciseId];
      if (lessons.length == 1 &&
          task != null &&
          lessons.single.tasks.any((item) => item.id == task.id)) {
        return CatalogTaskScreen(
          catalog: catalog,
          lesson: lessons.single,
          task: task,
          results: widget.repository,
          sourceResultId: entry.source.id,
        );
      }
    }
    final task = practiceTaskFor(entry.source.exerciseId);
    final listening = entry.source.exerciseType == ExerciseType.listening;
    final available =
        !listening ||
        task?.audioAsset != null &&
            entry.source.contentVersion == PracticeTask.contentVersion;
    final canCheck = available && (!listening || _heard);
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Исправление ошибки')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    lessonTitleFor(entry.source.lessonId),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    entry.prompt,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  if (!available)
                    const Text(
                      'Аудиозапись этой версии задания недоступна. История ответа сохранена.',
                    )
                  else if (_result == null) ...[
                    if (listening)
                      AudioPrompt(
                        key: ValueKey(_attempt),
                        asset: task!.audioAsset!,
                        onHeard: () => setState(() => _heard = true),
                        audioFactory: widget.audioFactory,
                      ),
                    TextField(
                      controller: _answer,
                      enabled: canCheck,
                      minLines: 1,
                      maxLines: 4,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Исправленный ответ',
                        helperText: 'Введите ответ целиком',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: canCheck && _answer.text.trim().isNotEmpty
                          ? _check
                          : null,
                      child: const Text('Проверить исправление'),
                    ),
                  ] else ...[
                    Text(
                      _result!.isCorrect ? 'Верно' : 'Пока неверно',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text('Ваш ответ: ${_result!.selectedAnswer}'),
                    Text('Правильный ответ: ${entry.answer.correctAnswer}'),
                    Text(learningText(entry.answer.explanation)),
                    if (_saving)
                      const LinearProgressIndicator(
                        semanticsLabel: 'Сохранение исправления',
                      ),
                    if (_failed) ...[
                      const Text('Не удалось сохранить исправление'),
                      TextButton(
                        onPressed: _saving ? null : _check,
                        child: const Text('Повторить сохранение'),
                      ),
                    ],
                    if (_saved && _result!.isCorrect)
                      const Text('Материал закреплён'),
                    if (_saved && !_result!.isCorrect)
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _result = null;
                          _saved = false;
                          _heard = false;
                          _answer.clear();
                          _attempt++;
                        }),
                        child: const Text('Попробовать ещё'),
                      ),
                    if (_saved)
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('К списку ошибок'),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
