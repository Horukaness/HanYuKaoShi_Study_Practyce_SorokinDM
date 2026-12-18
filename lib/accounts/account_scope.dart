import 'package:flutter/widgets.dart';

import 'account_repository.dart';

class AccountScope extends InheritedNotifier<AccountRepository> {
  const AccountScope({
    super.key,
    required AccountRepository repository,
    required super.child,
  }) : super(notifier: repository);

  static AccountRepository of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AccountScope>()!.notifier!;
}
