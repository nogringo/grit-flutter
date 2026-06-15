import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];

  /// The application name, shown as the window/app title.
  ///
  /// In en, this message translates to:
  /// **'Grit'**
  String get appTitle;

  /// Label for the Tasks section (bottom navigation tab and page title).
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// Label for the Habits section (bottom navigation tab and page title).
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habits;

  /// Label for the Settings section (bottom navigation tab and page title).
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Empty-state prompt shown when a list has no items yet.
  ///
  /// In en, this message translates to:
  /// **'Add Something'**
  String get add;

  /// Label of the button/sheet for creating a new task.
  ///
  /// In en, this message translates to:
  /// **'Add Task'**
  String get addTask;

  /// Label of the button/sheet for creating a new habit.
  ///
  /// In en, this message translates to:
  /// **'Add New Habit'**
  String get addHabit;

  /// Title of the sheet shown when editing an existing task.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get editTask;

  /// Title of the sheet shown when editing an existing habit.
  ///
  /// In en, this message translates to:
  /// **'Edit Habit'**
  String get editHabit;

  /// Label of the button/sheet for creating a new task category.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// Title of the dialog for renaming, reordering and deleting categories.
  ///
  /// In en, this message translates to:
  /// **'Edit Categories'**
  String get editCategories;

  /// Label for the title/name text field of a task, habit or category.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// Label for the optional description text field of a habit.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// Confirmation button that saves the current form.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Button that dismisses a dialog without applying changes.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Button that deletes the current item; also used as a dialog title.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Button that closes a dialog after the user has finished.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Validation message shown when an entered text exceeds the maximum length.
  ///
  /// In en, this message translates to:
  /// **'Too Long'**
  String get tooLong;

  /// Confirmation message before permanently deleting a habit and its history.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this Habit? All progress will be lost forever'**
  String get deleteWarning;

  /// Confirmation message before deleting all completed tasks at once.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all completed tasks?'**
  String get deleteTasks;

  /// Confirmation message before deleting a category, which also deletes its tasks.
  ///
  /// In en, this message translates to:
  /// **'Are you sure? All tasks in this category will be deleted'**
  String get deleteCategory;

  /// Label for the control that opens the time-of-day picker for a habit.
  ///
  /// In en, this message translates to:
  /// **'Select time'**
  String get selectTime;

  /// Label above the weekday chips used to choose which days a habit recurs on.
  ///
  /// In en, this message translates to:
  /// **'Select days'**
  String get selectDays;

  /// Label of the toggle/button enabling a notification reminder.
  ///
  /// In en, this message translates to:
  /// **'Add Reminder'**
  String get addReminder;

  /// Validation message shown when a reminder is set to a past date/time.
  ///
  /// In en, this message translates to:
  /// **'Time selected is in the past'**
  String get invalidDateTime;

  /// Supporting text under the Add Reminder toggle explaining what it does.
  ///
  /// In en, this message translates to:
  /// **'Receive a notification reminder on selected days'**
  String get addReminderDesc;

  /// Label for the setting/toggle that enables drag-to-reorder of tasks.
  ///
  /// In en, this message translates to:
  /// **'Reorder tasks'**
  String get reorderTasks;

  /// Section header above the list of tasks completed today.
  ///
  /// In en, this message translates to:
  /// **'Completed Today'**
  String get completedToday;

  /// Word appended to a count, e.g. '3 completed', shown as the tasks subtitle.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get completed;

  /// Name of the default category created automatically on first launch.
  ///
  /// In en, this message translates to:
  /// **'Misc'**
  String get miscCategory;

  /// Analytics label for the number of consecutive scheduled days completed up to now.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get streak;

  /// Analytics label for the longest run of consecutive scheduled days ever completed.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get bestStreak;

  /// Analytics label for the completion ratio over scheduled days (shown as a percentage).
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get consistency;

  /// Analytics label for how long ago the habit was created.
  ///
  /// In en, this message translates to:
  /// **'Started on'**
  String get startedOn;

  /// Title of the calendar heat map that shades days by completion count.
  ///
  /// In en, this message translates to:
  /// **'Habit Heat Map'**
  String get habitMap;

  /// Title of the line chart comparing completions week over week.
  ///
  /// In en, this message translates to:
  /// **'Weekly Comparison'**
  String get weeklyGraph;

  /// Title of the bar chart showing completions grouped by day of the week.
  ///
  /// In en, this message translates to:
  /// **'Week Day Breakdown'**
  String get weekBreakdown;

  /// Heading for the weekly progress view in analytics.
  ///
  /// In en, this message translates to:
  /// **'Weekly Progress'**
  String get weeklyProgress;

  /// Heading for the monthly progress view in analytics.
  ///
  /// In en, this message translates to:
  /// **'Monthly Progress'**
  String get monthlyProgress;

  /// Title of the dashboard aggregating analytics across all habits.
  ///
  /// In en, this message translates to:
  /// **'Overall Analytics'**
  String get overallAnalytics;

  /// Placeholder shown when there is too little data to render a chart or ranking.
  ///
  /// In en, this message translates to:
  /// **'Not enough data'**
  String get notEnoughData;

  /// Label for the calendar view of habit completions.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// Option selecting a month-based calendar/heat map view.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// Option selecting a year-based calendar/heat map view.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// Settings entry grouping all appearance/theming options.
  ///
  /// In en, this message translates to:
  /// **'Look and Feel'**
  String get lookAndFeel;

  /// Supporting text under the Look and Feel settings entry.
  ///
  /// In en, this message translates to:
  /// **'Customise the app in various ways'**
  String get lookAndFeelDesc;

  /// Setting that selects the light/dark/system theme mode.
  ///
  /// In en, this message translates to:
  /// **'App Theme'**
  String get appTheme;

  /// Theme option that follows the operating system's light/dark setting.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// Theme option forcing the dark color scheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// Theme option forcing the light color scheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// Toggle that derives the color scheme from the OS palette (dynamic color).
  ///
  /// In en, this message translates to:
  /// **'Material You Theme'**
  String get materialTheme;

  /// Supporting text under the Material You toggle when dynamic color is available.
  ///
  /// In en, this message translates to:
  /// **'Use colors based on wallpaper'**
  String get materialThemeDesc;

  /// Supporting text shown instead when OS dynamic color is not supported (e.g. web/iOS).
  ///
  /// In en, this message translates to:
  /// **'Not available on this platform'**
  String get materialThemeUnavailable;

  /// Toggle that forces pure-black backgrounds in dark mode for AMOLED screens.
  ///
  /// In en, this message translates to:
  /// **'Amoled palette'**
  String get useAmoled;

  /// Supporting text under the AMOLED palette toggle.
  ///
  /// In en, this message translates to:
  /// **'Best experienced on AMOLED displays'**
  String get useAmoledDesc;

  /// Setting/dialog title for picking the seed color the palette is generated from.
  ///
  /// In en, this message translates to:
  /// **'Select Seed color'**
  String get selectSeed;

  /// Supporting text under the seed color setting.
  ///
  /// In en, this message translates to:
  /// **'Select color to generate palette from'**
  String get selectSeedDesc;

  /// Setting that selects the tonal palette style (e.g. Tonal Spot, Vibrant).
  ///
  /// In en, this message translates to:
  /// **'Palette Style'**
  String get paletteStyle;

  /// Setting that selects the app font family.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get font;

  /// Font option that uses the platform's default font.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// Settings entry grouping behaviour options (time format, start of week, etc.).
  ///
  /// In en, this message translates to:
  /// **'Behaviour'**
  String get behaviour;

  /// Supporting text under the Behaviour settings entry.
  ///
  /// In en, this message translates to:
  /// **'Change how the app behaves'**
  String get behaviourDesc;

  /// Toggle choosing 24-hour time format over 12-hour AM/PM.
  ///
  /// In en, this message translates to:
  /// **'Use 24 hr clock'**
  String get use24Hr;

  /// Supporting text under the 24-hour clock toggle.
  ///
  /// In en, this message translates to:
  /// **'Use 24 hr clock to set time'**
  String get use24HrDesc;

  /// Toggle making the week start on Sunday instead of Monday.
  ///
  /// In en, this message translates to:
  /// **'Start weeks from Sundays'**
  String get startingDay;

  /// Setting selecting which page (Tasks or Habits) opens on launch.
  ///
  /// In en, this message translates to:
  /// **'Show habits first'**
  String get showHabits;

  /// Supporting text under the starting-page setting.
  ///
  /// In en, this message translates to:
  /// **'Show habits page first at app startup'**
  String get showHabitsDesc;

  /// Settings toggle that stops all habit and task reminder notifications.
  ///
  /// In en, this message translates to:
  /// **'Pause Notifications'**
  String get pauseNotifications;

  /// Supporting text under the pause-notifications setting.
  ///
  /// In en, this message translates to:
  /// **'Pause all app notifications'**
  String get pauseNotificationsDesc;

  /// Settings entry for the app display language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Settings entry showing app information and credits.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// Short paragraph on the About page explaining why this app exists.
  ///
  /// In en, this message translates to:
  /// **'There are plenty of todo and habit tracker apps, but few combine the features and clean design of Grit. This Flutter rewrite brings Grit to a single codebase running on all six Flutter platforms (iOS, Android, web, macOS, Windows and Linux), including iOS, which the original does not cover.'**
  String get aboutMotivation;

  /// About page entry linking to the app's source repository.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// About page entry crediting and linking to the original Grit app.
  ///
  /// In en, this message translates to:
  /// **'Based on Grit by shub39'**
  String get originalApp;

  /// About page entry showing the software license.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get license;

  /// Settings entry / title showing the version history.
  ///
  /// In en, this message translates to:
  /// **'Changelog'**
  String get changelog;

  /// Settings entry / page title for exporting and restoring data.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// Supporting text under the Backup settings entry.
  ///
  /// In en, this message translates to:
  /// **'Export or Restore your tasks and habits'**
  String get backupDesc;

  /// Action that saves a backup file.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get export;

  /// Supporting text under the Export action.
  ///
  /// In en, this message translates to:
  /// **'Choose directory to export data'**
  String get exportDesc;

  /// Action that restores data from a backup file.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// Supporting text under the Restore action.
  ///
  /// In en, this message translates to:
  /// **'Restore tasks and habits from selected file'**
  String get restoreDesc;

  /// Confirmation message before restoring a backup.
  ///
  /// In en, this message translates to:
  /// **'Restore from the selected file? The backup will be merged into your current data.'**
  String get restoreWarning;

  /// Snackbar shown after a successful export.
  ///
  /// In en, this message translates to:
  /// **'Backup exported'**
  String get exportDone;

  /// Snackbar shown after a successful restore.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restoreDone;

  /// Snackbar shown when the chosen backup file cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Could not restore: the file is invalid'**
  String get restoreInvalid;

  /// Snackbar shown when the backup's schema version does not match.
  ///
  /// In en, this message translates to:
  /// **'Could not restore: incompatible backup version'**
  String get restoreSchemaMismatch;

  /// Label for the app version number shown on the About page.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
