// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Grit';

  @override
  String get tasks => 'Tâches';

  @override
  String get habits => 'Habitudes';

  @override
  String get settings => 'Paramètres';

  @override
  String get add => 'Ajouter quelque chose';

  @override
  String get addTask => 'Ajouter une tâche';

  @override
  String get addHabit => 'Ajouter une nouvelle habitude';

  @override
  String get editTask => 'Modifier la tâche';

  @override
  String get editHabit => 'Modifier l\'habitude';

  @override
  String get addCategory => 'Ajouter une catégorie';

  @override
  String get editCategories => 'Modifier les catégories';

  @override
  String get title => 'Titre';

  @override
  String get description => 'Description';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get done => 'Fini';

  @override
  String get tooLong => 'Trop long';

  @override
  String get deleteWarning =>
      'Êtes-vous sûr de vouloir supprimer cette habitude ? Tout progrès sera perdu, à jamais';

  @override
  String get deleteTasks =>
      'Êtes-vous sûr de vouloir supprimer toutes les tâches accomplies ?';

  @override
  String get deleteCategory =>
      'Êtes-vous sûr ? Toutes les tâches dans cette catégorie seront supprimées';

  @override
  String get selectTime => 'Sélectionnez l\'heure';

  @override
  String get selectDays => 'Sélectionner des jours';

  @override
  String get addReminder => 'Ajouter un rappel';

  @override
  String get invalidDateTime => 'Le moment choisi est révolu';

  @override
  String get addReminderDesc =>
      'Recevoir une notification de rappel les jours sélectionnés';

  @override
  String get reorderTasks => 'Réorganiser les tâches';

  @override
  String get completedToday => 'Complété aujourd\'hui';

  @override
  String get completed => 'complété';

  @override
  String get miscCategory => 'Divers';

  @override
  String get streak => 'Série actuelle';

  @override
  String get bestStreak => 'Meilleure série';

  @override
  String get consistency => 'Constance';

  @override
  String get startedOn => 'Démarré le';

  @override
  String get habitMap => 'Carte de chaleur des habitudes';

  @override
  String get weeklyGraph => 'Comparaison hebdomadaire';

  @override
  String get weekBreakdown => 'Répartition par jour de la semaine';

  @override
  String get weeklyProgress => 'Progression hebdomadaire';

  @override
  String get monthlyProgress => 'Progression mensuelle';

  @override
  String get overallAnalytics => 'Analyses globales';

  @override
  String get notEnoughData => 'Pas assez de données';

  @override
  String get calendar => 'Calendrier';

  @override
  String get monthly => 'Mensuel';

  @override
  String get yearly => 'Annuel';

  @override
  String get lookAndFeel => 'Apparence';

  @override
  String get lookAndFeelDesc => 'Customiser l\'appli de différentes façons';

  @override
  String get appTheme => 'Thème de l\'appli';

  @override
  String get system => 'Système';

  @override
  String get dark => 'Sombre';

  @override
  String get light => 'Clair';

  @override
  String get materialTheme => 'Thème Material You';

  @override
  String get materialThemeDesc =>
      'Utiliser les couleurs depuis votre fond d\'écran';

  @override
  String get materialThemeUnavailable => 'Non disponible sur cette plateforme';

  @override
  String get useAmoled => 'Palette Amoled';

  @override
  String get useAmoledDesc => 'Meilleure expérience pour écrans AMOLED';

  @override
  String get selectSeed => 'Sélectionnez la couleur de base';

  @override
  String get selectSeedDesc =>
      'Sélectionnez la couleur à partir de laquelle générer la palette';

  @override
  String get paletteStyle => 'Style de la palette';

  @override
  String get font => 'Police';

  @override
  String get systemDefault => 'Paramètres par défaut';

  @override
  String get behaviour => 'Comportement';

  @override
  String get behaviourDesc => 'Changer le comportement de l\'appli';

  @override
  String get use24Hr => 'Utiliser l\'horloge 24h';

  @override
  String get use24HrDesc => 'Utiliser l\'horloge 24h pour définir l\'heure';

  @override
  String get startingDay => 'Démarrer les semaines le dimanche';

  @override
  String get showHabits => 'Montrer les habitudes d\'abord';

  @override
  String get showHabitsDesc =>
      'Montrer les habitudes d\'abord au démarrage de l\'appli';

  @override
  String get pauseNotifications => 'Mettre en pause les notifications';

  @override
  String get pauseNotificationsDesc =>
      'Mettre en pause toutes les notifications de l\'appli';

  @override
  String get language => 'Langue';

  @override
  String get about => 'À propos';

  @override
  String get aboutMotivation =>
      'Il existe beaucoup d\'applis de tâches et de suivi d\'habitudes, mais peu réunissent les fonctionnalités et le design soigné de Grit. Cette réécriture Flutter porte Grit sur une base de code unique tournant sur les six plateformes Flutter (iOS, Android, web, macOS, Windows et Linux), dont iOS, que l\'originale ne couvre pas.';

  @override
  String get sourceCode => 'Code source';

  @override
  String get originalApp => 'Basé sur Grit de shub39';

  @override
  String get license => 'Licence';

  @override
  String get changelog => 'Journal des modifications';

  @override
  String get backup => 'Sauvegarde';

  @override
  String get backupDesc => 'Exporter ou Restaurer vos tâches et routines';

  @override
  String get export => 'Exporter les données';

  @override
  String get exportDesc => 'Choisissez un dossier pour exporter les données';

  @override
  String get restore => 'Restaurer';

  @override
  String get restoreDesc =>
      'Restaurer les tâches et routines depuis le fichier sélectionné';

  @override
  String get restoreWarning =>
      'Restaurer depuis le fichier sélectionné ? La sauvegarde sera fusionnée avec vos données actuelles.';

  @override
  String get exportDone => 'Sauvegarde exportée';

  @override
  String get restoreDone => 'Sauvegarde restaurée';

  @override
  String get restoreInvalid => 'Restauration impossible : fichier invalide';

  @override
  String get restoreSchemaMismatch =>
      'Restauration impossible : version de sauvegarde incompatible';

  @override
  String get version => 'Version';
}
