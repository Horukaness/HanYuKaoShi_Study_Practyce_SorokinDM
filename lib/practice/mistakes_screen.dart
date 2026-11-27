import 'package:flutter/material.dart';

import '../lessons/exercise_result.dart';
import '../lessons/exercise_result_repository.dart';
import '../lessons/exercise_result_format.dart';
import 'mistake_queue.dart';
import 'mistake_review_screen.dart';

class MistakesScreen extends StatefulWidget {
  const MistakesScreen({super.key, required this.repository});
  final ExerciseResultRepository repository;

  @override
  State<MistakesScreen> createState() => _MistakesScreenState();
}

class _MistakesScreenState extends State<MistakesScreen> {
  late Stream<List<ExerciseResult>> _history;
  bool _showMastered = false;

  @override
  void initState() {
    super.initState();
    _history = widget.repository.watchHistory(limit: null);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Работа над ошибками')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: StreamBuilder<List<ExerciseResult>>(
            stream: _history,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Не удалось загрузить ошибки'),
                    TextButton(
                      onPressed: () => setState(
                        () => _history = widget.repository.watchHistory(
                          limit: null,
                        ),
                      ),
                      child: const Text('Повторить загрузку'),
                    ),
                  ],
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final queue = buildMistakeQueue(snapshot.data!);
              final mastered = queue.where((entry) => entry.mastered).length;
              final visible = queue
                  .where((entry) => _showMastered || !entry.mastered)
                  .toList();
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Нужно повторить: ${queue.length - mastered} · Закреплено: $mastered',
                  ),
                  FilterChip(
                    label: const Text('Показать закреплённые'),
                    selected: _showMastered,
                    onSelected: (value) =>
                        setState(() => _showMastered = value),
                  ),
                  const SizedBox(height: 16),
                  if (visible.isEmpty) const Text('Ошибок для повторения нет'),
                  for (final entry in visible)
                    Card(
                      child: ListTile(
                        leading: Icon(
                          entry.mastered
                              ? Icons.check_circle_outline
                              : Icons.edit_note,
                        ),
                        title: Text(lessonTitleFor(entry.source.lessonId)),
                        subtitle: Text(
                          '${entry.source.exerciseType.label}\n${entry.mastered ? 'Закреплено' : entry.prompt}',
                        ),
                        trailing: entry.mastered
                            ? null
                            : const Icon(Icons.chevron_right),
                        onTap: entry.mastered
                            ? null
                            : () => Navigator.of(context).push<void>(
                                MaterialPageRoute(
                                  builder: (_) => MistakeReviewScreen(
                                    entry: entry,
                                    repository: widget.repository,
                                  ),
                                ),
                              ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
