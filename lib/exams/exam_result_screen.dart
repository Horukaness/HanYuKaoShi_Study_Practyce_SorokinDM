import '../content/learning_text.dart';
import 'exam_question_view.dart';
import 'exam_review_scope.dart';
import 'exam_mistake_review_screen.dart';
import '../practice/audio_prompt.dart';

import 'package:flutter/material.dart';

import 'exam_repository.dart';
import 'exam_session.dart';

class ExamSavedResultScreen extends StatefulWidget {
  const ExamSavedResultScreen({super.key, required this.attemptId});
  final String attemptId;
  @override
  State<ExamSavedResultScreen> createState() => _ExamSavedResultScreenState();
}

class _ExamSavedResultScreenState extends State<ExamSavedResultScreen> {
  Future<ExamSession?>? _loading;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loading ??= ExamStoreScope.of(context).load(widget.attemptId);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ExamSession?>(
    future: _loading,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.hasError ||
          snapshot.data == null ||
          !snapshot.data!.isFinished) {
        return Scaffold(
          appBar: AppBar(title: const Text('Результат экзамена')),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Не удалось загрузить сохранённую попытку.'),
                TextButton(
                  onPressed: () => setState(
                    () =>
                        _loading = ExamStoreScope.of(context)
                            .load(widget.attemptId),
                  ),
                  child: const Text('Повторить'),
                ),
              ],
            ),
          ),
        );
      }
      return ExamResultScreen(session: snapshot.data!);
    },
  );
}

enum ExamAnswerFilter { all, mistakes, unanswered }

class ExamResultScreen extends StatefulWidget {
  const ExamResultScreen({super.key, required this.session});
  final ExamSession session;
  @override
  State<ExamResultScreen> createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends State<ExamResultScreen> {
  ExamAnswerFilter _filter = ExamAnswerFilter.all;
  ExamSession get session => widget.session;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        session.paper.isSectionPractice
            ? 'Результат тренировки'
            : 'Результат экзамена',
      ),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                session.paper.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                'Учебный балл: ${session.score.toStringAsFixed(0)} из ${session.maximum}',
              ),
              Text(
                'Правильных ответов: ${session.result.correctAnswers} из ${session.paper.questions.length}',
              ),
              for (final section in session.scores)
                ListTile(
                  title: Text(section.section.label),
                  subtitle: Text(
                    '${section.correct} из ${section.total} · ${section.score.toStringAsFixed(0)} из ${section.maximum} баллов',
                  ),
                ),
              const Text(
                'По 100 баллов за раздел, с равным весом заданий. Это тренировочная оценка.',
              ),
              if (session.result.correctAnswers <
                  session.paper.questions.length)
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => ExamMistakeReviewScreen(
                        session: session,
                        repository: ExamReviewScope.maybeOf(context)!,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.replay),
                  label: const Text('Повторить ошибки и пропуски'),
                )
              else
                const Text('Все задания решены верно.'),
              const Text('Повторение не изменяет исходный балл экзамена.'),
              Wrap(
                spacing: 8,
                children: [
                  for (final filter in ExamAnswerFilter.values)
                    ChoiceChip(
                      label: Text(switch (filter) {
                        ExamAnswerFilter.all => 'Все',
                        ExamAnswerFilter.mistakes => 'Ошибки',
                        ExamAnswerFilter.unanswered => 'Без ответа',
                      }),
                      selected: _filter == filter,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                ],
              ),
              for (final question in session.paper.questions.where(
                (q) => switch (_filter) {
                  ExamAnswerFilter.all => true,
                  ExamAnswerFilter.mistakes =>
                    !session.correct(q) && session.answerFor(q.id) != null,
                  ExamAnswerFilter.unanswered =>
                    session.answerFor(q.id) == null,
                },
              ))
                ExpansionTile(
                  key: ValueKey('${_filter.name}/${question.id}'),
                  title: Text(
                    '${question.section.label} · Часть ${question.part} · ${session.paper.questions.indexOf(question) + 1}',
                  ),
                  subtitle: Text(
                    session.correct(question)
                        ? 'Верно'
                        : session.answerFor(question.id) == null
                        ? 'Нет ответа'
                        : 'Ошибка',
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (question.audio != null)
                            AudioPrompt(
                              key: ValueKey(question.id),
                              asset: question.audio!.substring(
                                'assets/'.length,
                              ),
                              onHeard: _refresh,
                            ),
                          ExamQuestionView(
                            question: question,
                            selected: session.answerFor(question.id),
                            written: session.writtenAnswer(question.id),
                            enabled: false,
                          ),
                          Text(
                            'Правильный ответ: ${question.options[question.correctIndex].text}',
                          ),
                          if (question.options[question.correctIndex].image !=
                              null)
                            ExamImage(
                              path: question
                                  .options[question.correctIndex]
                                  .image!,
                              label: 'Правильный вариант',
                            ),
                          if (question.transcript != null)
                            Text(question.transcript!),
                          Text(learningText(question.explanation)),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    ),
  );
  void _refresh() {
    if (mounted) setState(() {});
  }
}
