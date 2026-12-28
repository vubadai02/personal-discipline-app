import 'package:flutter/foundation.dart';

import '../data/habit_repository.dart';
import '../models/habit.dart';

class HabitProvider extends ChangeNotifier {
  HabitProvider({HabitRepository? repository})
    : _repository = repository ?? HabitRepository();

  final HabitRepository _repository;

  List<Habit> habits = [];
  Set<int> completedTodayIds = {};
  Set<String> completions = {};

  Future<void> addHabit(Habit habit) async {
    await _repository.insertHabit(habit);
    await load();
  }

  Future<void> updateHabit(Habit habit) async {
    await _repository.updateHabit(habit);
    await load();
  }

  Future<void> deleteHabit(int id) async {
    await _repository.deleteHabit(id);
    await load();
  }

  Future<void> toggleCompletionToday(Habit habit) async {
    final id = habit.id;
    if (id == null) {
      throw StateError('Cannot toggle completion for an unsaved habit.');
    }

    final now = DateTime.now();
    final today =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    await _repository.setCompletion(id, today, !completedTodayIds.contains(id));
    await load();
  }

  Future<void> load() async {
    final loadedHabits = await _repository.getAllHabits();
    final now = DateTime.now();
    final today =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final loadedCompletions = await _repository.getCompletions();
    final loadedCompletedTodayIds = <int>{};

    for (final completion in loadedCompletions) {
      final separatorIndex = completion.indexOf('|');
      if (separatorIndex == -1 ||
          completion.substring(separatorIndex + 1) != today) {
        continue;
      }

      final id = int.tryParse(completion.substring(0, separatorIndex));
      if (id != null) {
        loadedCompletedTodayIds.add(id);
      }
    }

    habits = loadedHabits;
    completedTodayIds = loadedCompletedTodayIds;
    completions = loadedCompletions;
    notifyListeners();
  }
}
