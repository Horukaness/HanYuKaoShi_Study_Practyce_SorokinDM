import 'package:flutter/widgets.dart';

import 'installed_content_repository.dart';

class ContentScope extends InheritedNotifier<InstalledContentRepository> {
  const ContentScope({
    super.key,
    required InstalledContentRepository repository,
    required super.child,
  }) : super(notifier: repository);
  static InstalledContentRepository? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ContentScope>()?.notifier;
  static InstalledContentRepository? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ContentScope>()?.notifier;
}
