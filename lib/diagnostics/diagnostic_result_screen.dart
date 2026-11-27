import 'package:flutter/material.dart';

import 'diagnostic_attempt.dart';
import 'diagnostic_summary.dart';

class DiagnosticResultScreen extends StatelessWidget {
  const DiagnosticResultScreen({
    super.key,
    required this.attempt,
    required this.onOpenLessons,
  });
  final DiagnosticAttempt attempt;
  final ValueChanged<int> onOpenLessons;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Результат диагностики')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DiagnosticSummary(attempt: attempt),
              FilledButton(
                onPressed: () => onOpenLessons(attempt.recommendedLevel),
                child: Text('Открыть уроки HSK ${attempt.recommendedLevel}'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
