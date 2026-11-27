import 'package:flutter/material.dart';

import 'study_activity_repository.dart';

class StudyCalendarScreen extends StatefulWidget {
  const StudyCalendarScreen({super.key, required this.repository});

  final StudyActivityRepository repository;

  @override
  State<StudyCalendarScreen> createState() => _StudyCalendarScreenState();
}

class _StudyCalendarScreenState extends State<StudyCalendarScreen>
    with WidgetsBindingObserver {
  static const _months = [
    'Январь',
    'Февраль',
    'Март',
    'Апрель',
    'Май',
    'Июнь',
    'Июль',
    'Август',
    'Сентябрь',
    'Октябрь',
    'Ноябрь',
    'Декабрь',
  ];
  late DateTime _month;
  late DateTime _selected;
  late Stream<List<StudyDay>> _days;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _selected = DateTime(now.year, now.month, now.day);
    _days = widget.repository.watchMonth(_month);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _reload();
  }

  void _reload() =>
      setState(() => _days = widget.repository.watchMonth(_month));

  void _changeMonth(int change) {
    setState(() {
      _month = DateTime(_month.year, _month.month + change);
      _selected = _month;
      _days = widget.repository.watchMonth(_month);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final today = DateTime.now();
    final currentMonth = DateTime(today.year, today.month);
    return Scaffold(
      appBar: AppBar(title: const Text('Календарь занятий')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: StreamBuilder<List<StudyDay>>(
              stream: _days,
              builder: (context, snapshot) {
                final days = {
                  for (final day in snapshot.data ?? <StudyDay>[])
                    day.date.day: day,
                };
                final selected =
                    days[_selected.day] ?? StudyDay(date: _selected);
                final offset = _month.weekday - 1;
                final count = DateTime(_month.year, _month.month + 1, 0).day;
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Предыдущий месяц',
                          onPressed: _month.year > 1900
                              ? () => _changeMonth(-1)
                              : null,
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Expanded(
                          child: Text(
                            '${_months[_month.month - 1]} ${_month.year}',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Следующий месяц',
                          onPressed: _month.isBefore(currentMonth)
                              ? () => _changeMonth(1)
                              : null,
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const LinearProgressIndicator(
                        semanticsLabel: 'Загрузка календаря',
                      )
                    else if (snapshot.hasError) ...[
                      const Text('Не удалось загрузить занятия'),
                      TextButton(
                        onPressed: _reload,
                        child: const Text('Повторить загрузку'),
                      ),
                    ] else if (!snapshot.hasData)
                      const LinearProgressIndicator(
                        semanticsLabel: 'Загрузка календаря',
                      )
                    else ...[
                      Text(
                        'Дней занятий в месяце: ${days.values.where((day) => day.hasActivity).length}',
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          for (final day in [
                            'Пн',
                            'Вт',
                            'Ср',
                            'Чт',
                            'Пт',
                            'Сб',
                            'Вс',
                          ])
                            Expanded(child: Center(child: Text(day))),
                        ],
                      ),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              childAspectRatio: .85,
                            ),
                        itemCount: ((offset + count + 6) ~/ 7) * 7,
                        itemBuilder: (context, index) {
                          final number = index - offset + 1;
                          if (number < 1 || number > count) {
                            return const SizedBox();
                          }
                          final date = DateTime(
                            _month.year,
                            _month.month,
                            number,
                          );
                          final activity = days[number];
                          final isToday =
                              date.year == today.year &&
                              date.month == today.month &&
                              date.day == today.day;
                          return Semantics(
                            label:
                                '$number.${_month.month}.${_month.year}, заданий: ${activity?.exercises ?? 0}, повторений: ${activity?.reviews ?? 0}, диагностик: ${activity?.diagnostics ?? 0}',
                            selected: number == _selected.day,
                            child: InkWell(
                              onTap: () => setState(() => _selected = date),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                margin: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: number == _selected.day
                                      ? colors.secondaryContainer
                                      : null,
                                  borderRadius: BorderRadius.circular(12),
                                  border: isToday
                                      ? Border.all(color: colors.primary)
                                      : null,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('$number'),
                                    const SizedBox(height: 3),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if ((activity?.exercises ?? 0) > 0)
                                          _ActivityDot(color: colors.primary),
                                        if ((activity?.reviews ?? 0) > 0)
                                          _ActivityDot(color: colors.tertiary),
                                        if ((activity?.diagnostics ?? 0) > 0)
                                          _ActivityDot(color: colors.secondary),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      Wrap(
                        spacing: 16,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ActivityDot(color: colors.secondary),
                              const Text('Диагностика'),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ActivityDot(color: colors.primary),
                              const Text('Задания'),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ActivityDot(color: colors.tertiary),
                              const Text('SRS'),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_selected.day}.${_selected.month}.${_selected.year}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text('Попыток заданий: ${selected.exercises}'),
                              Text('Повторений слов: ${selected.reviews}'),
                              Text('Диагностик: ${selected.diagnostics}'),
                              if (!selected.hasActivity)
                                const Text(
                                  'Сохранённых занятий за этот день нет',
                                ),
                            ],
                          ),
                        ),
                      ),
                      const Text(
                        'Календарь учитывает сохранённые ответы на задания, повторения SRS и завершённые диагностики. Даты показаны по времени устройства.',
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityDot extends StatelessWidget {
  const _ActivityDot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 6,
    height: 6,
    margin: const EdgeInsets.symmetric(horizontal: 2),
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
