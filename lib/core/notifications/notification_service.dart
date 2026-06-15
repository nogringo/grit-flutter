import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../features/habits/habits_repository.dart';
import '../../features/settings/settings_controller.dart';
import '../../features/tasks/tasks_repository.dart';
import '../models/habit.dart';
import '../models/task.dart';

/// Schedules and cancels local notifications for habit and task reminders.
///
/// Ported from Grit's `NotificationAlarmScheduler` + `GritNotificationManager`
/// (which were Android-only). Here it is cross-platform: scheduling is wired on
/// Android, iOS and macOS. Linux, Windows and web fall back to no-ops since the
/// plugin can't schedule recurring local notifications there.
final notificationServiceProvider = Provider<NotificationService>(
  NotificationService.new,
);

class NotificationService {
  NotificationService(this._ref);

  final Ref _ref;
  final _plugin = FlutterLocalNotificationsPlugin();

  // Mirrors Grit's channel so the experience reads the same.
  static const _channelId = '1';
  static const _channelName = 'Grit Notifications';
  static const _channelDesc = 'Notification Channel for Habits and Tasks';

  // Notification id namespaces. A habit reminders up to one alarm per weekday,
  // so it reserves 8 ids; tasks get a single id far above the habit range.
  static const _habitBase = 200000;
  static const _taskBase = 1000000;

  /// Platforms where the plugin can initialise and show notifications.
  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  /// On these platforms `zonedSchedule` (recurring) is actually implemented.
  bool get _canSchedule => _supported;

  int _habitNotificationId(int habitId, int weekday) =>
      _habitBase + habitId * 8 + weekday;

  int _taskNotificationId(int taskId) => _taskBase + taskId;

  /// Initialises the plugin, the notification channel and the time zone
  /// database. Safe to call on every platform; a no-op where unsupported.
  Future<void> init() async {
    if (!_supported) return;

    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Fall back to the default (UTC) location if the lookup fails.
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: android,
      iOS: darwin,
      macOS: darwin,
    );
    await _plugin.initialize(settings: settings);

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: _channelDesc,
          ),
        );
  }

  /// Asks the OS for permission to post notifications. Returns whether it was
  /// granted (true on platforms that don't gate notifications).
  Future<bool> requestPermissions() async {
    if (!_supported) return false;

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    final macos = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (macos != null) {
      return await macos.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return true;
  }

  NotificationDetails get _details => const NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
    ),
    iOS: DarwinNotificationDetails(),
    macOS: DarwinNotificationDetails(),
  );

  /// (Re)schedules a habit's weekly reminders: one recurring notification per
  /// selected weekday at the habit's time, matching Grit's behaviour.
  Future<void> scheduleHabit(Habit habit) async {
    if (!_canSchedule) return;
    await cancelHabit(habit.id);
    if (!habit.reminder || habit.days.isEmpty) return;

    for (final weekday in habit.days) {
      await _plugin.zonedSchedule(
        id: _habitNotificationId(habit.id, weekday),
        title: habit.title,
        body: habit.description.isEmpty ? null : habit.description,
        scheduledDate: _nextInstanceOf(weekday, habit.time),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  Future<void> cancelHabit(int habitId) async {
    if (!_supported) return;
    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
      await _plugin.cancel(id: _habitNotificationId(habitId, weekday));
    }
  }

  /// Schedules a one-off reminder for a task at its reminder time, if set and
  /// in the future.
  Future<void> scheduleTask(Task task) async {
    if (!_canSchedule) return;
    await cancelTask(task.id);

    final reminder = task.reminder;
    if (reminder == null || task.status) return;

    final when = tz.TZDateTime.from(reminder, tz.local);
    if (!when.isAfter(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      id: _taskNotificationId(task.id),
      title: task.title,
      scheduledDate: when,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelTask(int taskId) async {
    if (!_supported) return;
    await _plugin.cancel(id: _taskNotificationId(taskId));
  }

  Future<void> cancelAll() async {
    if (!_supported) return;
    await _plugin.cancelAll();
  }

  /// Reschedules every reminder from the database, honouring the notifications
  /// setting. Called at startup and whenever the toggle changes, since the OS
  /// drops scheduled notifications on reboot.
  Future<void> reconcileAll() async {
    if (!_canSchedule) return;
    await cancelAll();

    final enabled = _ref.read(settingsControllerProvider).notificationsEnabled;
    if (!enabled) return;

    await requestPermissions();

    final habits = await _ref.read(habitsRepositoryProvider).getHabits();
    for (final habit in habits) {
      await scheduleHabit(habit);
    }
    final tasks = await _ref.read(tasksRepositoryProvider).getTasks();
    for (final task in tasks) {
      await scheduleTask(task);
    }
  }

  /// The next [tz.TZDateTime] falling on [weekday] at [time]'s hour/minute.
  tz.TZDateTime _nextInstanceOf(int weekday, DateTime time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    while (scheduled.weekday != weekday || !scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
