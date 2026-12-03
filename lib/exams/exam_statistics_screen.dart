import 'package:flutter/material.dart';

import '../lessons/attempt_kind.dart';
import '../lessons/exercise_result_format.dart';
import 'exam_result_screen.dart';
import 'exam_statistics_repository.dart';

class ExamStatisticsScreen extends StatefulWidget {
  const ExamStatisticsScreen({super.key, required this.repository});
  final ExamStatisticsRepository repository;
  @override
  State<ExamStatisticsScreen> createState() => _ExamStatisticsScreenState();
}

class _ExamStatisticsScreenState extends State<ExamStatisticsScreen> {
  late Stream<List<ExamStatisticsEntry>> _attempts = widget.repository
      .watchAttempts();
  int _level = 1;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Статистика экзаменов')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            children: [
              Wrap(
                spacing: 8,
                children: [
                  for (final level in [1, 2, 3])
                    ChoiceChip(
                      label: Text('HSK $level'),
                      selected: _level == level,
                      onSelected: (_) => setState(() => _level = level),
                    ),
                ],
              ),
              Expanded(
                child: StreamBuilder<List<ExamStatisticsEntry>>(
                  stream: _attempts,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Не удалось загрузить статистику экзаменов.',
                            ),
                            TextButton(
                              onPressed: () => setState(
                                () => _attempts = widget.repository
                                    .watchAttempts(),
                              ),
                              child: const Text('Повторить'),
                            ),
                          ],
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final entries = snapshot.data!
                        .where((entry) => entry.level == _level)
                        .toList();
                    if (entries.isEmpty) {
                      return Center(
                        child: Text(
                          'Завершённых экзаменов или разделов HSK $_level пока нет.',
                        ),
                      );
                    }
                    final full = entries
                        .where((entry) => entry.kind == AttemptKind.fullExam)
                        .toList();
                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text('Полных экзаменов: ${full.length}'),
                        Text(
                          'Отдельных разделов: ${entries.length - full.length}',
                        ),
                        if (full.isNotEmpty)
                          Text(
                            'Лучший общий балл: ${full.map((entry) => entry.score).reduce((a, b) => a > b ? a : b).toStringAsFixed(0)}',
                          ),
                        const Text(
                          'Изменение балла сравнивается с предыдущей попыткой того же варианта и версии. Разделы учитываются отдельно от полных экзаменов.',
                        ),
                        for (final entry in entries)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  Text(entry.kind.label),
                                  Text(formatAttemptDate(entry.completedAt)),
                                  Text(
                                    '${entry.kind == AttemptKind.fullExam ? 'Общий балл' : 'Балл раздела'}: ${entry.score.toStringAsFixed(0)} из ${entry.maximum}',
                                  ),
                                  for (final section in entry.sections)
                                    Text(
                                      '${section.section.label}: ${section.score.toStringAsFixed(0)} из ${section.maximum} · ${section.correct} из ${section.total} ответов',
                                    ),
                                  Text(
                                    entry.change == null
                                        ? 'Первая попытка этого варианта'
                                        : 'Изменение: ${entry.change! > 0 ? '+' : ''}${entry.change!.toStringAsFixed(0)} баллов',
                                  ),
                                  if (entry.kind == AttemptKind.fullExam)
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).push<void>(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  ExamSavedResultScreen(
                                                    attemptId: entry.attemptId,
                                                  ),
                                            ),
                                          ),
                                      child: const Text('Открыть результат'),
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
