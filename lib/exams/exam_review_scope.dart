import 'package:flutter/widgets.dart';

import 'exam_review_repository.dart';

class ExamReviewScope extends InheritedWidget {
  const ExamReviewScope({
    super.key,
    required this.repository,
    required super.child,
  });
  final ExamReviewRepository repository;

  static ExamReviewRepository? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ExamReviewScope>()?.repository;

  @override
  bool updateShouldNotify(ExamReviewScope oldWidget) =>
      oldWidget.repository != repository;
}
