import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../accounts/account_scope.dart';
import '../accounts/api_client.dart';
import '../storage/study_storage_scope.dart';
import 'content_download_repository.dart';
import 'content_version.dart';
import 'content_scope.dart';

class ContentDownloadScreen extends StatefulWidget {
  const ContentDownloadScreen({super.key});

  @override
  State<ContentDownloadScreen> createState() => _ContentDownloadScreenState();
}

class _ContentDownloadScreenState extends State<ContentDownloadScreen> {
  final _server = TextEditingController();
  ContentDownloadRepository? _repository;
  List<ContentVersion> _versions = [];
  List<DownloadedContent> _downloaded = [];
  bool _busy = false;
  String? _error;
  String? _notice;
  ApiCancellation? _cancellation;
  double? _progress;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_repository != null) return;
    _server.text =
        AccountScope.of(context).session?.server.toString() ??
        const String.fromEnvironment(
          'API_URL',
          defaultValue: 'https://localhost:7443',
        );
    _repository = ContentDownloadRepository(
      directory:
          StudyStorageScope.maybeOf(context)?.directory ??
          getApplicationSupportDirectory,
    );
    _readDownloaded();
  }

  Future<void> _readDownloaded() async {
    try {
      final entries = await _repository!.downloaded(
        parseServerAddress(_server.text),
      );
      if (mounted) setState(() => _downloaded = entries);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Не удалось прочитать скачанные материалы.');
      }
    }
  }

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
      _versions = [];
    });
    try {
      final server = parseServerAddress(_server.text);
      final downloaded = await _repository!.downloaded(server);
      if (mounted) setState(() => _downloaded = downloaded);
      final versions = await _repository!.versions(server);
      if (mounted) setState(() => _versions = versions);
    } catch (exception) {
      if (mounted) {
        setState(
          () => _error = exception is ApiException
              ? exception.message
              : 'Не удалось получить каталог материалов.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _download(ContentVersion version) async {
    final cancellation = ApiCancellation();
    setState(() {
      _busy = true;
      _error = null;
      _progress = 0;
      _cancellation = cancellation;
    });
    try {
      await _repository!.download(
        parseServerAddress(_server.text),
        version,
        cancellation: cancellation,
        onProgress: (received, total) {
          if (mounted) setState(() => _progress = received / total);
        },
      );
      await _readDownloaded();
    } on DownloadCancelled {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Загрузка отменена')));
      }
    } catch (exception) {
      if (mounted) {
        setState(
          () => _error = exception is ApiException
              ? exception.message
              : 'Не удалось сохранить материалы.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
          _cancellation = null;
        });
      }
    }
  }

  Future<void> _install(DownloadedContent entry) async {
    final content = ContentScope.read(context);
    if (content == null) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await content.install(entry);
      if (mounted) {
        setState(
          () => _notice =
              'Версия ${entry.manifest.version.code} установлена. Материалы доступны без сети.',
        );
      }
    } catch (exception) {
      if (mounted) {
        setState(
          () => _error = exception is ApiException
              ? exception.message
              : 'Не удалось установить пакет. Предыдущая версия сохранена.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _cancellation?.cancel();
    _repository?.dispose();
    _server.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Учебные материалы')),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _server,
                enabled: !_busy,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(labelText: 'Адрес сервера'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : _load,
                child: const Text('Проверить обновления'),
              ),
              if (_busy) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(value: _progress),
                if (_progress != null)
                  Text('Загружено: ${(_progress! * 100).round()}%'),
                if (_cancellation != null)
                  TextButton(
                    onPressed: _cancellation!.cancel,
                    child: const Text('Отменить загрузку'),
                  ),
              ],
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (_notice != null) Text(_notice!),
              if (ContentScope.maybeOf(context)?.catalog case final catalog?)
                ListTile(
                  leading: const Icon(Icons.offline_pin_outlined),
                  title: Text(
                    'Установлена: ${catalog.download.manifest.version.code}',
                  ),
                ),
              if (_versions.isEmpty && !_busy)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Проверьте доступные версии на сервере.'),
                ),
              for (final version in _versions)
                Card(
                  child: ListTile(
                    title: Text(version.code),
                    subtitle: Text(
                      'Слов: ${version.wordCount} · Уроков: ${version.lessonCount}\n'
                      'Размер: ${((version.packageBytes + version.mediaBytes) / 1024 / 1024).toStringAsFixed(1)} МБ',
                    ),
                    trailing: IconButton(
                      tooltip: 'Скачать',
                      icon: const Icon(Icons.download_outlined),
                      onPressed: _busy ? null : () => _download(version),
                    ),
                  ),
                ),
              if (_downloaded.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Скачанные пакеты',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (final entry in _downloaded)
                  ListTile(
                    leading: const Icon(Icons.download_done),
                    title: Text(entry.manifest.version.code),
                    trailing: TextButton(
                      onPressed: _busy ? null : () => _install(entry),
                      child: const Text('Установить'),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
