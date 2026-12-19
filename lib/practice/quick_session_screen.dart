import 'dart:async';

import 'package:flutter/material.dart';

import '../characters/character_trainer_screen.dart';
import '../dictionary/word_repository.dart';
import '../lessons/exercise_result_repository.dart';
import '../content/content_scope.dart';
import '../content/catalog_lesson_screen.dart';
import '../lessons/fill_blank_exercise_screen.dart';
import '../srs/srs_repository.dart';
import '../srs/srs_review_item.dart';
import '../srs/srs_session_screen.dart';
import 'quick_session_plan.dart';

class QuickSessionScreen extends StatefulWidget {
  const QuickSessionScreen({
    super.key,
    required this.words,
    required this.results,
    required this.srs,
  });

  final WordRepository words;
  final ExerciseResultRepository results;
  final SrsRepository srs;

  @override
  State<QuickSessionScreen> createState() => _QuickSessionScreenState();
}

class _QuickSessionScreenState extends State<QuickSessionScreen>
    with WidgetsBindingObserver {
  int _level = 1;
  Future<QuickSessionPlan>? _loading;
  QuickSessionPlan? _plan;
  final _done = <QuickStage>{};
  final _clock = Stopwatch();
  Timer? _timer;
  bool _opening = false;
  bool _planning = false;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _start() {
    if (_planning || _plan != null) return;
    setState(() {
      _planning = true;
      _loading =
          QuickSessionPlan.load(
                level: _level,
                words: widget.words,
                srs: widget.srs,
                catalog: ContentScope.read(context)?.catalog,
                characters: ContentScope.read(context)?.reviewCharacters(),
              )
              .then((plan) {
                if (mounted) {
                  _plan = plan;
                  _clock.start();
                  _timer = Timer.periodic(const Duration(seconds: 1), (_) {
                    if (mounted && _clock.isRunning) setState(() {});
                  });
                }
                return plan;
              })
              .whenComplete(() => _planning = false);
    });
  }

  bool get _finished => _plan != null && _plan!.stages.every(_done.contains);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _plan != null && !_finished) {
      _clock.start();
    } else if (state != AppLifecycleState.resumed) {
      _clock.stop();
    }
  }

  Future<List<SrsReviewItem>> _remaining(QuickSessionPlan plan) async {
    final items = <SrsReviewItem>[];
    for (final item in plan.reviews) {
      final card = await widget.srs.watchCard(item.card.target).first;
      if (card == null) throw StateError('Слово больше недоступно');
      if (card.revision <= item.card.revision) {
        items.add(
          item.character != null
              ? SrsReviewItem.character(character: item.character!, card: card)
              : SrsReviewItem(word: item.word!, card: card),
        );
      }
    }
    return items;
  }

  Future<void> _open(QuickStage stage) async {
    if (_opening || _done.contains(stage)) return;
    final plan = _plan!;
    setState(() {
      _opening = true;
      _feedback = null;
    });
    try {
      bool completed;
      switch (stage) {
        case QuickStage.reviews:
          final remaining = await _remaining(plan);
          if (!mounted) return;
          if (remaining.isNotEmpty) {
            await Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) =>
                    SrsSessionScreen(items: remaining, repository: widget.srs),
              ),
            );
          }
          completed = (await _remaining(plan)).isEmpty;
        case QuickStage.exercise:
          final before =
              (await widget.results.watchForLesson(plan.lessonId).first)
                  .map((result) => result.id)
                  .toSet();
          if (!mounted) return;
          await Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => plan.catalog != null
                  ? CatalogTaskScreen(
                      catalog: plan.catalog!,
                      lesson: plan.catalogLesson!,
                      task: plan.catalogTask!,
                      results: widget.results,
                    )
                  : FillBlankExerciseScreen(
                      lesson: plan.lesson!,
                      resultRepository: widget.results,
                    ),
            ),
          );
          final after = await widget.results
              .watchForLesson(plan.lessonId)
              .first;
          completed = after.any(
            (result) =>
                !before.contains(result.id) &&
                result.exerciseId == plan.taskId &&
                result.contentVersion == plan.version,
          );
        case QuickStage.handwriting:
          var saved = false;
          await Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => CharacterTrainerScreen(
                initialCharacterId: plan.character!.id,
                onDrawingSaved: () => saved = true,
              ),
            ),
          );
          completed = saved;
      }
      if (!mounted) return;
      setState(() {
        if (completed) {
          _done.add(stage);
        } else {
          _feedback =
              'Шаг ещё не завершён. Выполните действие и сохраните результат.';
        }
        if (_finished) {
          _clock.stop();
          _timer?.cancel();
        }
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _feedback =
              'Не удалось проверить результат шага. Повторите попытку.',
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _clock.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Занятие на пять минут')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_loading == null) ...[
                const Text(
                  'Небольшая подборка: повторения SRS, задание и практика написания.',
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final level in [1, 2, 3])
                      ChoiceChip(
                        label: Text('HSK $level'),
                        selected: level == _level,
                        onSelected: (_) => setState(() => _level = level),
                      ),
                  ],
                ),
                FilledButton(
                  onPressed: _start,
                  child: const Text('Составить занятие'),
                ),
              ] else
                FutureBuilder<QuickSessionPlan>(
                  future: _loading,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Column(
                        children: [
                          const Text('Не удалось составить занятие'),
                          TextButton(
                            onPressed: _start,
                            child: const Text('Повторить загрузку'),
                          ),
                        ],
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final plan = snapshot.data!;
                    final remaining = (300 - _clock.elapsed.inSeconds).clamp(
                      0,
                      300,
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _finished
                              ? 'Занятие завершено'
                              : 'Осталось: ${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          'Выполнено шагов: ${_done.length} из ${plan.stages.length}',
                        ),
                        if (remaining == 0 && !_finished)
                          const Text(
                            'Пять минут прошли. Можно спокойно закончить текущий шаг.',
                          ),
                        if (plan.reviews.isEmpty)
                          const Text(
                            'Очередь SRS сейчас пуста — в занятии будут два шага.',
                          ),
                        const SizedBox(height: 16),
                        for (var index = 0; index < plan.stages.length; index++)
                          Card(
                            child: ListTile(
                              leading: Icon(
                                _done.contains(plan.stages[index])
                                    ? Icons.check_circle_outline
                                    : Icons.circle_outlined,
                              ),
                              title: Text(switch (plan.stages[index]) {
                                QuickStage.reviews =>
                                  'Повторить карточки: ${plan.reviews.length}',
                                QuickStage.exercise => plan.title,
                                QuickStage.handwriting =>
                                  'Написать и сохранить иероглиф ${plan.character!.hanzi}',
                              }),
                              subtitle: _done.contains(plan.stages[index])
                                  ? const Text('Выполнено')
                                  : null,
                              onTap:
                                  _opening ||
                                      _done.contains(plan.stages[index]) ||
                                      index > 0 &&
                                          !_done.contains(
                                            plan.stages[index - 1],
                                          )
                                  ? null
                                  : () => _open(plan.stages[index]),
                            ),
                          ),
                        if (_opening)
                          const LinearProgressIndicator(
                            semanticsLabel: 'Проверка выполнения',
                          ),
                        if (_feedback != null) Text(_feedback!),
                        if (_finished) ...[
                          const Text(
                            'Ответы, повторения и рисунок сохранены. Оценки заданий доступны в истории.',
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Завершить занятие'),
                          ),
                        ],
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
