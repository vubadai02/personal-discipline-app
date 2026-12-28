import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    required this.habit,
    required this.isCompletedToday,
    required this.isDueToday,
    required this.reminderStatus,
    required this.onToggleCompletion,
    this.onTap,
    super.key,
  });

  final Habit habit;
  final bool isCompletedToday;
  final bool isDueToday;
  final String reminderStatus;
  final VoidCallback onToggleCompletion;
  final VoidCallback? onTap;

  static const _weekdayNames = {
    1: 'Thứ 2',
    2: 'Thứ 3',
    3: 'Thứ 4',
    4: 'Thứ 5',
    5: 'Thứ 6',
    6: 'Thứ 7',
    7: 'Chủ nhật',
  };
  static const _habitIcons = [
    Icons.task_alt,
    Icons.menu_book,
    Icons.fitness_center,
    Icons.directions_run,
    Icons.code,
    Icons.music_note,
    Icons.water_drop,
    Icons.bedtime,
    Icons.school,
    Icons.work_outline,
    Icons.restaurant,
    Icons.self_improvement,
  ];
  static const _teal = Color(0xFF0F766E);
  static const _mutedText = Color(0xFF71807D);

  String get _frequencySummary {
    if (habit.frequencyType == 'daily') {
      return 'Hằng ngày';
    }

    final weekdays = [...?habit.weekdays]..sort();
    return weekdays
        .map((weekday) => _weekdayNames[weekday])
        .whereType<String>()
        .join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final isReminderDue = reminderStatus == 'due';
    final habitIcon = _habitIcons.firstWhere(
      (icon) => icon.codePoint == habit.iconCodePoint,
      orElse: () => Icons.task_alt,
    );
    return Opacity(
      opacity: isDueToday ? 1 : 0.55,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: isReminderDue
                  ? Border.all(color: Theme.of(context).colorScheme.error)
                  : null,
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.05),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Color(habit.colorValue).withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    habitIcon,
                    color: Color(habit.colorValue),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: const TextStyle(
                          color: Color(0xFF172321),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (habit.description case final description?) ...[
                        const SizedBox(height: 4),
                        Text(description),
                      ],
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: _mutedText,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              _frequencySummary,
                              style: const TextStyle(
                                color: _mutedText,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (habit.reminderTime case final reminderTime?) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6F4F1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.notifications_none,
                                size: 13,
                                color: _teal,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Nhắc lúc $reminderTime',
                                style: const TextStyle(
                                  color: _teal,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (isReminderDue) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Đã tới giờ nhắc',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      if (!isDueToday) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Không đến hạn hôm nay',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: _mutedText),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Semantics(
                  button: true,
                  checked: isCompletedToday,
                  enabled: isDueToday,
                  label: 'Đánh dấu hoàn thành ${habit.name}',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: isDueToday ? onToggleCompletion : null,
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: Center(
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: isCompletedToday
                                ? Color(habit.colorValue)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: isCompletedToday
                                ? null
                                : Border.all(
                                    color: const Color(0xFFB7C2C0),
                                    width: 1.5,
                                  ),
                          ),
                          child: isCompletedToday
                              ? const Icon(
                                  Icons.check,
                                  size: 19,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
