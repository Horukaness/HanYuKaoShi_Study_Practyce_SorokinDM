import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BkrsLink extends StatelessWidget {
  const BkrsLink({super.key, required this.word});

  final String word;
  static const _channel = MethodChannel('hanyu/bkrs');

  static Uri wordUri(String word) =>
      Uri.https('bkrs.info', '/slovo.php', {'ch': word});

  Future<void> _open(BuildContext context) async {
    try {
      await _channel.invokeMethod<void>('open', wordUri(word).toString());
    } on PlatformException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть БКРС в браузере.')),
      );
    } on MissingPluginException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Открытие БКРС доступно на Android.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () => _open(context),
    icon: const Icon(Icons.open_in_new),
    label: const Text('Открыть слово в БКРС'),
  );
}
