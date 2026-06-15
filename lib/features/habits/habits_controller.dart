import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/analytics/analytics_builder.dart';
import '../../core/models/analytics.dart';
import '../../core/models/habit.dart';
import '../../core/models/habit_status.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/time/time_utils.dart';
import '../settings/settings_controller.dart';
import 'habit_state.dart';
import 'habits_repository.dart';

final habitsControllerProvider = NotifierProvider<HabitsController, HabitState>(
  HabitsController.new,
);

/// Ported from HabitViewModel.kt. Combines the habit + status streams with the
/// relevant settings to produce analytics, and applies habit actions.
class HabitsController extends Notifier<HabitState> {
  StreamSubscription<List<Habit>>? _habitsSub;
  StreamSubscription<List<HabitStatus>>? _statusesSub;

  List<Habit> _habits = const [];
  List<HabitStatus> _statuses = const [];
  bool _hasHabits = false;
  bool _hasStatuses = false;
  bool _editMode = false;

  int _startOfWeek = 1;
  bool _is24Hr = false;
  bool _compactView = false;

  HabitsRepository get _repo => ref.read(habitsRepositoryProvider);
  NotificationService get _notifications =>
      ref.read(notificationServiceProvider);

  @override
  HabitState build() {
    ref.onDispose(() {
      _habitsSub?.cancel();
      _statusesSub?.cancel();
    });

    final settings = ref.watch(settingsControllerProvider);
    _compactView = settings.compactView;
    _startOfWeek = settings.startOfWeek;
    _is24Hr = settings.is24Hr;

    _habitsSub ??= _repo.watchHabits().listen((habits) {
      _habits = habits;
      _hasHabits = true;
      state = _compute();
    });
    _statusesSub ??= _repo.watchStatuses().listen((statuses) {
      _statuses = statuses;
      _hasStatuses = true;
      state = _compute();
    });

    return _compute();
  }

  HabitState _compute() {
    final ready = _hasHabits && _hasStatuses;
    return HabitState(
      habitsWithAnalytics: ready
          ? buildHabitsWithAnalytics(_habits, _statuses, _startOfWeek)
          : const [],
      completedHabitIds: ready ? completedHabitIdsToday(_statuses) : const [],
      overallAnalytics: ready
          ? buildOverallAnalytics(_habits, _statuses)
          : const OverallAnalytics(),
      compactView: _compactView,
      startOfWeek: _startOfWeek,
      is24Hr: _is24Hr,
      editMode: _editMode,
      loading: !ready,
    );
  }

  // --- Actions -------------------------------------------------------------

  Future<void> upsertHabit(Habit habit) async {
    final id = await _repo.upsertHabit(habit);
    final saved = habit.copyWith(id: id);
    if (ref.read(settingsControllerProvider).notificationsEnabled) {
      await _notifications.scheduleHabit(saved);
    } else {
      await _notifications.cancelHabit(saved.id);
    }
  }

  Future<void> deleteHabit(Habit habit) async {
    await _notifications.cancelHabit(habit.id);
    await _repo.deleteHabit(habit.id);
  }

  /// Toggles completion of [habit] on [date] (defaults to today).
  Future<void> toggleStatus(Habit habit, [DateTime? date]) async {
    final day = dateOnly(date ?? today());
    final alreadyDone = _statuses.any(
      (s) => s.habitId == habit.id && dateOnly(s.date) == day,
    );

    if (alreadyDone) {
      await _repo.deleteHabitStatus(habit.id, day);
    } else {
      await _repo.insertHabitStatus(HabitStatus(habitId: habit.id, date: day));
    }
  }

  void setEditMode(bool value) {
    _editMode = value;
    state = _compute();
  }

  Future<void> reorderHabits(List<Habit> ordered) async {
    for (var i = 0; i < ordered.length; i++) {
      if (ordered[i].index != i) {
        await _repo.upsertHabit(ordered[i].copyWith(index: i));
      }
    }
  }
}
