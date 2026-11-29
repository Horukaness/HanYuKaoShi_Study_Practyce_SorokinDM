import 'dart:async';

import 'package:flutter/material.dart';

import '../lessons/exercise_result_repository.dart';
import '../lessons/exercise_result_screen.dart';
import 'hsk1_reading.dart';
import 'reading_session.dart';
import 'reading_draft_repository.dart';
import 'reading_attempt_controller.dart';

class ReadingAttemptScreen extends StatefulWidget {
  const ReadingAttemptScreen({
    super.key,
    required this.results,
    required this.drafts,
    required this.session,
  });
  final ExerciseResultRepository results;
  final ReadingDraftRepository drafts;
  final ReadingSession session;

  @override
  State<ReadingAttemptScreen> createState() => _ReadingAttemptScreenState();
}

class _ReadingAttemptScreenState extends State<ReadingAttemptScreen>
    with WidgetsBindingObserver {
  late final _controller = ReadingAttemptController(
    session: widget.session,
    drafts: widget.drafts,
    results: widget.results,
  );
  ReadingSession get _session => _controller.session;
  int get _index => _session.questionIndex;
  Timer? _timer;
  bool _confirming = false;

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller.addListener(_refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) => _tick());
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted ||
        _controller.saved ||
        _controller.busy ||
        _controller.result != null) {
      return;
    }
    if (_session.isFinished ||
        _session.remaining(DateTime.now()) == Duration.zero) {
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
    _timer?.cancel();
    await _controller.finish();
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
    if (_controller.busy || _confirming) return;
    final leave = await _ask(
      'Выйти из чтения?',
      _controller.error == null
          ? 'Ответы сохранены. Время продолжит идти. Продолжить можно с экрана чтения.'
          : 'Последние изменения не удалось сохранить. Выйти? При возвращении будут доступны только ранее сохранённые данные.',
    );
    if (leave && mounted && !_controller.busy) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.removeListener(_refresh);
    _controller.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = _controller.result;
    final remaining = _session.remaining(DateTime.now());
    final seconds = (remaining.inMilliseconds / 1000).ceil();
    final question = hsk1ReadingQuestions[_index];
    return PopScope(
      canPop: _controller.saved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            result == null
                ? 'Чтение · ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}'
                : 'Результат чтения',
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_controller.busy) const LinearProgressIndicator(),
              if (_controller.error != null) Text(_controller.error!),
              if (result == null) ...[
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
                        onSelected: _controller.busy
                            ? null
                            : (_) => unawaited(_controller.moveTo(i)),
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
                      onTap: _controller.busy
                          ? null
                          : () {
                              unawaited(_controller.select(question.id, i));
                            },
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: _controller.busy || _index == 0
                          ? null
                          : () => unawaited(_controller.moveTo(_index - 1)),
                      child: const Text('Назад'),
                    ),
                    TextButton(
                      onPressed: _controller.busy || _index == 19
                          ? null
                          : () => unawaited(_controller.moveTo(_index + 1)),
                      child: const Text('Далее'),
                    ),
                  ],
                ),
                FilledButton(
                  onPressed: _controller.busy
                      ? null
                      : () async {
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
                  'Верных ответов: ${result.correctAnswers} из 20',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text('Учебный балл: ${result.correctAnswers * 5} из 100'),
                const Text(
                  'Оценка только за чтение. Общий результат экзамена HSK здесь не рассчитывается.',
                ),
                if (_controller.error != null) ...[
                  FilledButton(
                    onPressed: _controller.busy ? null : _finish,
                    child: const Text('Повторить сохранение'),
                  ),
                ],
                if (_controller.saved) ...[
                  const Text('Результат сохранён на устройстве.'),
                  FilledButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => ExerciseResultScreen(result: result),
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
