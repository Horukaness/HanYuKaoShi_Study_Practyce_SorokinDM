import 'package:flutter/widgets.dart';

import 'reading_review_repository.dart';

class ReadingReviewScope extends InheritedWidget {
  const ReadingReviewScope({
    super.key,
    required this.repository,
    required super.child,
  });
  final ReadingReviewRepository repository;

  static ReadingReviewRepository? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ReadingReviewScope>()
      ?.repository;

  @override
  bool updateShouldNotify(ReadingReviewScope oldWidget) =>
      oldWidget.repository != repository;
}
