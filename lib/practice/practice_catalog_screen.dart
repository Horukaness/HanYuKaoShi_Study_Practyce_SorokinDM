import 'package:flutter/material.dart';

import '../lessons/exercise_result_repository.dart';
import 'choice_task_screen.dart';
import 'practice_task.dart';

class PracticeCatalogScreen extends StatelessWidget {
  const PracticeCatalogScreen({
    super.key,
    required this.title,
    required this.tasks,
    required this.repository,
  });

  final String title;
  final List<PracticeTask> tasks;
  final ExerciseResultRepository repository;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final task in tasks)
                Card(
                  child: ListTile(
                    title: Text(task.title),
                    subtitle: Text('HSK ${task.hskLevel} · ${task.type.label}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => ChoiceTaskScreen(
                          task: task,
                          repository: repository,
                        ),
                      ),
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
