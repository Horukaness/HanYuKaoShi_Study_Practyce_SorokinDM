import 'package:flutter/material.dart';

import 'dictionary_menu.dart';
import 'word.dart';
import 'word_repository.dart';
import '../content/content_scope.dart';

class DictionaryPage extends StatefulWidget {
  const DictionaryPage({super.key, required this.repository});

  final WordRepository repository;

  @override
  State<DictionaryPage> createState() => _DictionaryPageState();
}

class _DictionaryPageState extends State<DictionaryPage> {
  late Future<List<Word>> _words;
  String? _version;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final version =
        ContentScope.maybeOf(context)?.catalog?.versionId ?? 'bundled';
    if (version != _version) {
      _version = version;
      _words = widget.repository.getWords();
    }
  }

  @override
  void initState() {
    super.initState();
    _words = widget.repository.getWords();
  }

  void _reload() {
    setState(() {
      _words = widget.repository.getWords();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Word>>(
      future: _words,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            !snapshot.hasError &&
            snapshot.data!.isNotEmpty) {
          return DictionaryMenu(words: snapshot.data!);
        }
        final isLoading = snapshot.connectionState != ConnectionState.done;
        return Scaffold(
          appBar: AppBar(title: const Text('Словарь HSK 2.0')),
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: isLoading
                    ? const CircularProgressIndicator(
                        semanticsLabel: 'Загрузка словаря',
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            snapshot.hasError
                                ? 'Не удалось загрузить словарь'
                                : 'Словарь пока пуст',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: _reload,
                            child: Text(
                              snapshot.hasError ? 'Повторить' : 'Обновить',
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
