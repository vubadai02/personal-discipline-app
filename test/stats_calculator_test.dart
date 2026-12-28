import 'package:flutter_test/flutter_test.dart';
import 'package:ud_kiluat/models/habit.dart';
import 'package:ud_kiluat/utils/stats_calculator.dart';

void main() {
  test('daily habits count each day and calculate the aggregate rate', () {
    const habit = Habit(id: 1, name: 'Daily', createdDate: '2026-11-02');
    const calculator = StatsCalculator(
      habits: [habit],
      completions: {'1|2026-11-02', '1|2026-11-04'},
    );

    final result = calculator.calculateRange(
      label: 'three days',
      fromDate: DateTime(2026, 11, 2),
      toDate: DateTime(2026, 11, 4),
    );

    expect(result.dueCount, 3);
    expect(result.completionCount, 2);
    expect(result.rate, closeTo(2 / 3, 0.0001));
  });

  test('weekly habits count only selected weekdays', () {
    const habit = Habit(
      id: 2,
      name: 'Weekdays',
      frequencyType: 'weekly',
      weekdays: [1, 3, 5],
      createdDate: '2026-11-02',
    );
    const calculator = StatsCalculator(
      habits: [habit],
      completions: {'2|2026-11-04', '2|2026-11-06'},
    );

    final result = calculator.calculateRange(
      label: 'week',
      fromDate: DateTime(2026, 11, 2),
      toDate: DateTime(2026, 11, 6),
    );

    expect(result.dueCount, 3);
    expect(result.completionCount, 2);
    expect(result.rate, closeTo(2 / 3, 0.0001));
  });

  test('a week spanning two months includes both sides of the boundary', () {
    const habit = Habit(
      id: 3,
      name: 'Cross-month',
      frequencyType: 'weekly',
      weekdays: [2, 4, 7],
      createdDate: '2026-10-26',
    );
    const calculator = StatsCalculator(
      habits: [habit],
      completions: {'3|2026-10-27', '3|2026-11-01'},
    );

    final result = calculator.calculateRange(
      label: 'week',
      fromDate: DateTime(2026, 10, 26),
      toDate: DateTime(2026, 11, 1),
    );

    expect(result.dueCount, 3);
    expect(result.completionCount, 2);
  });

  test('daily habits do not count dates before their creation date', () {
    const habit = Habit(
      id: 4,
      name: 'Created mid-period',
      createdDate: '2026-11-03',
    );
    const calculator = StatsCalculator(
      habits: [habit],
      completions: {'4|2026-11-02', '4|2026-11-04', '4|2026-11-06'},
    );

    final result = calculator.calculateRange(
      label: 'six days',
      fromDate: DateTime(2026, 11, 1),
      toDate: DateTime(2026, 11, 6),
    );

    expect(result.dueCount, 4);
    expect(result.completionCount, 2);
    expect(result.rate, 0.5);
  });

  test('returns null when there are no due occurrences', () {
    const habit = Habit(
      id: 5,
      name: 'Sunday only',
      frequencyType: 'weekly',
      weekdays: [7],
      createdDate: '2026-11-02',
    );
    const calculator = StatsCalculator(habits: [habit], completions: {});

    final result = calculator.calculateRange(
      label: 'weekdays',
      fromDate: DateTime(2026, 11, 2),
      toDate: DateTime(2026, 11, 6),
    );

    expect(result.dueCount, 0);
    expect(result.rate, isNull);
  });

  test('current month data excludes days that have not arrived', () {
    const habit = Habit(id: 6, name: 'Daily', createdDate: '2026-11-01');
    const calculator = StatsCalculator(
      habits: [habit],
      completions: {'6|2026-11-05', '6|2026-11-30'},
    );

    final currentMonth = calculator.monthlyData(DateTime(2026, 11, 5)).last;

    expect(currentMonth.dueCount, 5);
    expect(currentMonth.completionCount, 1);
    expect(currentMonth.rate, 0.2);
    expect(currentMonth.toDate, DateTime(2026, 11, 5));
  });

  test('weekly chart periods start on Monday and include the current week', () {
    const calculator = StatsCalculator(habits: [], completions: {});

    final weeks = calculator.weeklyData(DateTime(2026, 11, 5));

    expect(weeks, hasLength(8));
    expect(weeks.first.fromDate, DateTime(2026, 9, 14));
    expect(weeks.last.fromDate, DateTime(2026, 11, 2));
    expect(weeks.last.toDate, DateTime(2026, 11, 5));
  });
}
