import '../models/habit.dart';

bool isDueOn(Habit habit, DateTime date) {
  final dateKey =
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
  if (dateKey.compareTo(habit.createdDate) < 0) {
    return false;
  }

  if (habit.frequencyType == 'daily') {
    return true;
  }
  if (habit.frequencyType == 'weekly') {
    return habit.weekdays?.contains(date.weekday) ?? false;
  }
  return false;
}

String reminderStatusAt(
  Habit habit,
  DateTime now, {
  required bool isCompletedToday,
}) {
  final reminderTime = habit.reminderTime;
  if (reminderTime == null) {
    return 'none';
  }
  if (isCompletedToday) {
    return 'done';
  }
  if (!isDueOn(habit, now)) {
    return 'none';
  }

  final timeParts = reminderTime.split(':');
  final reminderMinute =
      int.parse(timeParts[0]) * Duration.minutesPerHour +
      int.parse(timeParts[1]);
  final currentMinute = now.hour * Duration.minutesPerHour + now.minute;
  return currentMinute >= reminderMinute ? 'due' : 'upcoming';
}
