import 'package:flutter/widgets.dart';

import 'srs_repository.dart';

class SrsScope extends InheritedWidget {
  const SrsScope({super.key, required this.repository, required super.child});

  final SrsRepository repository;

  static SrsRepository of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SrsScope>();
    if (scope == null) {
      throw StateError('SrsScope отсутствует в дереве приложения');
    }
    return scope.repository;
  }

  @override
  bool updateShouldNotify(SrsScope oldWidget) =>
      repository != oldWidget.repository;
}
