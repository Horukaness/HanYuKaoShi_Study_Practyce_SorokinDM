import 'dart:async';

import 'package:flutter/material.dart';

import '../practice/audio_prompt.dart';
import 'exam_attempt_controller.dart';
import 'exam_question_view.dart';
import 'exam_repository.dart';
import 'exam_result_screen.dart';
import 'exam_session.dart';

class ExamAttemptScreen extends StatefulWidget {
  const ExamAttemptScreen({
    super.key,
    required this.session,
    required this.repository,
    this.audioFactory,
  });
  final ExamSession session;
  final ExamRepository repository;
  final StudyAudio Function()? audioFactory;
  @override
  State<ExamAttemptScreen> createState() => _ExamAttemptScreenState();
}

class _ExamAttemptScreenState extends State<ExamAttemptScreen>
    with WidgetsBindingObserver {
  late final _controller = ExamAttemptController(
    widget.session,
    widget.repository,
  );
  final _scroll = ScrollController();
  Timer? _timer;
  bool _autoSubmitted = false;
  bool _openingResult = false;
  String? _heard;
  ExamSession get _session => _controller.session;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller.addListener(_refresh);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    WidgetsBinding.instance.addPostFrameCallback((_) => _tick());
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {});
    if (_controller.saved) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_openResult());
      });
    }
  }

  void _tick() {
    if (!mounted || _controller.saved || _controller.busy) return;
    if ((_session.isFinished ||
            _session.remaining(DateTime.now()) == Duration.zero) &&
        !_autoSubmitted) {
      _autoSubmitted = true;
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
    await _controller.finish();
    await _openResult();
  }

  Future<void> _openResult() async {
    if (!mounted || !_controller.saved || _openingResult) return;
    _openingResult = true;
    await Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => ExamResultScreen(session: _session)),
    );
  }

  Future<void> _confirmFinish() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          _session.paper.isSectionPractice
              ? 'Завершить тренировку?'
              : 'Завершить экзамен?',
        ),
        content: Text(
          'Без ответа: ${_session.paper.questions.length - _session.answeredCount}. После завершения ответы изменить нельзя.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Продолжить'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Завершить'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) await _finish();
  }

  Future<void> _move(int index) async {
    await _controller.moveTo(index);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _controller.removeListener(_refresh);
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    final question = session.current;
    final remaining = session.remaining(DateTime.now());
    final clock =
        '${remaining.inMinutes.toString().padLeft(2, '0')}:${(remaining.inSeconds % 60).toString().padLeft(2, '0')}';
    return PopScope(
      canPop: !_controller.busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            '${session.paper.isSectionPractice ? 'Тренировка · ' : ''}HSK ${session.paper.level} · $clock',
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                children: [
                  if (_controller.busy) const LinearProgressIndicator(),
                  if (_controller.error != null) Text(_controller.error!),
                  if (session.isFinished) ...[
                    const Text(
                      'Попытка завершена. Ответы больше не изменяются.',
                    ),
                    FilledButton(
                      onPressed: _controller.busy ? null : _finish,
                      child: const Text('Повторить сохранение результата'),
                    ),
                  ] else ...[
                    Text(
                      '${question.section.label} · Часть ${question.part} · Задание ${session.questionIndex + 1} из ${session.paper.questions.length}',
                    ),
                    Text('Отвечено: ${session.answeredCount}'),
                    const Text(
                      'Ответы сохраняются автоматически. Выход и сворачивание не останавливают таймер.',
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final section in session.paper.expectedCounts.keys)
                          ChoiceChip(
                            label: Text(section.label),
                            selected: question.section == section,
                            onSelected: _controller.busy
                                ? null
                                : (_) => _move(
                                    session.paper.questions.indexWhere(
                                      (q) => q.section == section,
                                    ),
                                  ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (question.audio != null)
                      AudioPrompt(
                        key: ValueKey(question.id),
                        audioFactory: widget.audioFactory,
                        asset: question.audio!.substring('assets/'.length),
                        onHeard: () {
                          if (mounted) setState(() => _heard = question.id);
                        },
                      ),
                    if (_heard == question.id) const Text('Запись прослушана'),
                    ExamQuestionView(
                      question: question,
                      selected: session.answerFor(question.id),
                      written: session.writtenAnswer(question.id),
                      onWritten: (text) => _controller.write(question.id, text),
                      enabled: !_controller.busy && remaining > Duration.zero,
                      onSelected: (index) =>
                          _controller.select(question.id, index),
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed:
                              _controller.busy || session.questionIndex == 0
                              ? null
                              : () => _move(session.questionIndex - 1),
                          child: const Text('Назад'),
                        ),
                        const Spacer(),
                        FilledButton(
                          onPressed:
                              _controller.busy ||
                                  session.questionIndex ==
                                      session.paper.questions.length - 1
                              ? null
                              : () => _move(session.questionIndex + 1),
                          child: const Text('Далее'),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (var i = 0; i < session.paper.questions.length; i++)
                          Tooltip(
                            message:
                                session.answerFor(
                                      session.paper.questions[i].id,
                                    ) ==
                                    null
                                ? 'Нет ответа'
                                : 'Ответ сохранён',
                            child: OutlinedButton(
                              onPressed: _controller.busy
                                  ? null
                                  : () => _move(i),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: i == session.questionIndex
                                    ? Theme.of(context)
                                          .colorScheme
                                          .secondaryContainer
                                    : null,
                              ),
                              child: Text(
                                '${i + 1}${session.answerFor(session.paper.questions[i].id) == null ? '' : ' ✓'}',
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _controller.busy ? null : _confirmFinish,
                      child: Text(
                        session.paper.isSectionPractice
                            ? 'Завершить тренировку'
                            : 'Завершить экзамен',
                      ),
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
