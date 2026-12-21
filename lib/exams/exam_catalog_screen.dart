import '../lessons/exercise_result.dart';
import '../lessons/exercise_result_tile.dart';
import 'exam_materials.dart';
import 'exam_repository.dart';
import 'exam_session.dart';
import 'exam_attempt_screen.dart';

import 'package:flutter/material.dart';

import '../content/content_scope.dart';

import 'exam_catalog.dart';
import 'hsk3_exam.dart';
import 'exam_paper.dart';
import 'exam_question_view.dart';

class ExamCatalogScreen extends StatelessWidget {
  const ExamCatalogScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Пробные экзамены HSK 2.0')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final paper in [
          ...(ContentScope.maybeOf(context)?.catalog?.papers.isNotEmpty == true
              ? ContentScope.maybeOf(context)!.catalog!.papers
              : examPapers),
          if (!(ContentScope.maybeOf(context)?.catalog?.papers
                  .any((p) => p.level == 3 && p.mode == ExamMode.full) ??
              false))
            hsk3ExamPaper,
        ])
          Card(
            child: ListTile(
              title: Text(paper.title),
              subtitle: Text(
                '${paper.requiredTotal} заданий · ${paper.duration.inMinutes} минут\nПодготовлено: ${paper.questions.length}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => ExamDetailsScreen(paper: paper),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class ExamDetailsScreen extends StatefulWidget {
  const ExamDetailsScreen({super.key, required this.paper});
  final ExamPaper paper;
  @override
  State<ExamDetailsScreen> createState() => _ExamDetailsScreenState();
}

class _ExamDetailsScreenState extends State<ExamDetailsScreen> {
  bool _opening = false;
  String? _error;
  Future<ExamSession?>? _pending;
  Stream<List<ExerciseResult>>? _history;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repository = ExamStoreScope.of(context);
    _pending ??= repository.draft(paper.id);
    _history ??= repository.history(paper.id);
  }

  ExamPaper get paper => widget.paper;

  Future<void> _open() async {
    if (_opening) return;
    setState(() {
      _opening = true;
      _error = null;
    });
    String? materialMessage;
    try {
      final repository = ExamStoreScope.of(context);
      final content = ContentScope.read(context);
      final pending = await (_pending ?? repository.draft(paper.id));
      if (pending == null &&
          !paper.isSectionPractice &&
          paper.questions.length != paper.requiredTotal) {
        materialMessage =
            'Для полного экзамена нужны ${paper.requiredTotal} заданий. Сейчас подготовлено ${paper.questions.length}. Пока можно пройти тренировки разделов.';
      }
      if (pending == null ||
          (!pending.isFinished &&
              pending.remaining(DateTime.now()) > Duration.zero)) {
        await const ExamMaterials().verify(
          pending?.paper ?? paper,
          verifyFiles: content?.verifyFiles,
        );
      }
      final session = pending ?? ExamSession(paper);
      if (pending == null) await repository.save(session);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) =>
              ExamAttemptScreen(session: session, repository: repository),
        ),
      );
    } catch (_) {
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            scrollable: true,
            title: const Text('Не удалось открыть экзамен'),
            content: Text(
              materialMessage ?? 'Не удалось загрузить задания, аудиозаписи или сохранённую попытку. Закройте окно и попробуйте ещё раз.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Понятно'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _opening = false;
          _pending = ExamStoreScope.of(context).draft(paper.id);
        });
      }
    }
  }

  Future<void> _discard() async {
    final repository = ExamStoreScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить незавершённую попытку?'),
        content: const Text(
          'Ответы этой попытки будут удалены. История завершённых экзаменов сохранится.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _opening = true);
    try {
      await repository.discardDraft(paper.id);
      if (mounted) {
        setState(() {
          _pending = repository.draft(paper.id);
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Не удалось удалить черновик.');
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(paper.title)),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              paper.isSectionPractice
                  ? 'Тренировка раздела · ${paper.questions.length} заданий · ${paper.duration.inMinutes} минут'
                  : '${paper.requiredTotal} заданий · ${paper.duration.inMinutes} минут\nПодготовлено: ${paper.questions.length} из ${paper.requiredTotal}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (paper.isListeningReading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Тренировка аудирования и чтения без письменной части. '
                  'Задания адаптированы к выбору ответа; это не полный официальный вариант HSK.',
                ),
              ),
            if (paper.level == 2 && !paper.isSectionPractice) ...[
              const Text(
                'Тренировки разделов доступны на подготовленных заданиях. Полный экзамен запускается после наполнения всех частей.',
              ),
              for (final section in paper.requiredCounts.keys)
                FilledButton.tonal(
                  onPressed: _opening || paper.sectionQuestions(section).isEmpty
                      ? null
                      : () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => ExamDetailsScreen(
                              paper: paper.sectionPractice(section),
                            ),
                          ),
                        ),
                  child: Text(
                    'Тренировка: ${section.label} · ${paper.sectionQuestions(section).length} заданий',
                  ),
                ),
            ],
            for (final entry in paper.expectedCounts.entries)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    title: Text(entry.key.label),
                    subtitle: Text(
                      '${paper.sectionQuestions(entry.key).length}${paper.isSectionPractice ? '' : ' из ${entry.value}'} заданий · 100 учебных баллов',
                    ),
                  ),
                  for (final part
                      in (paper
                          .sectionQuestions(entry.key)
                          .map((q) => q.part)
                          .toSet()
                          .toList()
                        ..sort()))
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 16,
                        right: 16,
                        bottom: 8,
                      ),
                      child: Text(
                        'Часть $part: ${paper.sectionQuestions(entry.key).where((q) => q.part == part).length}${!paper.isSectionPractice && paper.partSizes(entry.key).length >= part ? ' из ${paper.partSizes(entry.key)[part - 1]}' : ''} заданий. ${paper.sectionQuestions(entry.key).firstWhere((q) => q.part == part).instruction}',
                      ),
                    ),
                ],
              ),
            Text(
              'Авторские учебные задания. Для аудирования использованы записи с синтезированной речью. '
              'Общий тренировочный балл — до ${paper.expectedCounts.length * 100}. Результат не является официальной оценкой HSK.',
            ),
            const SizedBox(height: 16),
            if (_error != null) Text(_error!),
            FutureBuilder<ExamSession?>(
              future: _pending,
              builder: (context, snapshot) {
                final pending = snapshot.data;
                final waiting =
                    snapshot.connectionState != ConnectionState.done;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (waiting) const LinearProgressIndicator(),
                    if (snapshot.hasError) ...[
                      const Text(
                        'Не удалось прочитать незавершённую попытку. Можно повторить загрузку или удалить только её черновик.',
                      ),
                      TextButton(
                        onPressed: _opening
                            ? null
                            : () => setState(
                                () =>
                                    _pending = ExamStoreScope.of(context)
                                        .draft(paper.id),
                              ),
                        child: const Text('Повторить загрузку'),
                      ),
                    ],
                    if (pending != null)
                      Text(
                        'Незавершённая попытка: ${pending.current.section.label}, вопрос ${pending.questionIndex + 1}; сохранено ответов ${pending.answeredCount}. '
                        '${pending.remaining(DateTime.now()) == Duration.zero ? 'Время истекло: будет сохранён результат.' : 'Таймер продолжает идти.'}',
                      ),
                    FilledButton(
                      onPressed: _opening || waiting || snapshot.hasError
                          ? null
                          : _open,
                      child: Text(
                        _opening
                            ? 'Открытие экзамена…'
                            : pending == null
                            ? (paper.isSectionPractice
                                  ? 'Начать тренировку'
                                  : 'Начать полный экзамен')
                            : pending.isFinished ||
                                  pending.remaining(DateTime.now()) ==
                                      Duration.zero
                            ? 'Сохранить результат'
                            : (paper.isSectionPractice
                                  ? 'Продолжить тренировку'
                                  : 'Продолжить экзамен'),
                      ),
                    ),
                    if (pending != null || snapshot.hasError)
                      TextButton(
                        onPressed: _opening ? null : _discard,
                        child: const Text('Удалить незавершённую попытку'),
                      ),
                  ],
                );
              },
            ),
            StreamBuilder<List<ExerciseResult>>(
              stream: _history,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text('Не удалось загрузить историю экзаменов.');
                }
                return Column(
                  children: [
                    if (snapshot.data?.isNotEmpty ?? false)
                      const Text('Последние попытки'),
                    for (final result in snapshot.data ?? <ExerciseResult>[])
                      ExerciseResultTile(result: result),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            if (paper.questions.isNotEmpty) ...[
              const Text('Пример задания'),
              ExamQuestionView(
                question: paper.sectionQuestions(ExamSection.reading).isEmpty
                    ? paper.questions.first
                    : paper.sectionQuestions(ExamSection.reading).first,
                enabled: false,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
