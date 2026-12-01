import 'exam_materials.dart';
import 'exam_repository.dart';
import 'exam_session.dart';
import 'exam_attempt_screen.dart';

import 'package:flutter/material.dart';

import 'exam_catalog.dart';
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
        for (final paper in examPapers)
          Card(
            child: ListTile(
              title: Text(paper.title),
              subtitle: Text(
                '${paper.questions.length} заданий · ${paper.duration.inMinutes} минут',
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
  ExamPaper get paper => widget.paper;

  Future<void> _open() async {
    if (_opening) return;
    setState(() {
      _opening = true;
      _error = null;
    });
    try {
      final repository = ExamStoreScope.of(context);
      final pending = await repository.draft(paper.id);
      await const ExamMaterials().verify(pending?.paper ?? paper);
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
            content: const Text(
              'Не удалось загрузить задания, аудиозаписи или сохранённую попытку. Закройте окно и попробуйте ещё раз.',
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
              '${paper.questions.length} заданий · ${paper.duration.inMinutes} минут',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            for (final entry in paper.expectedCounts.entries)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    title: Text(entry.key.label),
                    subtitle: Text(
                      '${entry.value} заданий · 100 учебных баллов',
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
                        'Часть $part: ${paper.sectionQuestions(entry.key).where((q) => q.part == part).length} заданий. ${paper.sectionQuestions(entry.key).firstWhere((q) => q.part == part).instruction}',
                      ),
                    ),
                ],
              ),
            const Text(
              'Авторские учебные задания. Аудио озвучено синтезом речи; каждое задание прочитано дважды. '
              'Общий тренировочный балл — до 200. Результат не является официальной оценкой HSK.',
            ),
            const SizedBox(height: 16),
            if (_error != null) Text(_error!),
            FilledButton(
              onPressed: _opening ? null : _open,
              child: Text(_opening ? 'Открытие экзамена…' : 'Начать экзамен'),
            ),
            const Text('Пример задания чтения'),
            ExamQuestionView(
              question: paper.sectionQuestions(ExamSection.reading).first,
              enabled: false,
            ),
          ],
        ),
      ),
    ),
  );
}
