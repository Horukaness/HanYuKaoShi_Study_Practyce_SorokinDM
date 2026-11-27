import 'package:flutter/material.dart';

import '../practice/audio_prompt.dart';
import 'diagnostic_attempt.dart';
import 'diagnostic_question.dart';
import 'diagnostic_repository.dart';
import 'diagnostic_summary.dart';

class DiagnosticSessionScreen extends StatefulWidget {
  const DiagnosticSessionScreen({
    super.key,
    required this.questions,
    required this.repository,
    required this.onOpenLessons,
    this.audioFactory,
  });
  final List<DiagnosticQuestion> questions;
  final DiagnosticRepository repository;
  final ValueChanged<int> onOpenLessons;
  final StudyAudio Function()? audioFactory;

  @override
  State<DiagnosticSessionScreen> createState() =>
      _DiagnosticSessionScreenState();
}

class _DiagnosticSessionScreenState extends State<DiagnosticSessionScreen> {
  int _index = 0;
  final _responses = <String, DiagnosticResponse>{};
  final _heard = <String>{};
  DiagnosticAttempt? _attempt;
  bool _saving = false;
  bool _saved = false;
  bool _saveFailed = false;
  bool _leaving = false;
  bool _asking = false;
  bool _advancing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    validateDiagnosticQuestions(widget.questions);
  }

  Future<void> _save() async {
    if (_saving || _attempt == null) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.repository.save(_attempt!);
      if (mounted) setState(() => _saved = true);
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _next({bool skip = false}) {
    if (_attempt != null || _saving || _advancing) return;
    final question = widget.questions[_index];
    if (question.audioAsset != null && !_heard.contains(question.id)) return;
    final answer = skip
        ? DiagnosticResponse(
            question: question,
            selectedIndex: null,
            heard: _heard.contains(question.id),
          )
        : _responses[question.id];
    if (answer == null) return;
    _advancing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _advancing = false);
    });
    setState(() {
      _responses[question.id] = answer;
      if (_index < widget.questions.length - 1) {
        _index++;
      } else {
        try {
          _attempt = DiagnosticAttempt.complete([
            for (final question in widget.questions) _responses[question.id]!,
          ]);
        } catch (_) {
          _error = 'Не удалось завершить диагностику. Проверьте ответы и повторите попытку.';
        }
      }
    });
    if (_attempt != null) _save();
  }

  Future<void> _requestExit() async {
    if (_saving || _asking) return;
    _asking = true;
    final exit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          _attempt == null ? 'Прервать диагностику?' : 'Выйти без сохранения?',
        ),
        content: Text(
          _attempt == null
              ? 'Незавершённая попытка не будет оценена и сохранена.'
              : 'Результат пока не записан на устройство. Можно вернуться и повторить сохранение.',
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
    final question = widget.questions[_index];
    final response = _responses[question.id];
    final canAnswer =
        question.audioAsset == null || _heard.contains(question.id);
    return PopScope(
      canPop:
          _leaving ||
          _saved ||
          !_saving && _attempt == null && _responses.isEmpty && _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _attempt == null ? 'Диагностика уровня' : 'Результат диагностики',
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: _attempt != null
                    ? [
                        DiagnosticSummary(attempt: _attempt!),
                        if (_saving)
                          const LinearProgressIndicator(
                            semanticsLabel: 'Сохранение диагностики',
                          ),
                        if (_saved)
                          const Text('Результат сохранён на устройстве'),
                        if (_saveFailed) ...[
                          const Text('Не удалось сохранить результат'),
                          TextButton(
                            onPressed: _saving ? null : _save,
                            child: const Text('Повторить сохранение'),
                          ),
                          TextButton(
                            onPressed: _saving ? null : _requestExit,
                            child: const Text('Выйти без сохранения'),
                          ),
                        ],
                        if (_saved)
                          FilledButton(
                            onPressed: () => widget.onOpenLessons(
                              _attempt!.recommendedLevel,
                            ),
                            child: Text(
                              'Открыть уроки HSK ${_attempt!.recommendedLevel}',
                            ),
                          ),
                      ]
                    : [
                        Text(
                          'Вопрос ${_index + 1} из ${widget.questions.length} · HSK ${question.level}',
                        ),
                        LinearProgressIndicator(
                          value: _index / widget.questions.length,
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
                        if (question.audioAsset case final asset?) ...[
                          AudioPrompt(
                            key: ValueKey(question.id),
                            asset: asset,
                            audioFactory: widget.audioFactory,
                            onHeard: () => setState(() {
                              _heard.add(question.id);
                              final current = _responses[question.id];
                              if (current != null) {
                                _responses[question.id] = DiagnosticResponse(
                                  question: question,
                                  selectedIndex: current.selectedIndex,
                                  heard: true,
                                );
                              }
                            }),
                          ),
                          if (!canAnswer)
                            const Text('Сначала прослушайте запись до конца.'),
                        ],
                        for (
                          var index = 0;
                          index < question.options.length;
                          index++
                        )
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: OutlinedButton(
                              onPressed: !canAnswer
                                  ? null
                                  : () => setState(
                                      () => _responses[question.id] =
                                          DiagnosticResponse(
                                            question: question,
                                            selectedIndex: index,
                                            heard: _heard.contains(question.id),
                                          ),
                                    ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor:
                                    response?.selectedIndex == index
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
                              !canAnswer || response?.selectedIndex == null
                              ? null
                              : () => _next(),
                          child: Text(
                            _index == widget.questions.length - 1
                                ? 'Завершить диагностику'
                                : 'Далее',
                          ),
                        ),
                        TextButton(
                          onPressed: canAnswer ? () => _next(skip: true) : null,
                          child: const Text('Не знаю'),
                        ),
                        if (_index > 0)
                          OutlinedButton(
                            onPressed: () => setState(() {
                              _index--;
                              _error = null;
                            }),
                            child: const Text('Предыдущий вопрос'),
                          ),
                        if (_error != null) Text(_error!),
                      ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
