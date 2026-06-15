// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Grit';

  @override
  String get tasks => 'Tasks';

  @override
  String get habits => 'Habits';

  @override
  String get settings => 'Settings';

  @override
  String get add => 'Add Something';

  @override
  String get addTask => 'Add Task';

  @override
  String get addHabit => 'Add New Habit';

  @override
  String get editTask => 'Edit Task';

  @override
  String get editHabit => 'Edit Habit';

  @override
  String get addCategory => 'Add Category';

  @override
  String get editCategories => 'Edit Categories';

  @override
  String get title => 'Title';

  @override
  String get description => 'Description';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get done => 'Done';

  @override
  String get tooLong => 'Too Long';

  @override
  String get deleteWarning =>
      'Are you sure you want to delete this Habit? All progress will be lost forever';

  @override
  String get deleteTasks =>
      'Are you sure you want to delete all completed tasks?';

  @override
  String get deleteCategory =>
      'Are you sure? All tasks in this category will be deleted';

  @override
  String get selectTime => 'Select time';

  @override
  String get selectDays => 'Select days';

  @override
  String get addReminder => 'Add Reminder';

  @override
  String get invalidDateTime => 'Time selected is in the past';

  @override
  String get addReminderDesc =>
      'Receive a notification reminder on selected days';

  @override
  String get reorderTasks => 'Reorder tasks';

  @override
  String get completedToday => 'Completed Today';

  @override
  String get completed => 'completed';

  @override
  String get miscCategory => 'Misc';

  @override
  String get streak => 'Current streak';

  @override
  String get bestStreak => 'Best streak';

  @override
  String get consistency => 'Consistency';

  @override
  String get startedOn => 'Started on';

  @override
  String get habitMap => 'Habit Heat Map';

  @override
  String get weeklyGraph => 'Weekly Comparison';

  @override
  String get weekBreakdown => 'Week Day Breakdown';

  @override
  String get weeklyProgress => 'Weekly Progress';

  @override
  String get monthlyProgress => 'Monthly Progress';

  @override
  String get overallAnalytics => 'Overall Analytics';

  @override
  String get notEnoughData => 'Not enough data';

  @override
  String get calendar => 'Calendar';

  @override
  String get monthly => 'Monthly';

  @override
  String get yearly => 'Yearly';

  @override
  String get lookAndFeel => 'Look and Feel';

  @override
  String get lookAndFeelDesc => 'Customise the app in various ways';

  @override
  String get appTheme => 'App Theme';

  @override
  String get system => 'System';

  @override
  String get dark => 'Dark';

  @override
  String get light => 'Light';

  @override
  String get materialTheme => 'Material You Theme';

  @override
  String get materialThemeDesc => 'Use colors based on wallpaper';

  @override
  String get materialThemeUnavailable => 'Not available on this platform';

  @override
  String get useAmoled => 'Amoled palette';

  @override
  String get useAmoledDesc => 'Best experienced on AMOLED displays';

  @override
  String get selectSeed => 'Select Seed color';

  @override
  String get selectSeedDesc => 'Select color to generate palette from';

  @override
  String get paletteStyle => 'Palette Style';

  @override
  String get font => 'Font';

  @override
  String get systemDefault => 'System Default';

  @override
  String get behaviour => 'Behaviour';

  @override
  String get behaviourDesc => 'Change how the app behaves';

  @override
  String get use24Hr => 'Use 24 hr clock';

  @override
  String get use24HrDesc => 'Use 24 hr clock to set time';

  @override
  String get startingDay => 'Start weeks from Sundays';

  @override
  String get showHabits => 'Show habits first';

  @override
  String get showHabitsDesc => 'Show habits page first at app startup';

  @override
  String get pauseNotifications => 'Pause Notifications';

  @override
  String get pauseNotificationsDesc => 'Pause all app notifications';

  @override
  String get language => 'Language';

  @override
  String get about => 'About';

  @override
  String get aboutMotivation =>
      'There are plenty of todo and habit tracker apps, but few combine the features and clean design of Grit. This Flutter rewrite brings Grit to a single codebase running on all six Flutter platforms (iOS, Android, web, macOS, Windows and Linux), including iOS, which the original does not cover.';

  @override
  String get sourceCode => 'Source code';

  @override
  String get originalApp => 'Based on Grit by shub39';

  @override
  String get license => 'License';

  @override
  String get changelog => 'Changelog';

  @override
  String get backup => 'Backup';

  @override
  String get backupDesc => 'Export or Restore your tasks and habits';

  @override
  String get export => 'Export data';

  @override
  String get exportDesc => 'Choose directory to export data';

  @override
  String get restore => 'Restore';

  @override
  String get restoreDesc => 'Restore tasks and habits from selected file';

  @override
  String get restoreWarning =>
      'Restore from the selected file? The backup will be merged into your current data.';

  @override
  String get exportDone => 'Backup exported';

  @override
  String get restoreDone => 'Backup restored';

  @override
  String get restoreInvalid => 'Could not restore: the file is invalid';

  @override
  String get restoreSchemaMismatch =>
      'Could not restore: incompatible backup version';

  @override
  String get version => 'Version';
}
