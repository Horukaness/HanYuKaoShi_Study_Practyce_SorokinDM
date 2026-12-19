import 'package:flutter/material.dart';

import '../accounts/api_client.dart';

class ContentFilesView extends StatefulWidget {
  const ContentFilesView({
    super.key,
    required this.identity,
    required this.verify,
    required this.child,
  });
  final Object identity;
  final Future<void> Function() verify;
  final Widget child;

  @override
  State<ContentFilesView> createState() => _ContentFilesViewState();
}

class _ContentFilesViewState extends State<ContentFilesView> {
  late Future<void> _verification = widget.verify();

  @override
  void didUpdateWidget(ContentFilesView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.identity != widget.identity) {
      _verification = widget.verify();
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _verification,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  snapshot.error is ApiException
                      ? (snapshot.error! as ApiException).message
                      : 'Не удалось открыть учебный файл. Загрузите материалы повторно.',
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _verification = widget.verify();
                  }),
                  child: const Text('Повторить'),
                ),
              ],
            ),
          ),
        );
      }
      return widget.child;
    },
  );
}
