import 'package:flutter/material.dart';

import '../accounts/account_scope.dart';
import '../accounts/api_client.dart';

class ContentAdminScreen extends StatefulWidget {
  const ContentAdminScreen({super.key});
  @override
  State<ContentAdminScreen> createState() => _ContentAdminScreenState();
}

class _ContentAdminScreenState extends State<ContentAdminScreen> {
  List<Map<String, dynamic>>? _versions;
  String? _error;
  bool _busy = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_versions == null && !_busy) _load();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Не удалось загрузить материалы. Повторите попытку.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _load() => _run(() async {
    final response = await AccountScope.of(context).authorizedRequest(
      '/api/admin/content',
      maxResponseBytes: 2 * 1024 * 1024,
    );
    if (mounted) {
      setState(
        () => _versions = (response['versions'] as List)
            .cast<Map<String, dynamic>>(),
      );
    }
  });
  Future<void> _create() async {
    final code = TextEditingController(), description = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Новая версия'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: code,
              decoration: const InputDecoration(labelText: 'Код версии'),
            ),
            TextField(
              controller: description,
              decoration: const InputDecoration(labelText: 'Описание'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Создать'),
          ),
        ],
      ),
    );
    final values = {
      'code': code.text.trim(),
      'description': description.text.trim(),
    };
    code.dispose();
    description.dispose();
    if (accepted != true || !mounted) return;
    await _run(
      () => AccountScope.of(
        context,
      ).authorizedRequest('/api/admin/content', method: 'POST', body: values),
    );
    if (_error == null) await _load();
  }

  Future<void> _operation(
    Map<String, dynamic> version,
    String operation,
  ) async {
    final account = AccountScope.of(context);
    if (operation != 'validate') {
      final yes = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(
            operation == 'publish'
                ? 'Опубликовать версию?'
                : 'Удалить черновик?',
          ),
          content: Text(
            operation == 'publish'
                ? 'После публикации материалы этой версии нельзя будет изменять.'
                : 'Материалы черновика будут удалены.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Подтвердить'),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
    }
    await _run(() async {
      await account.authorizedRequest(
        '/api/admin/content/${version['id']}${operation == 'delete' ? '' : '/$operation'}',
        method: operation == 'delete' ? 'DELETE' : 'POST',
      );
      if (mounted && operation == 'validate') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Материалы готовы к публикации.')),
        );
      }
    });
    if (_error == null) await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Управление материалами'),
      actions: [
        IconButton(
          onPressed: _busy ? null : _load,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: _busy ? null : _create,
      child: const Icon(Icons.add),
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_busy) const LinearProgressIndicator(),
        if (_error case final error?) Text(error),
        if (_versions?.isEmpty == true) const Text('Версии ещё не созданы.'),
        for (final version in _versions ?? <Map<String, dynamic>>[])
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    version['code'] as String,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(version['description'] as String),
                  Text(switch (version['status']) {
                    'draft' => 'Черновик',
                    'published' => 'Опубликовано',
                    _ => 'Архив',
                  }),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => Navigator.of(context).push<void>(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ContentWordsScreen(version: version),
                                ),
                              ),
                        child: const Text('Словарь'),
                      ),
                      if (version['status'] == 'draft') ...[
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => _operation(version, 'validate'),
                          child: const Text('Проверить'),
                        ),
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => _operation(version, 'publish'),
                          child: const Text('Опубликовать'),
                        ),
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => _operation(version, 'delete'),
                          child: const Text('Удалить'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class ContentWordsScreen extends StatefulWidget {
  const ContentWordsScreen({super.key, required this.version});
  final Map<String, dynamic> version;
  @override
  State<ContentWordsScreen> createState() => _ContentWordsScreenState();
}

class _ContentWordsScreenState extends State<ContentWordsScreen> {
  List<Map<String, dynamic>>? _words;
  String? _error;
  bool _busy = false;
  bool get _editable => widget.version['status'] == 'draft';
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_words == null && !_busy) _load();
  }

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await AccountScope.of(context).authorizedRequest(
        '/api/admin/content/${widget.version['id']}/words',
        maxResponseBytes: 8 * 1024 * 1024,
      );
      if (mounted) {
        setState(
          () =>
              _words = (result['records'] as List).cast<Map<String, dynamic>>(),
        );
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit([Map<String, dynamic>? word]) async {
    final hanzi = TextEditingController(text: word?['hanzi'] as String?),
        pinyin = TextEditingController(text: word?['pinyin'] as String?),
        translation = TextEditingController(
          text: word?['translation'] as String?,
        );
    var level = word?['hsk_level_id'] as int? ?? 1;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setDialogState) => AlertDialog(
          title: Text(word == null ? 'Новое слово' : 'Редактирование слова'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: hanzi,
                  decoration: const InputDecoration(labelText: 'Иероглифы'),
                ),
                TextField(
                  controller: pinyin,
                  decoration: const InputDecoration(
                    labelText: 'Пиньинь с тонами',
                  ),
                ),
                TextField(
                  controller: translation,
                  decoration: const InputDecoration(labelText: 'Перевод'),
                ),
                DropdownButton<int>(
                  value: level,
                  items: [
                    for (final n in [1, 2, 3, 4])
                      DropdownMenuItem(value: n, child: Text('HSK $n')),
                  ],
                  onChanged: (n) => setDialogState(() => level = n!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
    final body = {
      'id': word?['id'],
      'hanzi': hanzi.text,
      'pinyin': pinyin.text,
      'translation': translation.text,
      'level': level,
    };
    hanzi.dispose();
    pinyin.dispose();
    translation.dispose();
    if (accepted != true || !mounted) return;
    try {
      await AccountScope.of(context).authorizedRequest(
        '/api/admin/content/${widget.version['id']}/word',
        method: 'POST',
        body: body,
      );
      await _load();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _delete(Map<String, dynamic> word) async {
    final account = AccountScope.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Удалить ${word['hanzi']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      await account.authorizedRequest(
        '/api/admin/content/${widget.version['id']}/words/delete',
        method: 'POST',
        body: {'id': word['id']},
      );
      await _load();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Словарь · ${widget.version['code']}'),
      actions: [
        IconButton(
          onPressed: _busy ? null : _load,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    floatingActionButton: _editable
        ? FloatingActionButton(
            onPressed: _busy ? null : () => _edit(),
            child: const Icon(Icons.add),
          )
        : null,
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_busy) const LinearProgressIndicator(),
        if (_error case final error?) Text(error),
        if (_words?.isEmpty == true) const Text('Слова ещё не добавлены.'),
        for (final word in _words ?? <Map<String, dynamic>>[])
          Card(
            child: ListTile(
              title: Text('${word['hanzi']} · ${word['pinyin']}'),
              subtitle: Text(
                'HSK ${word['hsk_level_id']} · ${word['translation']}',
              ),
              onTap: _editable ? () => _edit(word) : null,
              trailing: _editable
                  ? IconButton(
                      onPressed: () => _delete(word),
                      icon: const Icon(Icons.delete_outline),
                    )
                  : null,
            ),
          ),
      ],
    ),
  );
}
