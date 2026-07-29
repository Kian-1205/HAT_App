import 'package:hive_flutter/hive_flutter.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';

class StorageService {
  static const String habitsBox = 'habits';
  static const String logsBox = 'habit_logs';
  static const String settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(HabitAdapter());
    Hive.registerAdapter(HabitCategoryAdapter());
    Hive.registerAdapter(HabitLogAdapter());
    await Hive.openBox<Habit>(habitsBox);
    await Hive.openBox<HabitLog>(logsBox);
    await Hive.openBox(settingsBox);
  }

  Box<Habit> get habits => Hive.box<Habit>(habitsBox);
  Box<HabitLog> get logs => Hive.box<HabitLog>(logsBox);
  Box get settings => Hive.box(settingsBox);

  List<Habit> getAllHabits() => habits.values.toList();

  List<Habit> getActiveHabits() =>
      habits.values.where((h) => !h.isArchived).toList();

  Future<void> addHabit(Habit habit) async {
    await habits.put(habit.id, habit);
  }

  Future<void> updateHabit(Habit habit) async {
    await habits.put(habit.id, habit);
  }

  Future<void> deleteHabit(String id) async {
    await habits.delete(id);
    final keysToDelete =
        logs.values.where((log) => log.habitId == id).map((log) => log.key).toList();
    await logs.deleteAll(keysToDelete);
  }

  Future<void> toggleHabitCompletion(String habitId, DateTime date) async {
    final dateKey =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final key = '${habitId}_$dateKey';

    final existing = logs.get(key);
    if (existing != null) {
      existing.completed = !existing.completed;
      existing.completedAt = existing.completed ? DateTime.now() : null;
      await existing.save();
    } else {
      await logs.put(
        key,
        HabitLog(
          habitId: habitId,
          date: date,
          completed: true,
          completedAt: DateTime.now(),
        ),
      );
    }
  }

  bool isHabitCompleted(String habitId, DateTime date) {
    final dateKey =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final key = '${habitId}_$dateKey';
    final log = logs.get(key);
    return log?.completed ?? false;
  }

  int getCompletedCountForDate(DateTime date) {
    final activeHabits = getActiveHabits();
    int count = 0;
    for (final habit in activeHabits) {
      if (isHabitCompleted(habit.id, date)) count++;
    }
    return count;
  }

  int getWeeklyCompletionCount(DateTime weekStart) {
    int count = 0;
    for (int i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      count += getCompletedCountForDate(date);
    }
    return count;
  }

  int getWeeklyTotalCount(DateTime weekStart) {
    final activeCount = getActiveHabits().length;
    return activeCount * 7;
  }

  bool getDarkMode() => settings.get('darkMode', defaultValue: false);

  Future<void> setDarkMode(bool value) async {
    await settings.put('darkMode', value);
  }

  Future<void> clearAllData() async {
    await habits.clear();
    await logs.clear();
  }
}
