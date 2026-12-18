import 'package:flutter/material.dart';

import '../dictionary/dictionary_page.dart';
import '../dictionary/word_repository.dart';
import 'srs_date_format.dart';
import 'srs_overview.dart';
import 'srs_repository.dart';
import 'srs_review_item.dart';
import 'srs_session_screen.dart';
import 'srs_target.dart';
import '../characters/character_trainer_screen.dart';
import '../characters/study_character.dart';
import '../content/content_scope.dart';

class SrsQueueScreen extends StatefulWidget {
  const SrsQueueScreen({
    super.key,
    required this.repository,
    required this.wordRepository,
  });

  final SrsRepository repository;
  final WordRepository wordRepository;

  @override
  State<SrsQueueScreen> createState() => _SrsQueueScreenState();
}

class _SrsQueueScreenState extends State<SrsQueueScreen>
    with WidgetsBindingObserver {
  late Future<({SrsOverview overview, List<SrsReviewItem> items})> _queue;
  SrsItemType? _type;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _queue = _load();
  }

  Future<({SrsOverview overview, List<SrsReviewItem> items})> _load() async {
    final content = ContentScope.read(context);
    final words = {
      for (final word
          in await (content?.reviewWords() ?? widget.wordRepository.getWords()))
        word.id: word,
    };
    final overview = await widget.repository.getOverview();
    final items = <SrsReviewItem>[];
    for (final card in overview.dueCards) {
      items.add(
        SrsReviewItem.resolve(
          card,
          words,
          content?.reviewCharacters() ?? studyCharacters,
        ),
      );
    }
    return (overview: overview, items: items);
  }

  void _reload() {
    setState(() {
      _queue = _load();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _reload();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => page));
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Повторение')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: FutureBuilder<({SrsOverview overview, List<SrsReviewItem> items})>(
              future: _queue,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Не удалось загрузить очередь повторения'),
                        TextButton(
                          onPressed: _reload,
                          child: const Text('Повторить'),
                        ),
                      ],
                    ),
                  );
                }
                final data = snapshot.data!;
                final items = data.items
                    .where(
                      (item) => _type == null || item.card.target.type == _type,
                    )
                    .toList();
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Все'),
                          selected: _type == null,
                          onSelected: (_) => setState(() => _type = null),
                        ),
                        for (final type in SrsItemType.values)
                          ChoiceChip(
                            label: Text(
                              type == SrsItemType.word ? 'Слова' : 'Иероглифы',
                            ),
                            selected: _type == type,
                            onSelected: (_) => setState(() => _type = type),
                          ),
                      ],
                    ),
                    Text(
                      'К повторению сейчас: ${items.length}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text('Всего в повторении: ${data.overview.totalCards}'),
                    const SizedBox(height: 16),
                    if (items.isEmpty)
                      Text(
                        data.overview.totalCards == 0
                            ? 'Добавьте слова из словаря или иероглифы из тренажёра.'
                            : 'Сейчас повторять нечего',
                      ),
                    if (data.overview.nextReviewAt != null)
                      Text(
                        'Ближайшее повторение: ${formatSrsDate(data.overview.nextReviewAt!)}',
                      ),
                    if (items.isNotEmpty) ...[
                      FilledButton(
                        onPressed: () => _open(
                          SrsSessionScreen(
                            items: items,
                            repository: widget.repository,
                          ),
                        ),
                        child: const Text('Начать повторение'),
                      ),
                      for (final item in items)
                        ListTile(
                          title: Text(item.hanzi),
                          subtitle: Text(
                            '${item.card.target.type.label}${item.level == null ? '' : ' · HSK ${item.level}'}',
                          ),
                        ),
                    ],
                    TextButton(
                      onPressed: _reload,
                      child: const Text('Обновить очередь'),
                    ),
                    OutlinedButton(
                      onPressed: () => _open(const CharacterTrainerScreen()),
                      child: const Text('Открыть иероглифы'),
                    ),
                    OutlinedButton(
                      onPressed: () => _open(
                        DictionaryPage(repository: widget.wordRepository),
                      ),
                      child: const Text('Открыть словарь'),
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
}
