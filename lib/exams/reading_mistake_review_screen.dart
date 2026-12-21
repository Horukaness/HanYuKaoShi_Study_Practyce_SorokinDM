import '../content/learning_text.dart';

import 'package:flutter/material.dart';

import '../lessons/exercise_result.dart';
import 'exam_correction.dart';
import 'reading_result_analysis.dart';
import 'exam_review_repository.dart';

class ReadingMistakeReviewScreen extends StatefulWidget {
  const ReadingMistakeReviewScreen({
    super.key,
    required this.result,
    required this.repository,
  });
  final ExerciseResult result;
  final ExamReviewRepository repository;

  @override
  State<ReadingMistakeReviewScreen> createState() =>
      _ReadingMistakeReviewScreenState();
}

class _ReadingMistakeReviewScreenState
    extends State<ReadingMistakeReviewScreen> {
  late final _analysis = ReadingResultAnalysis(widget.result);
  late final _questions = _analysis.reviewableMistakes;
  late var _progress = widget.repository.watchProgress(widget.result.id);
  final _mastered = <String>{};
  final _scroll = ScrollController();
  String? _currentId;
  int? _selected;
  ExamCorrection? _pending;
  bool? _correct;
  bool _saving = false;
  String? _error;

  Future<void> _check(ReadingResultQuestion question) async {
    if (_saving || _selected == null || _correct != null) return;
    setState(() {
      _currentId = question.id;
      _pending ??= ExamCorrection.forAnswer(
        sourceResultId: widget.result.id,
        questionId: question.id!,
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
          if (correct) _mastered.add(question.id!);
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

  void _next(
    List<ReadingResultQuestion> remaining,
    ReadingResultQuestion current,
  ) {
    final others = remaining.where((q) => q.id != current.id).toList();
    final after = others.where((q) => q.number > current.number).toList();
    final next = after.isNotEmpty
        ? after.first
        : others.isNotEmpty
        ? others.first
        : remaining.isNotEmpty
        ? remaining.first
        : null;
    setState(() {
      _currentId = next?.id;
      _selected = null;
      _correct = null;
      _pending = null;
      _error = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      appBar: AppBar(title: const Text('Ошибки чтения')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: StreamBuilder<ExamReviewProgress>(
              stream: _progress,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Не удалось загрузить очередь повторения.'),
                      TextButton(
                        onPressed: () => setState(() {
                          _progress = widget.repository.watchProgress(
                            widget.result.id,
                          );
                        }),
                        child: const Text('Повторить загрузку'),
                      ),
                    ],
                  );
                }
                if (!snapshot.hasData) return const CircularProgressIndicator();
                final mastered = {...snapshot.data!.mastered, ..._mastered};
                final remaining = _questions
                    .where((q) => !mastered.contains(q.id))
                    .toList();
                final currentMatches = _questions
                    .where((q) => q.id == _currentId)
                    .toList();
                final current =
                    currentMatches.isNotEmpty &&
                        (!mastered.contains(_currentId) ||
                            _correct != null ||
                            _pending != null ||
                            _selected != null)
                    ? currentMatches.first
                    : remaining.isNotEmpty
                    ? remaining.first
                    : null;
                if (current == null) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _analysis.mistakes.length == _questions.length
                              ? 'Все ошибки этой попытки исправлены.'
                              : 'Все доступные задания повторены. Для остальных не сохранены варианты ответа.',
                        ),
                        Text(
                          'Исходный результат: ${widget.result.correctAnswers} из ${widget.result.totalQuestions}',
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('К результату'),
                        ),
                      ],
                    ),
                  );
                }
                return ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'Осталось: ${remaining.length} из ${_questions.length}',
                    ),
                    Text(
                      'Исходный результат: ${widget.result.correctAnswers} из ${widget.result.totalQuestions}',
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Задание ${current.number}${current.part == null ? '' : ' · Часть ${current.part}'}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      current.answer.question,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    for (
                      var index = 0;
                      index < current.options!.length;
                      index++
                    )
                      Card(
                        child: ListTile(
                          leading: Icon(
                            _selected == index
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                          ),
                          title: Text(
                            current.options![index],
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          onTap: _saving || _pending != null
                              ? null
                              : () => setState(() {
                                  _currentId = current.id;
                                  _selected = index;
                                }),
                        ),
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
                      Text('Правильный ответ: ${current.answer.correctAnswer}'),
                      if (current.answer.explanation.isNotEmpty)
                        Text(learningText(current.answer.explanation)),
                      FilledButton(
                        onPressed: () => _next(remaining, current),
                        child: Text(
                          remaining.isEmpty
                              ? 'Завершить повторение'
                              : remaining.length == 1 &&
                                    remaining.first.id == current.id
                              ? 'Повторить задание'
                              : 'Следующее задание',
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
}
