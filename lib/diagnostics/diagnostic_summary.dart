import '../content/learning_text.dart';

import 'package:flutter/material.dart';

import '../practice/audio_prompt.dart';
import '../lessons/exercise_result_format.dart';
import 'diagnostic_attempt.dart';
import 'diagnostic_question.dart';

class DiagnosticSummary extends StatelessWidget {
  const DiagnosticSummary({super.key, required this.attempt});
  final DiagnosticAttempt attempt;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Рекомендуемый старт: HSK ${attempt.recommendedLevel}',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      Text('Верных ответов: ${attempt.correct} из ${attempt.responses.length}'),
      Text(formatAttemptDate(attempt.completedAt)),
      const SizedBox(height: 12),
      Text(attempt.recommendation),
      const SizedBox(height: 12),
      const Text(
        'Это учебная рекомендация по небольшой подборке вопросов. Она не является официальным результатом HSK.',
      ),
      const SizedBox(height: 12),
      for (final score in attempt.scores)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HSK ${score.level}: ${score.correct} из ${score.responses.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                LinearProgressIndicator(
                  value: score.correct / score.responses.length,
                  semanticsLabel: 'Доля верных ответов HSK ${score.level}',
                ),
                for (final skill in DiagnosticSkill.values)
                  Text('${skill.label}: ${score.correctFor(skill)} из 2'),
              ],
            ),
          ),
        ),
      ExpansionTile(
        title: const Text('Как выбран уровень'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              attempt.rubricVersion == diagnosticRubricVersion
                  ? diagnosticRuleDescription
                  : 'Рекомендация сохранена по правилам версии ${attempt.rubricVersion}.',
            ),
          ),
        ],
      ),
      ExpansionTile(
        title: const Text('Разбор ответов'),
        children: [
          for (var index = 0; index < attempt.responses.length; index++)
            _DiagnosticAnswerTile(
              index: index + 1,
              response: attempt.responses[index],
            ),
        ],
      ),
    ],
  );
}

class _DiagnosticAnswerTile extends StatelessWidget {
  const _DiagnosticAnswerTile({required this.index, required this.response});
  final int index;
  final DiagnosticResponse response;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$index. HSK ${response.question.level} · ${response.question.skill.label}',
          ),
          Text(response.question.prompt),
          Text('Ваш ответ: ${response.selectedAnswer}'),
          Text(
            'Правильный ответ: ${response.question.options[response.question.correctIndex]}',
          ),
          Text(response.isCorrect ? 'Верно' : 'Неверно'),
          Text(learningText(response.question.explanation)),
          if (response.question.audioAsset case final asset?)
            AudioPrompt(asset: asset, onHeard: () {}),
        ],
      ),
    ),
  );
}
