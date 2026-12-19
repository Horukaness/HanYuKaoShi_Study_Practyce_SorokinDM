import 'package:flutter/material.dart';

import '../dictionary/word_repository.dart';
import '../lessons/exercise_result_repository.dart';
import '../srs/srs_repository.dart';
import 'local_practice_tasks.dart';
import 'mistakes_screen.dart';
import 'practice_catalog_screen.dart';
import 'quick_session_screen.dart';
import '../content/content_scope.dart';
import '../content/catalog_practice_screen.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({
    super.key,
    required this.words,
    required this.results,
    required this.srs,
  });
  final WordRepository words;
  final ExerciseResultRepository results;
  final SrsRepository srs;

  @override
  Widget build(BuildContext context) {
    final catalog = ContentScope.maybeOf(context)?.catalog;
    return Scaffold(
      appBar: AppBar(title: const Text('Практика')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _item(
                  context,
                  Icons.headphones_outlined,
                  'Задания на слух',
                  'Прослушивание и выбор перевода',
                  catalog != null
                      ? CatalogPracticeScreen(
                          catalog: catalog,
                          results: results,
                          mode: CatalogPractice.listening,
                        )
                      : PracticeCatalogScreen(
                          title: 'Задания на слух',
                          tasks: listeningTasks,
                          repository: results,
                          showAudioSources: true,
                        ),
                ),
                _item(
                  context,
                  Icons.forum_outlined,
                  'Мини-диалоги',
                  'Знакомство, кафе и магазин',
                  catalog != null
                      ? CatalogPracticeScreen(
                          catalog: catalog,
                          results: results,
                          mode: CatalogPractice.dialogue,
                        )
                      : PracticeCatalogScreen(
                          title: 'Мини-диалоги',
                          tasks: dialogueTasks,
                          repository: results,
                        ),
                ),
                _item(
                  context,
                  Icons.timer_outlined,
                  'Занятие на пять минут',
                  'SRS, задание и написание',
                  QuickSessionScreen(words: words, results: results, srs: srs),
                ),
                _item(
                  context,
                  Icons.edit_note,
                  'Работа над ошибками',
                  'Повторение сохранённых ошибок',
                  MistakesScreen(repository: results),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Widget screen,
  ) => Card(
    child: ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () =>
          Navigator.of(context)
              .push<void>(MaterialPageRoute(builder: (_) => screen)),
    ),
  );
}
