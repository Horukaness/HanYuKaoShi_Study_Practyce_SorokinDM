import 'dart:async';

import 'package:flutter/material.dart';

import '../practice/audio_prompt.dart';
import 'diagnostic_repository.dart';
import 'diagnostic_summary.dart';
import 'diagnostic_session.dart';
import 'diagnostic_draft_repository.dart';
import 'diagnostic_session_controller.dart';

class DiagnosticSessionScreen extends StatefulWidget {
  const DiagnosticSessionScreen({
    super.key,
    required this.session,
    required this.drafts,
    required this.repository,
    required this.onOpenLessons,
    this.audioFactory,
  });
  final DiagnosticSession session;
  final DiagnosticDraftRepository drafts;
  final DiagnosticRepository repository;
  final ValueChanged<int> onOpenLessons;
  final StudyAudio Function()? audioFactory;

  @override
  State<DiagnosticSessionScreen> createState() =>
      _DiagnosticSessionScreenState();
}

class _DiagnosticSessionScreenState extends State<DiagnosticSessionScreen> {
  late final _controller = DiagnosticSessionController(
    session: widget.session,
    drafts: widget.drafts,
    repository: widget.repository,
  );
  DiagnosticSession get _session => _controller.session;
  int get _index => _session.index;
  bool _leaving = false;
  bool _asking = false;
  final _scroll = ScrollController();
  late int _visibleIndex = widget.session.index;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_refresh);
    if (_session.isFinished) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_controller.retrySave());
      });
    }
  }

  void _refresh() {
    if (!mounted) return;
    if (_visibleIndex != _session.index) {
      _visibleIndex = _session.index;
      if (_scroll.hasClients) _scroll.jumpTo(0);
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _requestExit() async {
    if (_controller.busy || _asking) return;
    _asking = true;
    final exit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Выйти из диагностики?'),
        content: Text(
          _controller.error == null
              ? 'Ответы и открытый вопрос сохранены. Позже можно продолжить диагностику.'
              : 'Последние изменения не удалось сохранить. При возвращении будут доступны ранее сохранённые данные.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Остаться'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
    _asking = false;
    if (exit == true && mounted) {
      setState(() => _leaving = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _session.current;
    final selected = _session.selectedFor(question.id);
    final canAnswer = _session.canAnswer;
    final attempt = _session.attempt;
    return PopScope(
      canPop: _leaving || _controller.saved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            attempt == null ? 'Диагностика уровня' : 'Результат диагностики',
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                children: attempt != null
                    ? [
                        DiagnosticSummary(attempt: attempt),
                        if (_controller.busy)
                          const LinearProgressIndicator(
                            semanticsLabel: 'Сохранение диагностики',
                          ),
                        if (_controller.saved)
                          const Text('Результат сохранён на устройстве'),
                        if (_controller.error != null) ...[
                          Text(_controller.error!),
                          TextButton(
                            onPressed: _controller.busy
                                ? null
                                : _controller.retrySave,
                            child: const Text('Повторить сохранение'),
                          ),
                          TextButton(
                            onPressed: _controller.busy ? null : _requestExit,
                            child: const Text('Вернуться позже'),
                          ),
                        ],
                        if (_controller.saved)
                          FilledButton(
                            onPressed: () =>
                                widget.onOpenLessons(attempt.recommendedLevel),
                            child: Text(
                              'Открыть уроки HSK ${attempt.recommendedLevel}',
                            ),
                          ),
                      ]
                    : [
                        Text(
                          'Вопрос ${_index + 1} из ${_session.questions.length} · HSK ${question.level}',
                        ),
                        LinearProgressIndicator(
                          value: _index / _session.questions.length,
                          semanticsLabel: 'Ход диагностики',
                        ),
                        const SizedBox(height: 16),
                        Text(
                          question.skill.label,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          question.prompt,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        if (_session.hasResponse(question.id) &&
                            selected == null)
                          const Text('Вы выбрали «Не знаю».'),
                        if (question.audioAsset case final asset?) ...[
                          AudioPrompt(
                            key: ValueKey(question.id),
                            asset: asset,
                            audioFactory: widget.audioFactory,
                            onHeard: () =>
                                unawaited(_controller.markHeard(question.id)),
                          ),
                          if (!canAnswer)
                            const Text('Сначала прослушайте запись до конца.')
                          else
                            const Text('Запись уже прослушана.'),
                        ],
                        for (
                          var index = 0;
                          index < question.options.length;
                          index++
                        )
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: OutlinedButton(
                              onPressed: !canAnswer || _controller.busy
                                  ? null
                                  : () => unawaited(_controller.select(index)),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: selected == index
                                    ? Theme.of(context)
                                          .colorScheme
                                          .secondaryContainer
                                    : null,
                              ),
                              child: Text(question.options[index]),
                            ),
                          ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed:
                              !canAnswer ||
                                  _controller.busy ||
                                  !_session.hasResponse(question.id)
                              ? null
                              : () => unawaited(_controller.advance()),
                          child: Text(
                            _index == _session.questions.length - 1
                                ? 'Завершить диагностику'
                                : 'Далее',
                          ),
                        ),
                        TextButton(
                          onPressed: canAnswer && !_controller.busy
                              ? () => unawaited(_controller.advance(skip: true))
                              : null,
                          child: const Text('Не знаю'),
                        ),
                        if (_index > 0)
                          OutlinedButton(
                            onPressed: _controller.busy
                                ? null
                                : () => unawaited(_controller.previous()),
                            child: const Text('Предыдущий вопрос'),
                          ),
                        if (_controller.busy) const LinearProgressIndicator(),
                        if (_controller.error != null) Text(_controller.error!),
                      ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
