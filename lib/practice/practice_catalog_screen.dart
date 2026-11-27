import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../lessons/exercise_result_repository.dart';
import 'choice_task_screen.dart';
import 'practice_task.dart';

class PracticeCatalogScreen extends StatelessWidget {
  const PracticeCatalogScreen({
    super.key,
    required this.title,
    required this.tasks,
    required this.repository,
    this.showAudioSources = false,
  });

  final String title;
  final List<PracticeTask> tasks;
  final ExerciseResultRepository repository;
  final bool showAudioSources;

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
              if (showAudioSources)
                TextButton(
                  onPressed: () async {
                    try {
                      final text = await rootBundle.loadString(
                        'assets/audio/SOURCES.txt',
                      );
                      if (!context.mounted) return;
                      await showDialog<void>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Источники аудио'),
                          content: SingleChildScrollView(
                            child: SelectableText(text),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Закрыть'),
                            ),
                          ],
                        ),
                      );
                    } catch (_) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Не удалось загрузить сведения об аудио',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Авторы и лицензия аудио'),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
