import '../models/habit.dart';
import 'habit_logic.dart';

class StatsPeriodData {
  const StatsPeriodData({
    required this.label,
    required this.fromDate,
    required this.toDate,
    required this.dueCount,
    required this.completionCount,
  });

  final String label;
  final DateTime fromDate;
  final DateTime toDate;
  final int dueCount;
  final int completionCount;

  double? get rate => dueCount == 0 ? null : completionCount / dueCount;
}

class StatsCalculator {
  const StatsCalculator({required this.habits, required this.completions});

  final List<Habit> habits;
  final Set<String> completions;

  StatsPeriodData calculateRange({
    required String label,
    required DateTime fromDate,
    required DateTime toDate,
  }) {
    final start = _dateOnly(fromDate);
    final end = _dateOnly(toDate);
    var dueCount = 0;
    var completionCount = 0;

    for (
      var date = start;
      !date.isAfter(end);
      date = date.add(const Duration(days: 1))
    ) {
      final dateKey = _dateKey(date);
      for (final habit in habits) {
        if (!isDueOn(habit, date)) {
          continue;
        }

        dueCount++;
        final id = habit.id;
        if (id != null && completions.contains('$id|$dateKey')) {
          completionCount++;
        }
      }
    }

    return StatsPeriodData(
      label: label,
      fromDate: start,
      toDate: end,
      dueCount: dueCount,
      completionCount: completionCount,
    );
  }

  double? completionRate({
    required DateTime fromDate,
    required DateTime toDate,
  }) => calculateRange(label: '', fromDate: fromDate, toDate: toDate).rate;

  List<StatsPeriodData> dailyData(DateTime today) {
    final end = _dateOnly(today);
    return List.generate(7, (index) {
      final date = end.subtract(Duration(days: 6 - index));
      return calculateRange(
        label: '${date.day}/${date.month}',
        fromDate: date,
        toDate: date,
      );
    });
  }

  List<StatsPeriodData> weeklyData(DateTime today) {
    final end = _dateOnly(today);
    final thisMonday = end.subtract(Duration(days: end.weekday - 1));
    return List.generate(8, (index) {
      final monday = thisMonday.subtract(Duration(days: 7 * (7 - index)));
      final sunday = monday.add(const Duration(days: 6));
      return calculateRange(
        label: '${monday.day}/${monday.month}',
        fromDate: monday,
        toDate: sunday.isAfter(end) ? end : sunday,
      );
    });
  }

  List<StatsPeriodData> monthlyData(DateTime today) {
    final end = _dateOnly(today);
    return List.generate(6, (index) {
      final monthStart = DateTime(end.year, end.month - (5 - index));
      final nextMonth = DateTime(monthStart.year, monthStart.month + 1);
      final monthEnd = nextMonth.subtract(const Duration(days: 1));
      return calculateRange(
        label: '${monthStart.month}/${monthStart.year}',
        fromDate: monthStart,
        toDate: monthEnd.isAfter(end) ? end : monthEnd,
      );
    });
  }
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
