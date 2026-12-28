import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ud_kiluat/data/habit_repository.dart';
import 'package:ud_kiluat/models/habit.dart';
import 'package:ud_kiluat/providers/habit_provider.dart';
import 'package:ud_kiluat/utils/habit_logic.dart';

void main() {
  final thursday = DateTime(2026, 11, 5);

  test('daily habits are not due before their creation date', () {
    const habit = Habit(name: 'Daily', createdDate: '2026-11-06');

    expect(isDueOn(habit, thursday), isFalse);
    expect(isDueOn(habit, DateTime(2026, 11, 6)), isTrue);
  });

  test('daily habits are due on and after their creation date', () {
    const habit = Habit(name: 'Daily', createdDate: '2026-11-05');

    expect(isDueOn(habit, thursday), isTrue);
  });

  test('weekly habits are due only on selected weekdays', () {
    const habit = Habit(
      name: 'Weekly',
      frequencyType: 'weekly',
      weekdays: [1, 3, 5],
      createdDate: '2026-11-01',
    );

    expect(isDueOn(habit, thursday), isFalse);
    expect(isDueOn(habit, DateTime(2026, 11, 6)), isTrue);
  });

  test('weekly habits are not due before their creation date', () {
    const habit = Habit(
      name: 'Weekly',
      frequencyType: 'weekly',
      weekdays: [4],
      createdDate: '2026-11-06',
    );

    expect(isDueOn(habit, thursday), isFalse);
  });

  test('reminder status is none when no reminder is set', () {
    const habit = Habit(name: 'Daily', createdDate: '2026-11-01');

    expect(
      reminderStatusAt(
        habit,
        DateTime(2026, 11, 5, 10, 30),
        isCompletedToday: false,
      ),
      'none',
    );
  });

  test('reminder status is upcoming before the reminder minute', () {
    const habit = Habit(
      name: 'Daily',
      reminderTime: '12:30',
      createdDate: '2026-11-01',
    );

    expect(
      reminderStatusAt(
        habit,
        DateTime(2026, 11, 5, 12, 29),
        isCompletedToday: false,
      ),
      'upcoming',
    );
  });

  test('reminder status is due at and after the reminder minute', () {
    const habit = Habit(
      name: 'Daily',
      reminderTime: '12:30',
      createdDate: '2026-11-01',
    );

    expect(
      reminderStatusAt(
        habit,
        DateTime(2026, 11, 5, 12, 30),
        isCompletedToday: false,
      ),
      'due',
    );
    expect(
      reminderStatusAt(
        habit,
        DateTime(2026, 11, 5, 12, 31),
        isCompletedToday: false,
      ),
      'due',
    );
  });

  test('completed habit reminder status is done', () {
    const habit = Habit(
      name: 'Daily',
      reminderTime: '08:00',
      createdDate: '2026-11-01',
    );

    expect(
      reminderStatusAt(
        habit,
        DateTime(2026, 11, 5, 12),
        isCompletedToday: true,
      ),
      'done',
    );
  });

  test('weekly reminder is none on a day when the habit is not due', () {
    const habit = Habit(
      name: 'Weekly',
      frequencyType: 'weekly',
      weekdays: [1],
      reminderTime: '08:00',
      createdDate: '2026-11-01',
    );

    expect(
      reminderStatusAt(
        habit,
        DateTime(2026, 11, 5, 12),
        isCompletedToday: false,
      ),
      'none',
    );
  });

  test('toggleCompletionToday adds then removes today completion', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = HabitRepository();
    final habit = await repository.insertHabit(
      Habit(name: 'Daily', createdDate: _todayDate()),
    );
    final provider = HabitProvider(repository: repository);
    await provider.load();

    await provider.toggleCompletionToday(habit);
    expect(provider.completedTodayIds, {habit.id});
    expect(await repository.getCompletions(), {'${habit.id}|${_todayDate()}'});

    await provider.toggleCompletionToday(habit);
    expect(provider.completedTodayIds, isEmpty);
    expect(await repository.getCompletions(), isEmpty);
    provider.dispose();
  });
}

String _todayDate() {
  final now = DateTime.now();
  return '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';
}
