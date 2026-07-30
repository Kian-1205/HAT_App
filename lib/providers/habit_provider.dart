import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../core/utils/notification_helper.dart';
import '../data/models/habit.dart';
import '../data/services/storage_service.dart';

class HabitProvider extends ChangeNotifier {
  final StorageService _storage;
  final _uuid = const Uuid();

  HabitProvider(this._storage);

  List<Habit> get habits {
    final list = _storage.getActiveHabits();
    list.sort((a, b) {
      if (a.reminderTime == null && b.reminderTime == null) return 0;
      if (a.reminderTime == null) return 1;
      if (b.reminderTime == null) return -1;
      return a.reminderTime!.compareTo(b.reminderTime!);
    });
    return list;
  }
  List<Habit> get allHabits => _storage.getAllHabits();

  Future<Habit> addHabit({
    required String name,
    required HabitCategory category,
    required String color,
    String? reminderTime,
  }) async {
    final habit = Habit(
      id: _uuid.v4(),
      name: name,
      category: category,
      color: color,
      reminderTime: reminderTime,
      createdAt: DateTime.now(),
    );
    await _storage.addHabit(habit);
    try {
      if (habit.reminderTime != null) {
        await NotificationService.instance.scheduleHabitReminder(habit);
      }
    } catch (_) {}
    notifyListeners();
    return habit;
  }

  Future<void> updateHabit(Habit habit) async {
    try {
      await NotificationService.instance.cancelReminder(habit.id);
    } catch (_) {}
    await _storage.updateHabit(habit);
    try {
      if (habit.reminderTime != null) {
        await NotificationService.instance.scheduleHabitReminder(habit);
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> deleteHabit(String id) async {
    try {
      await NotificationService.instance.cancelReminder(id);
    } catch (_) {}
    await _storage.deleteHabit(id);
    notifyListeners();
  }

  Future<void> archiveHabit(String id) async {
    final habits = _storage.habits;
    final habit = habits.get(id);
    if (habit != null) {
      try {
        await NotificationService.instance.cancelReminder(id);
      } catch (_) {}
      habit.isArchived = true;
      await habit.save();
      notifyListeners();
    }
  }

  Future<void> rescheduleAllReminders() async {
    for (final habit in _storage.getActiveHabits()) {
      if (habit.reminderTime != null) {
        try {
          await NotificationService.instance.scheduleHabitReminder(habit);
        } catch (_) {}
      }
    }
  }

  bool isCompleted(String habitId, DateTime date) {
    return _storage.isHabitCompleted(habitId, date);
  }

  Future<void> toggleCompletion(String habitId, DateTime date) async {
    await _storage.toggleHabitCompletion(habitId, date);
    notifyListeners();
  }

  int getCompletedCount(DateTime date) {
    return _storage.getCompletedCountForDate(date);
  }

  int get totalHabits => habits.length;

  int getCompletedToday() => getCompletedCount(DateTime.now());

  double get todayProgress {
    if (totalHabits == 0) return 0.0;
    return getCompletedToday() / totalHabits;
  }

  int getWeeklyCompleted(DateTime weekStart) {
    return _storage.getWeeklyCompletionCount(weekStart);
  }

  int getWeeklyTotal(DateTime weekStart) {
    return _storage.getWeeklyTotalCount(weekStart);
  }

  Future<void> clearAllData() async {
    try {
      await NotificationService.instance.cancelAllReminders();
    } catch (_) {}
    await _storage.clearAllData();
    notifyListeners();
  }
}
