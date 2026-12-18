import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

class StudyStorageScope extends InheritedWidget {
  const StudyStorageScope({
    super.key,
    required this.storageKey,
    required super.child,
  });

  final String storageKey;

  static StudyStorageScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StudyStorageScope>();

  Future<Directory> directory() async {
    final root = await getApplicationSupportDirectory();
    if (storageKey == 'hanyu') return root;
    return Directory('${root.path}/accounts/$storageKey');
  }

  @override
  bool updateShouldNotify(StudyStorageScope oldWidget) =>
      oldWidget.storageKey != storageKey;
}
