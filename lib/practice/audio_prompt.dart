import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../content/content_scope.dart';

abstract interface class StudyAudio {
  Stream<void> get completions;
  Future<void> play(String asset);
  Future<void> stop();
  Future<void> dispose();
}

class AssetStudyAudio implements StudyAudio {
  final _player = AudioPlayer();
  @override
  Stream<void> get completions => _player.onPlayerComplete;
  @override
  Future<void> play(String asset) async {
    await _player.stop();
    await _player.play(
      Uri.tryParse(asset)?.scheme == 'file'
          ? DeviceFileSource(File.fromUri(Uri.parse(asset)).path)
          : AssetSource(asset),
    );
  }

  @override
  Future<void> stop() => _player.stop();
  @override
  Future<void> dispose() => _player.dispose();
}

class AudioPrompt extends StatefulWidget {
  const AudioPrompt({
    super.key,
    required this.asset,
    required this.onHeard,
    this.audioFactory,
    this.playLabel = 'Прослушать запись',
  });

  final String playLabel;
  final String asset;
  final VoidCallback onHeard;
  final StudyAudio Function()? audioFactory;

  @override
  State<AudioPrompt> createState() => _AudioPromptState();
}

class _AudioPromptState extends State<AudioPrompt> with WidgetsBindingObserver {
  late final _audio = (widget.audioFactory ?? AssetStudyAudio.new)();
  StreamSubscription<void>? _completion;
  bool _playing = false;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _completion = _audio.completions.listen(
      (_) {
        if (!mounted || !_playing) return;
        setState(() {
          _playing = false;
          _loading = false;
        });
        widget.onHeard();
      },
      onError: (Object _) {
        if (mounted) {
          setState(() {
            _failed = true;
            _playing = false;
            _loading = false;
          });
        }
      },
    );
  }

  Future<void> _play() async {
    if (_playing || _loading) return;
    setState(() {
      _playing = true;
      _loading = true;
      _failed = false;
    });
    try {
      await ContentScope.read(context)?.verifyFiles([widget.asset]);
      if (!mounted) return;
      await _audio.play(widget.asset);
      if (mounted) setState(() => _loading = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _playing = false;
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  Future<void> _stop() async {
    if (mounted) {
      setState(() {
        _playing = false;
        _loading = false;
      });
    }
    try {
      await _audio.stop();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(_stop());
  }

  Future<void> _release() async {
    try {
      await _completion?.cancel();
      await _audio.dispose();
    } catch (_) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_release());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FilledButton.icon(
        onPressed: _loading
            ? null
            : _playing
            ? _stop
            : _play,
        icon: Icon(_playing ? Icons.stop : Icons.volume_up_outlined),
        label: Text(
          _playing
              ? 'Остановить запись'
              : _failed
              ? 'Повторить воспроизведение'
              : widget.playLabel,
        ),
      ),
      if (_loading)
        const LinearProgressIndicator(semanticsLabel: 'Загрузка аудио'),
      if (_failed)
        const Text('Не удалось воспроизвести запись. Повторите попытку.'),
    ],
  );
}
