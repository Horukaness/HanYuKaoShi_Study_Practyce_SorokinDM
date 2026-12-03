import 'package:flutter/material.dart';

import 'exercise_result.dart';
import 'exercise_result_repository.dart';
import 'exercise_result_tile.dart';
import 'attempt_kind.dart';

class ExerciseHistoryScreen extends StatefulWidget {
  const ExerciseHistoryScreen({super.key, required this.repository});

  final ExerciseResultRepository repository;

  @override
  State<ExerciseHistoryScreen> createState() => _ExerciseHistoryScreenState();
}

class _ExerciseHistoryScreenState extends State<ExerciseHistoryScreen> {
  int _limit = 30;
  AttemptKind? _kind;
  late Stream<List<ExerciseResult>> _history;

  @override
  void initState() {
    super.initState();
    _history = widget.repository.watchHistory(limit: _limit + 1);
  }

  void _reload() {
    setState(() {
      _history = widget.repository.watchHistory(limit: _limit + 1, kind: _kind);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('История попыток')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      ChoiceChip(
                        label: const Text('Все'),
                        selected: _kind == null,
                        onSelected: (_) => _filter(null),
                      ),
                      for (final kind in AttemptKind.values)
                        ChoiceChip(
                          label: Text(kind.label),
                          selected: _kind == kind,
                          onSelected: (_) => _filter(kind),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: StreamBuilder<List<ExerciseResult>>(
                    stream: _history,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Не удалось загрузить историю'),
                              TextButton(
                                onPressed: _reload,
                                child: const Text('Повторить'),
                              ),
                            ],
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final results = snapshot.data!;
                      if (results.isEmpty) {
                        return const Center(
                          child: Text(
                            'В этой категории пока нет завершённых попыток',
                          ),
                        );
                      }
                      final hasMore = results.length > _limit;
                      final visibleCount = hasMore ? _limit : results.length;
                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: visibleCount + (hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index < visibleCount) {
                            return ExerciseResultTile(
                              result: results[index],
                              showLesson: true,
                            );
                          }
                          return TextButton(
                            onPressed: () {
                              _limit += 30;
                              _reload();
                            },
                            child: const Text('Показать ещё'),
                          );
                        },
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

  void _filter(AttemptKind? kind) {
    _kind = kind;
    _limit = 30;
    _reload();
  }
}
