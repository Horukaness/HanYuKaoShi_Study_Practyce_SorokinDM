import 'package:flutter/material.dart';

import '../lessons/exercise_result.dart';
import '../lessons/exercise_result_panel.dart';
import '../lessons/exercise_result_repository.dart';
import 'audio_prompt.dart';
import 'practice_task.dart';

class ChoiceTaskScreen extends StatefulWidget {
  const ChoiceTaskScreen({
    super.key,
    required this.task,
    required this.repository,
    this.audioFactory,
  });

  final PracticeTask task;
  final ExerciseResultRepository repository;
  final StudyAudio Function()? audioFactory;

  @override
  State<ChoiceTaskScreen> createState() => _ChoiceTaskScreenState();
}

class _ChoiceTaskScreenState extends State<ChoiceTaskScreen> {
  String? _selected;
  bool _heard = false;
  int _attempt = 0;
  ExerciseResult? _result;

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final canAnswer = task.audioAsset == null || _heard;
    return Scaffold(
      appBar: AppBar(title: Text(task.title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('HSK ${task.hskLevel} · ${task.type.label}'),
                const SizedBox(height: 16),
                Text(
                  task.prompt,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                if (_result == null) ...[
                  if (task.audioAsset case final asset?) ...[
                    AudioPrompt(
                      key: ValueKey(_attempt),
                      asset: asset,
                      onHeard: () => setState(() => _heard = true),
                      audioFactory: widget.audioFactory,
                    ),
                    const SizedBox(height: 8),
                    if (!_heard)
                      const Text(
                        'Прослушайте запись до конца, затем выберите ответ.',
                      ),
                  ],
                  for (final option in task.options)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: OutlinedButton(
                        onPressed: canAnswer
                            ? () => setState(() => _selected = option)
                            : null,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: _selected == option
                              ? Theme.of(context).colorScheme.secondaryContainer
                              : null,
                        ),
                        child: Text(option),
                      ),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _selected == null || !canAnswer
                        ? null
                        : () =>
                              setState(() => _result = task.answer(_selected!)),
                    child: const Text('Проверить ответ'),
                  ),
                ] else
                  ExerciseResultPanel(
                    key: ValueKey(_result!.id),
                    result: _result!,
                    repository: widget.repository,
                    onRepeat: () => setState(() {
                      _selected = null;
                      _heard = false;
                      _result = null;
                      _attempt++;
                    }),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
