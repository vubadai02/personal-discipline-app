import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../utils/habit_logic.dart';
import '../widgets/habit_tile.dart';
import 'habit_form_screen.dart';

class HabitListScreen extends StatelessWidget {
  const HabitListScreen({super.key});

  static const _weekdayNames = {
    1: 'Thứ 2',
    2: 'Thứ 3',
    3: 'Thứ 4',
    4: 'Thứ 5',
    5: 'Thứ 6',
    6: 'Thứ 7',
    7: 'Chủ nhật',
  };

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '${_weekdayNames[date.weekday]} · $day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thói quen hôm nay')),
      body: Consumer<HabitProvider>(
        builder: (context, provider, _) {
          final now = DateTime.now();
          final dueHabits = provider.habits
              .where((habit) => isDueOn(habit, now))
              .toList();
          final notDueHabits = provider.habits
              .where((habit) => !isDueOn(habit, now))
              .toList();
          final completedDueCount = dueHabits
              .where(
                (habit) =>
                    habit.id != null &&
                    provider.completedTodayIds.contains(habit.id),
              )
              .length;
          final dueCount = dueHabits.length;
          final progress = dueCount == 0 ? 0.0 : completedDueCount / dueCount;
          final percentage = (progress * 100).round();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              _TodayProgressHeader(
                dateLabel: _formatDate(now),
                completedCount: completedDueCount,
                dueCount: dueCount,
                progress: progress,
                percentage: percentage,
              ),
              const SizedBox(height: 24),
              if (provider.habits.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40, horizontal: 16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 56,
                        color: Color(0xFF71807D),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Chưa có thói quen nào. Bấm + để thêm thói quen đầu tiên.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else ...[
                _SectionHeading(title: 'Đến hạn hôm nay'),
                const SizedBox(height: 8),
                for (final habit in dueHabits) ...[
                  _buildHabitTile(context, provider, habit, now, true),
                  const SizedBox(height: 10),
                ],
                if (notDueHabits.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _SectionHeading(title: 'Không đến hạn hôm nay'),
                  const SizedBox(height: 8),
                  for (final habit in notDueHabits) ...[
                    _buildHabitTile(context, provider, habit, now, false),
                    const SizedBox(height: 10),
                  ],
                ],
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => const HabitFormScreen(),
            ),
          );
        },
        tooltip: 'Thêm thói quen',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildHabitTile(
    BuildContext context,
    HabitProvider provider,
    Habit habit,
    DateTime now,
    bool isDueToday,
  ) {
    final isCompletedToday =
        habit.id != null && provider.completedTodayIds.contains(habit.id);
    return HabitTile(
      habit: habit,
      isDueToday: isDueToday,
      isCompletedToday: isCompletedToday,
      reminderStatus: reminderStatusAt(
        habit,
        now,
        isCompletedToday: isCompletedToday,
      ),
      onToggleCompletion: () {
        provider.toggleCompletionToday(habit);
      },
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => HabitFormScreen(habit: habit),
          ),
        );
      },
    );
  }
}

class _TodayProgressHeader extends StatelessWidget {
  const _TodayProgressHeader({
    required this.dateLabel,
    required this.completedCount,
    required this.dueCount,
    required this.progress,
    required this.percentage,
  });

  final String dateLabel;
  final int completedCount;
  final int dueCount;
  final double progress;
  final int percentage;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF0F766E), Color(0xFF14B8A6)],
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dateLabel,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          const SizedBox(height: 12),
          const Text(
            'Tiến độ hôm nay',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Đã xong $completedCount/$dueCount thói quen đến hạn · $percentage%',
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
