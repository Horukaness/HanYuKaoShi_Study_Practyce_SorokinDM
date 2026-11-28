import 'dart:async';

import 'package:flutter/material.dart';

import '../lessons/exercise_result.dart';
import '../lessons/exercise_result_repository.dart';
import '../lessons/exercise_result_screen.dart';
import '../lessons/exercise_result_tile.dart';
import 'hsk1_reading.dart';
import 'reading_session.dart';

class ReadingExamScreen extends StatefulWidget {
  const ReadingExamScreen({super.key, required this.results});
  final ExerciseResultRepository results;

  @override
  State<ReadingExamScreen> createState() => _ReadingExamScreenState();
}

class _ReadingExamScreenState extends State<ReadingExamScreen> {
  late var _history = widget.results.watchForLesson(hsk1ReadingId);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('HSK 1 · Чтение')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Четыре части · 20 заданий · 17 минут',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          const Text(
            'Сопоставление слов и картинок, выбор картинки к предложению, '
            'ответы на вопросы и заполнение пропусков. Можно возвращаться к заданиям '
            'и менять ответы. По окончании времени ответы отправляются автоматически. '
            'Сворачивание приложения не останавливает таймер.',
          ),
          const SizedBox(height: 12),
          const Text(
            'Это отдельная тренировка чтения по структуре HSK 2.0. '
            'Задания составлены для приложения, картинки представлены пиктограммами. '
            'За каждый верный ответ начисляется 5 учебных баллов из 100. '
            'Этот результат не является официальной оценкой HSK. '
            'Незавершённая попытка при закрытии приложения не сохраняется.',
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => _ReadingAttemptScreen(results: widget.results),
              ),
            ),
            child: const Text('Начать чтение'),
          ),
          const SizedBox(height: 24),
          Text(
            'Последние попытки',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          StreamBuilder<List<ExerciseResult>>(
            stream: _history,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Column(
                  children: [
                    const Text('Не удалось загрузить историю.'),
                    TextButton(
                      onPressed: () => setState(() {
                        _history = widget.results.watchForLesson(hsk1ReadingId);
                      }),
                      child: const Text('Обновить'),
                    ),
                  ],
                );
              }
              if (!snapshot.hasData) return const LinearProgressIndicator();
              if (snapshot.data!.isEmpty) {
                return const Text('Попыток пока нет.');
              }
              return Column(
                children: [
                  for (final result in snapshot.data!)
                    ExerciseResultTile(result: result),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );
}

class _ReadingAttemptScreen extends StatefulWidget {
  const _ReadingAttemptScreen({required this.results});
  final ExerciseResultRepository results;

  @override
  State<_ReadingAttemptScreen> createState() => _ReadingAttemptScreenState();
}

class _ReadingAttemptScreenState extends State<_ReadingAttemptScreen>
    with WidgetsBindingObserver {
  final _session = ReadingSession();
  Timer? _timer;
  int _index = 0;
  bool _saving = false;
  bool _saved = false;
  bool _confirming = false;
  String? _error;
  ExerciseResult? _result;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted || _session.isFinished) return;
    if (_session.remaining(DateTime.now()) == Duration.zero) {
      unawaited(_finish());
    } else {
      setState(() {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _tick();
  }

  Future<void> _finish() async {
    if (_saving || _saved) return;
    _timer?.cancel();
    setState(() {
      _result ??= _session.finish(DateTime.now());
      _saving = true;
      _error = null;
    });
    try {
      await widget.results.save(_result!);
      if (mounted) setState(() => _saved = true);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Не удалось сохранить результат. Повторите попытку.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<bool> _ask(String title, String text) async {
    if (_confirming) return false;
    _confirming = true;
    final answer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Да'),
          ),
        ],
      ),
    );
    _confirming = false;
    return answer ?? false;
  }

  Future<void> _leave() async {
    if (_saving || _confirming) return;
    final leave = await _ask(
      'Выйти из чтения?',
      _result == null
          ? 'Ответы этой попытки будут потеряны.'
          : 'Результат ещё не сохранён. Выйти без сохранения?',
    );
    if (leave && mounted && !_saving && !_saved) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _session.remaining(DateTime.now());
    final seconds = (remaining.inMilliseconds / 1000).ceil();
    final question = hsk1ReadingQuestions[_index];
    return PopScope(
      canPop: _saved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _result == null
                ? 'Чтение · ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}'
                : 'Результат чтения',
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_result == null) ...[
                Text('Часть ${question.part} · Задание ${_index + 1} из 20'),
                Text('Отвечено: ${_session.answeredCount} из 20'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 4,
                  children: [
                    for (var i = 0; i < hsk1ReadingQuestions.length; i++)
                      ChoiceChip(
                        label: Text(
                          '${i + 1}${_session.answerFor(hsk1ReadingQuestions[i].id) == null ? '' : ' ✓'}',
                        ),
                        selected: _index == i,
                        onSelected: (_) => setState(() => _index = i),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  question.instruction,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  question.prompt,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < question.options.length; i++)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        _session.answerFor(question.id) == i
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                      ),
                      title: Text(
                        question.options[i],
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      onTap: () {
                        _tick();
                        if (!_session.isFinished) {
                          setState(
                            () =>
                                _session.select(question.id, i, DateTime.now()),
                          );
                        }
                      },
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _index == 0
                          ? null
                          : () => setState(() => _index--),
                      child: const Text('Назад'),
                    ),
                    TextButton(
                      onPressed: _index == 19
                          ? null
                          : () => setState(() => _index++),
                      child: const Text('Далее'),
                    ),
                  ],
                ),
                FilledButton(
                  onPressed: () async {
                    final finish = await _ask(
                      'Завершить чтение?',
                      'Отвечено: ${_session.answeredCount} из 20. Задания без ответа будут засчитаны как ошибки.',
                    );
                    if (finish && mounted) await _finish();
                  },
                  child: const Text('Завершить'),
                ),
              ] else ...[
                Text(
                  'Верных ответов: ${_result!.correctAnswers} из 20',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text('Учебный балл: ${_result!.correctAnswers * 5} из 100'),
                const Text(
                  'Оценка только за чтение. Общий результат экзамена HSK здесь не рассчитывается.',
                ),
                if (_saving) const LinearProgressIndicator(),
                if (_error != null) ...[
                  Text(_error!),
                  FilledButton(
                    onPressed: _finish,
                    child: const Text('Повторить сохранение'),
                  ),
                ],
                if (_saved) ...[
                  const Text('Результат сохранён на устройстве.'),
                  FilledButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => ExerciseResultScreen(result: _result!),
                      ),
                    ),
                    child: const Text('Разбор ответов'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Вернуться'),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
