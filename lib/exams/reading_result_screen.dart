import '../content/learning_text.dart';

import 'package:flutter/material.dart';

import '../lessons/exercise_result.dart';
import '../lessons/exercise_result_format.dart';
import 'reading_result_analysis.dart';
import 'reading_review_entry.dart';
import 'exam_review_scope.dart';

class ReadingResultScreen extends StatefulWidget {
  const ReadingResultScreen({super.key, required this.result});
  final ExerciseResult result;

  @override
  State<ReadingResultScreen> createState() => _ReadingResultScreenState();
}

class _ReadingResultScreenState extends State<ReadingResultScreen> {
  late final _analysis = ReadingResultAnalysis(widget.result);
  ReadingAnswerFilter _filter = ReadingAnswerFilter.all;

  @override
  Widget build(BuildContext context) {
    final visible = _analysis.filter(_filter);
    final reviews = ExamReviewScope.maybeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Разбор чтения')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  lessonTitleFor(widget.result.lessonId),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(formatAttemptDate(widget.result.completedAt)),
                Text(
                  'Правильных ответов: ${widget.result.correctAnswers} из ${widget.result.totalQuestions}',
                ),
                const SizedBox(height: 16),
                Text(
                  'Результаты по частям',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (final part in _analysis.parts)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            part.part == null
                                ? 'Часть не указана'
                                : 'Часть ${part.part}',
                          ),
                          Text('Верно: ${part.correct} из ${part.total}'),
                          Text(
                            'Ошибок: ${part.wrong} · Без ответа: ${part.unanswered}',
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                if (reviews != null)
                  ReadingReviewEntry(
                    result: widget.result,
                    repository: reviews,
                  ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final filter in ReadingAnswerFilter.values)
                      ChoiceChip(
                        label: Text(
                          '${filter.label} (${_analysis.filter(filter).length})',
                        ),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                  ],
                ),
                if (visible.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('Заданий в этой категории нет.'),
                  ),
                for (final question in visible)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Задание ${question.number}${question.part == null ? '' : ' · Часть ${question.part}'}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            question.unanswered
                                ? 'Без ответа'
                                : question.correct
                                ? 'Верно'
                                : 'Ошибка',
                          ),
                          Text(question.answer.question),
                          const SizedBox(height: 8),
                          Text('Ваш ответ: ${question.answer.selectedAnswer}'),
                          Text(
                            'Правильный ответ: ${question.answer.correctAnswer}',
                          ),
                          if (question.answer.explanation.isNotEmpty)
                            Text(learningText(question.answer.explanation)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
