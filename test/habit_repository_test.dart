import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ud_kiluat/data/habit_repository.dart';
import 'package:ud_kiluat/models/habit.dart';

void main() {
  late HabitRepository repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = HabitRepository();
  });

  Habit createHabit({
    String name = 'Đọc sách',
    List<int>? weekdays,
    String frequencyType = 'daily',
  }) {
    return Habit(
      name: name,
      frequencyType: frequencyType,
      weekdays: weekdays,
      createdDate: '2026-11-04',
    );
  }

  test('inserts a habit and reads its data including weekdays', () async {
    final inserted = await repository.insertHabit(
      createHabit(frequencyType: 'weekly', weekdays: [1, 3, 5]),
    );

    expect(inserted.id, 1);
    final habits = await repository.getAllHabits();
    expect(habits, hasLength(1));
    expect(habits.single.id, 1);
    expect(habits.single.name, 'Đọc sách');
    expect(habits.single.frequencyType, 'weekly');
    expect(habits.single.weekdays, [1, 3, 5]);
    expect(habits.single.createdDate, '2026-11-04');
  });

  test(
    'preserves habit color and icon and reads legacy data with defaults',
    () async {
      const colorValue = 0xFFE11D48;
      const iconCodePoint = 0xE3C9;
      await repository.insertHabit(
        Habit(
          name: 'Đọc sách',
          createdDate: '2026-11-04',
          colorValue: colorValue,
          iconCodePoint: iconCodePoint,
        ),
      );

      var habit = (await repository.getAllHabits()).single;
      expect(habit.colorValue, colorValue);
      expect(habit.iconCodePoint, iconCodePoint);

      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        'habits',
        jsonEncode([
          {'id': 2, 'name': 'Thói quen cũ', 'createdDate': '2026-11-04'},
        ]),
      );
      habit = (await repository.getAllHabits()).single;
      expect(habit.colorValue, 0xFF0F766E);
      expect(habit.iconCodePoint, 0xe646);
    },
  );

  test('updates a habit name', () async {
    final inserted = await repository.insertHabit(createHabit());

    await repository.updateHabit(
      Habit(
        id: inserted.id,
        name: 'Đọc sách mỗi ngày',
        createdDate: inserted.createdDate,
      ),
    );

    expect((await repository.getAllHabits()).single.name, 'Đọc sách mỗi ngày');
  });

  test('deletes a habit and its completion keys', () async {
    final habit = await repository.insertHabit(createHabit());
    await repository.setCompletion(habit.id!, '2026-11-04', true);
    await repository.setCompletion(2, '2026-11-04', true);

    await repository.deleteHabit(habit.id!);

    expect(await repository.getAllHabits(), isEmpty);
    expect(await repository.getCompletions(), {'2|2026-11-04'});
  });

  test('setting the same completion twice does not add a duplicate', () async {
    await repository.setCompletion(1, '2026-11-04', true);
    await repository.setCompletion(1, '2026-11-04', true);

    expect(await repository.getCompletions(), {'1|2026-11-04'});
  });

  test('returns only completions in the inclusive date range', () async {
    await repository.setCompletion(1, '2026-11-01', true);
    await repository.setCompletion(1, '2026-11-04', true);
    await repository.setCompletion(2, '2026-11-06', true);

    expect(await repository.getCompletionsInRange('2026-11-02', '2026-11-05'), {
      '1|2026-11-04',
    });
  });
}
