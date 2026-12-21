import '../content/learning_text.dart';

import 'package:flutter/material.dart';

import '../practice/audio_prompt.dart';
import 'exam_correction.dart';
import 'exam_paper.dart';
import 'exam_question_view.dart';
import 'exam_review_repository.dart';
import 'exam_session.dart';

class ExamMistakeReviewScreen extends StatefulWidget {
  const ExamMistakeReviewScreen({
    super.key,
    required this.session,
    required this.repository,
    this.audioFactory,
  });
  final ExamSession session;
  final ExamReviewRepository repository;
  final StudyAudio Function()? audioFactory;
  @override
  State<ExamMistakeReviewScreen> createState() =>
      _ExamMistakeReviewScreenState();
}

class _ExamMistakeReviewScreenState extends State<ExamMistakeReviewScreen> {
  late final _questions = widget.session.paper.questions
      .where((q) => !widget.session.correct(q))
      .toList();
  late var _progress = widget.repository.watchProgress(widget.session.id);
  final _mastered = <String>{};
  String? _currentId;
  int? _selected;
  ExamCorrection? _pending;
  bool? _correct;
  bool _saving = false;
  String? _error;

  Future<void> _check(ExamQuestion question) async {
    if (_saving || _selected == null || _correct != null) return;
    setState(() {
      _currentId = question.id;
      _pending ??= ExamCorrection.forAnswer(
        sourceResultId: widget.session.id,
        questionId: question.id,
        selectedIndex: _selected!,
      );
      _saving = true;
      _error = null;
    });
    try {
      final correct = await widget.repository.record(_pending!);
      if (mounted) {
        setState(() {
          _correct = correct;
          if (correct) _mastered.add(question.id);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Не удалось сохранить ответ. Повторите сохранение.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _next(List<ExamQuestion> remaining, ExamQuestion current) {
    final other = remaining.where((q) => q.id != current.id).toList();
    setState(() {
      _currentId = other.isNotEmpty
          ? other.first.id
          : remaining.isNotEmpty
          ? remaining.first.id
          : null;
      _selected = null;
      _pending = null;
      _correct = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      appBar: AppBar(title: const Text('Работа над ошибками экзамена')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: StreamBuilder<ExamReviewProgress>(
              stream: _progress,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Не удалось загрузить исправления.'),
                      TextButton(
                        onPressed: () => setState(
                          () => _progress = widget.repository.watchProgress(
                            widget.session.id,
                          ),
                        ),
                        child: const Text('Повторить'),
                      ),
                    ],
                  );
                }
                if (!snapshot.hasData) return const CircularProgressIndicator();
                final mastered = {...snapshot.data!.mastered, ..._mastered};
                final remaining = _questions
                    .where((q) => !mastered.contains(q.id))
                    .toList();
                final selected = _questions
                    .where((q) => q.id == _currentId)
                    .toList();
                final current =
                    selected.isNotEmpty &&
                        (!mastered.contains(_currentId) || _pending != null)
                    ? selected.first
                    : remaining.isNotEmpty
                    ? remaining.first
                    : null;
                if (current == null) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Все ошибки этой попытки исправлены.'),
                      const Text(
                        'Исходный балл экзамена сохранён без изменений.',
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('К результату'),
                      ),
                    ],
                  );
                }
                return ListView(
                  key: ValueKey(current.id),
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'Осталось: ${remaining.length} из ${_questions.length}',
                    ),
                    Text('${current.section.label} · Часть ${current.part}'),
                    if (current.audio != null)
                      AudioPrompt(
                        key: ValueKey(current.audio),
                        asset: current.audio!.substring('assets/'.length),
                        onHeard: _refresh,
                        audioFactory: widget.audioFactory,
                      ),
                    ExamQuestionView(
                      question: current,
                      selected: _selected,
                      enabled: !_saving && _pending == null,
                      onSelected: (index) => setState(() {
                        _currentId = current.id;
                        _selected = index;
                      }),
                    ),
                    if (_saving) const LinearProgressIndicator(),
                    if (_error != null) Text(_error!),
                    if (_correct == null)
                      FilledButton(
                        onPressed: _saving || _selected == null
                            ? null
                            : () => _check(current),
                        child: Text(
                          _error == null
                              ? 'Проверить ответ'
                              : 'Повторить сохранение',
                        ),
                      )
                    else ...[
                      Text(
                        _correct!
                            ? 'Верно. Задание закреплено.'
                            : 'Неверно. Задание остаётся в очереди.',
                      ),
                      Text(
                        'Правильный ответ: ${current.options[current.correctIndex].text}',
                      ),
                      if (current.options[current.correctIndex].image != null)
                        ExamImage(
                          path: current.options[current.correctIndex].image!,
                          label: 'Правильный вариант',
                        ),
                      if (current.transcript != null) Text(current.transcript!),
                      Text(learningText(current.explanation)),
                      FilledButton(
                        onPressed: () => _next(remaining, current),
                        child: Text(
                          remaining.isEmpty
                              ? 'Завершить повторение'
                              : 'Продолжить повторение',
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );

  void _refresh() {
    if (mounted) setState(() {});
  }
}
