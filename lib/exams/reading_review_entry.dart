import 'package:flutter/material.dart';

import '../lessons/exercise_result.dart';
import 'reading_correction.dart';
import 'reading_mistake_review_screen.dart';
import 'reading_result_analysis.dart';
import 'reading_review_repository.dart';

class ReadingReviewEntry extends StatefulWidget {
  const ReadingReviewEntry({
    super.key,
    required this.result,
    required this.repository,
  });
  final ExerciseResult result;
  final ReadingReviewRepository repository;

  @override
  State<ReadingReviewEntry> createState() => _ReadingReviewEntryState();
}

class _ReadingReviewEntryState extends State<ReadingReviewEntry> {
  late final _analysis = ReadingResultAnalysis(widget.result);
  late var _progress = widget.repository.watchProgress(widget.result.id);

  @override
  Widget build(BuildContext context) {
    final eligible = _analysis.reviewableMistakes;
    if (_analysis.mistakes.isEmpty) {
      return const Text('Все задания решены верно.');
    }
    if (eligible.isEmpty) {
      return const Text(
        'Для повторения этих заданий не сохранены варианты ответа. Их можно просмотреть в разборе.',
      );
    }
    return StreamBuilder<ReadingReviewProgress>(
      stream: _progress,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Column(
            children: [
              const Text('Не удалось загрузить исправления.'),
              TextButton(
                onPressed: () => setState(() {
                  _progress = widget.repository.watchProgress(widget.result.id);
                }),
                child: const Text('Повторить загрузку исправлений'),
              ),
            ],
          );
        }
        if (!snapshot.hasData) return const LinearProgressIndicator();
        final remaining = eligible
            .where((q) => !snapshot.data!.mastered.contains(q.id))
            .length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Исправлено: ${eligible.length - remaining} из ${eligible.length}',
            ),
            if (eligible.length < _analysis.mistakes.length)
              Text(
                'Без вариантов для повторения: ${_analysis.mistakes.length - eligible.length}',
              ),
            if (remaining > 0)
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => ReadingMistakeReviewScreen(
                      result: widget.result,
                      repository: widget.repository,
                    ),
                  ),
                ),
                icon: const Icon(Icons.replay),
                label: Text('Повторить ошибки ($remaining)'),
              )
            else
              const Text('Все доступные ошибки исправлены.'),
            const Text('Повторение не меняет результат экзамена.'),
          ],
        );
      },
    );
  }
}
