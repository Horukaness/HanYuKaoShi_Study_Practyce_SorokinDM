import 'dart:math';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../dictionary/dictionary_screen.dart';
import '../dictionary/word_repository.dart';
import '../exams/exam_question_view.dart';
import '../lessons/exercise_answer.dart';
import '../lessons/exercise_result.dart';
import '../lessons/exercise_result_panel.dart';
import '../lessons/exercise_result_repository.dart';
import '../lessons/exercise_type.dart';
import '../practice/audio_prompt.dart';
import 'installed_catalog.dart';

class CatalogLessonScreen extends StatelessWidget {
  const CatalogLessonScreen({
    super.key,
    required this.catalog,
    required this.lesson,
    required this.words,
    required this.results,
  });
  final InstalledCatalog catalog;
  final CatalogLesson lesson;
  final WordRepository words;
  final ExerciseResultRepository results;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Урок HSK ${lesson.level}')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(lesson.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Text(lesson.theory),
          const SizedBox(height: 16),
          if (lesson.wordIds.isNotEmpty)
            OutlinedButton(
              onPressed: () async {
                final entries = (await words.getWords())
                    .where((word) => lesson.wordIds.contains(word.id))
                    .toList();
                if (!context.mounted) return;
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => DictionaryScreen(words: entries),
                  ),
                );
              },
              child: const Text('Слова урока'),
            ),
          for (final task in lesson.tasks)
            Card(
              child: ListTile(
                title: Text(task.prompt),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => CatalogTaskScreen(
                      catalog: catalog,
                      lesson: lesson,
                      task: task,
                      results: results,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class CatalogTaskScreen extends StatefulWidget {
  const CatalogTaskScreen({
    super.key,
    required this.catalog,
    required this.lesson,
    required this.task,
    required this.results,
  });
  final InstalledCatalog catalog;
  final CatalogLesson lesson;
  final CatalogTask task;
  final ExerciseResultRepository results;
  @override
  State<CatalogTaskScreen> createState() => _CatalogTaskScreenState();
}

class _CatalogTaskScreenState extends State<CatalogTaskScreen> {
  final _text = TextEditingController();
  final _chosen = <int>[];
  late final _order = List.generate(widget.task.tokens.length, (index) => index)
    ..shuffle(Random(widget.task.id.hashCode));
  int? _selected;
  bool _heard = false;
  int _attempt = 0;
  ExerciseResult? _result;

  @override
  void initState() {
    super.initState();
    _text.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _ready {
    if (widget.task.audio != null && !_heard) return false;
    return switch (widget.task.kind) {
      'choice' => _selected != null,
      'sentence' => _chosen.length == widget.task.tokens.length,
      'text' =>
        _text.text.trim().isNotEmpty &&
            (!_text.value.composing.isValid ||
                _text.value.composing.isCollapsed),
      _ => false,
    };
  }

  void _check() {
    if (!_ready) return;
    final task = widget.task;
    final String selected;
    final String correct;
    final bool accepted;
    String normalize(String value) => value.replaceAll(RegExp(r'\s+'), '');
    if (task.kind == 'choice') {
      final option = task.options[_selected!];
      selected = option.text.isEmpty
          ? 'Вариант ${_selected! + 1}'
          : option.text;
      final index = task.options.indexWhere((option) => option.correct);
      correct = task.options[index].text.isEmpty
          ? 'Вариант ${index + 1}'
          : task.options[index].text;
      accepted = option.correct;
    } else {
      selected = task.kind == 'sentence'
          ? _chosen.map((index) => task.tokens[index]).join()
          : _text.text;
      correct = task.correctAnswer;
      accepted = (task.kind == 'sentence' ? [correct] : task.acceptedAnswers)
          .any((answer) => normalize(answer) == normalize(selected));
    }
    final type = switch (task.kind) {
      'sentence' => ExerciseType.sentenceOrder,
      'text' => ExerciseType.pinyinWriting,
      _ =>
        task.audio != null
            ? ExerciseType.listening
            : task.type == 'fill_blank'
            ? ExerciseType.fillBlank
            : ExerciseType.matching,
    };
    setState(
      () => _result = ExerciseResult(
        id: const Uuid().v4(),
        lessonId: widget.lesson.id,
        exerciseId: task.id,
        contentVersion: widget.catalog.versionId,
        selectedAnswer: selected,
        correctAnswer: correct,
        completedAt: DateTime.now().toUtc(),
        exerciseType: type,
        answers: [
          ExerciseAnswer(
            question: task.prompt,
            questionId: task.id,
            selectedAnswer: selected,
            correctAnswer: correct,
            accepted: accepted,
            explanation: task.explanation,
            selectedOptionId: task.kind == 'choice'
                ? task.options[_selected!].id
                : null,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    return Scaffold(
      appBar: AppBar(title: Text('Задание HSK ${task.level}')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(task.prompt, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            if (task.image case final image?)
              ExamImage(path: image, label: 'Изображение задания'),
            if (_result == null) ...[
              if (task.audio case final audio?)
                AudioPrompt(
                  key: ValueKey(_attempt),
                  asset: audio,
                  onHeard: () => setState(() => _heard = true),
                ),
              if (task.kind == 'choice')
                for (var index = 0; index < task.options.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: OutlinedButton(
                      onPressed: task.audio == null || _heard
                          ? () => setState(() => _selected = index)
                          : null,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _selected == index
                            ? Theme.of(context).colorScheme.secondaryContainer
                            : null,
                      ),
                      child: Column(
                        children: [
                          if (task.options[index].image case final image?)
                            ExamImage(
                              path: image,
                              label: 'Вариант ${index + 1}',
                            ),
                          Text(
                            task.options[index].text.isEmpty
                                ? 'Вариант ${index + 1}'
                                : task.options[index].text,
                          ),
                        ],
                      ),
                    ),
                  ),
              if (task.kind == 'sentence') ...[
                Wrap(
                  spacing: 8,
                  children: [
                    for (var index = 0; index < _chosen.length; index++)
                      InputChip(
                        label: Text(task.tokens[_chosen[index]]),
                        onDeleted: () =>
                            setState(() => _chosen.removeAt(index)),
                      ),
                  ],
                ),
                const Divider(),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final index in _order)
                      ActionChip(
                        label: Text(task.tokens[index]),
                        onPressed: _chosen.contains(index)
                            ? null
                            : () => setState(() => _chosen.add(index)),
                      ),
                  ],
                ),
              ],
              if (task.kind == 'text')
                TextField(
                  controller: _text,
                  decoration: const InputDecoration(
                    labelText: 'Ответ иероглифами',
                  ),
                  autocorrect: false,
                  enableSuggestions: false,
                ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _ready ? _check : null,
                child: const Text('Проверить ответ'),
              ),
            ] else
              ExerciseResultPanel(
                result: _result!,
                repository: widget.results,
                onRepeat: () => setState(() {
                  _result = null;
                  _selected = null;
                  _chosen.clear();
                  _text.clear();
                  _heard = false;
                  _attempt++;
                }),
              ),
          ],
        ),
      ),
    );
  }
}
