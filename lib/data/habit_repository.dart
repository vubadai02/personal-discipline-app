import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';

class HabitRepository {
  static const _habitsKey = 'habits';
  static const _completionsKey = 'completions';

  Future<List<Habit>> getAllHabits() async {
    final preferences = await SharedPreferences.getInstance();
    final encodedHabits = preferences.getString(_habitsKey);
    if (encodedHabits == null) {
      return [];
    }

    final decodedHabits = jsonDecode(encodedHabits) as List<dynamic>;
    return decodedHabits
        .map((habit) => Habit.fromJson(habit as Map<String, dynamic>))
        .toList();
  }

  Future<Habit> insertHabit(Habit habit) async {
    final habits = await getAllHabits();
    final nextId =
        habits.fold<int>(
          0,
          (maxId, item) =>
              item.id != null && item.id! > maxId ? item.id! : maxId,
        ) +
        1;
    final insertedHabit = Habit(
      id: nextId,
      name: habit.name,
      description: habit.description,
      frequencyType: habit.frequencyType,
      weekdays: habit.weekdays,
      reminderTime: habit.reminderTime,
      createdDate: habit.createdDate,
      colorValue: habit.colorValue,
      iconCodePoint: habit.iconCodePoint,
    );
    habits.add(insertedHabit);
    await _saveHabits(habits);
    return insertedHabit;
  }

  Future<void> updateHabit(Habit habit) async {
    final habits = await getAllHabits();
    final index = habits.indexWhere((item) => item.id == habit.id);
    if (index != -1) {
      habits[index] = habit;
      await _saveHabits(habits);
    }
  }

  Future<void> deleteHabit(int id) async {
    final habits = await getAllHabits();
    habits.removeWhere((habit) => habit.id == id);
    await _saveHabits(habits);

    final completions = await getCompletions();
    completions.removeWhere((key) => key.startsWith('$id|'));
    await _saveCompletions(completions);
  }

  Future<void> setCompletion(int habitId, String date, bool done) async {
    final completions = await getCompletions();
    final key = '$habitId|$date';
    if (done) {
      completions.add(key);
    } else {
      completions.remove(key);
    }
    await _saveCompletions(completions);
  }

  Future<Set<String>> getCompletions() async {
    final preferences = await SharedPreferences.getInstance();
    final encodedCompletions = preferences.getString(_completionsKey);
    if (encodedCompletions == null) {
      return {};
    }

    return (jsonDecode(encodedCompletions) as List<dynamic>)
        .cast<String>()
        .toSet();
  }

  Future<Set<String>> getCompletionsInRange(
    String fromDate,
    String toDate,
  ) async {
    final completions = await getCompletions();
    return completions.where((key) {
      final separatorIndex = key.indexOf('|');
      if (separatorIndex == -1) {
        return false;
      }
      final date = key.substring(separatorIndex + 1);
      return date.compareTo(fromDate) >= 0 && date.compareTo(toDate) <= 0;
    }).toSet();
  }

  Future<void> _saveHabits(List<Habit> habits) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _habitsKey,
      jsonEncode(habits.map((habit) => habit.toJson()).toList()),
    );
    if (!saved) {
      throw StateError('Unable to save habits to SharedPreferences.');
    }
  }

  Future<void> _saveCompletions(Set<String> completions) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _completionsKey,
      jsonEncode(completions.toList()),
    );
    if (!saved) {
      throw StateError('Unable to save completions to SharedPreferences.');
    }
  }
}
