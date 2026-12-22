import 'package:flutter/material.dart';

import 'dart:io';

import 'exam_paper.dart';
import '../content/content_scope.dart';
import '../content/content_files_view.dart';

class ExamImage extends StatelessWidget {
  const ExamImage({super.key, required this.path, required this.label});
  final String path;
  final String label;

  @override
  Widget build(BuildContext context) {
    final image = Image(
      image: Uri.tryParse(path)?.scheme == 'file'
          ? FileImage(File.fromUri(Uri.parse(path)))
          : AssetImage(path) as ImageProvider,
      height: 150,
      fit: BoxFit.contain,
      semanticLabel: label,
      errorBuilder: (_, _, _) => const Padding(
        padding: EdgeInsets.all(12),
        child: Text('Не удалось открыть изображение'),
      ),
    );
    final content = ContentScope.read(context);
    if (Uri.tryParse(path)?.scheme != 'file' || content == null) return image;
    return ContentFilesView(
      identity: path,
      verify: () => content.verifyFiles([path]),
      child: image,
    );
  }
}

class ExamQuestionView extends StatelessWidget {
  const ExamQuestionView({
    super.key,
    required this.question,
    this.selected,
    this.onSelected,
    this.written,
    this.onWritten,
    this.enabled = true,
  });
  final ExamQuestion question;
  final int? selected;
  final ValueChanged<int>? onSelected;
  final bool enabled;
  final String? written;
  final ValueChanged<String>? onWritten;
  Future<void> _write(BuildContext context) async {
    var value = written ?? '';
    final answer = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(question.prompt),
        content: TextFormField(
          initialValue: value,
          autofocus: true,
          maxLength: 80,
          onChanged: (s) => value = s,
          decoration: const InputDecoration(labelText: 'Ответ на китайском'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, value),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    if (answer == null || !context.mounted) return;
    if (onWritten != null) {
      onWritten!(answer);
    } else if (answer.trim().isNotEmpty) {
      onSelected?.call(question.gradeWriting(answer));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        question.instruction,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      if (question.prompt.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            question.prompt,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      // Saved attempts may still include an option image in the prompt.
      if (question.image != null &&
          !question.options.any((option) => option.image == question.image))
        ExamImage(path: question.image!, label: 'Изображение задания'),
      if (question.section == ExamSection.writing)
        OutlinedButton(
          onPressed: enabled && (onWritten != null || onSelected != null)
              ? () => _write(context)
              : null,
          child: Text(
            written ??
                (selected == null
                    ? (enabled ? 'Ввести ответ' : 'Нет ответа')
                    : 'Ответ введён'),
            style: const TextStyle(fontSize: 20),
          ),
        )
      else
        for (var i = 0; i < question.options.length; i++)
          Card(
            child: InkWell(
              onTap: enabled && onSelected != null
                  ? () => onSelected!(i)
                  : null,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          selected == i
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(question.options[i].text)),
                      ],
                    ),
                    if (question.options[i].image != null)
                      ExamImage(
                        path: question.options[i].image!,
                        label: 'Изображение варианта ${i + 1}',
                      ),
                  ],
                ),
              ),
            ),
          ),
    ],
  );
}
