// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Grit';

  @override
  String get tasks => 'Tareas';

  @override
  String get habits => 'Hábitos';

  @override
  String get settings => 'Ajustes';

  @override
  String get add => 'Agregar Algo';

  @override
  String get addTask => 'Agregar Tarea';

  @override
  String get addHabit => 'Agregar Nuevo Hábito';

  @override
  String get editTask => 'Editar Tarea';

  @override
  String get editHabit => 'Editar Hábito';

  @override
  String get addCategory => 'Agregar Categoría';

  @override
  String get editCategories => 'Editar categorías';

  @override
  String get title => 'Título';

  @override
  String get description => 'Descripción';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get done => 'Hecho';

  @override
  String get tooLong => 'Demasiado Largo';

  @override
  String get deleteWarning =>
      '¿Estás seguro de que quieres eliminar este Hábito? Todo el progreso se perderá para siempre';

  @override
  String get deleteTasks =>
      '¿Estás seguro de que quieres eliminar todas las tareas completadas?';

  @override
  String get deleteCategory =>
      '¿Estás seguro? Se eliminarán todas las tareas de esta categoría';

  @override
  String get selectTime => 'Seleccionar hora';

  @override
  String get selectDays => 'Seleccionar días';

  @override
  String get addReminder => 'Agregar recordatorio';

  @override
  String get invalidDateTime => 'La hora seleccionada está en el pasado';

  @override
  String get addReminderDesc =>
      'Recibe un recordatorio de notificación en los días seleccionados';

  @override
  String get reorderTasks => 'Reordenar tareas';

  @override
  String get completedToday => 'Completado Hoy';

  @override
  String get completed => 'completado';

  @override
  String get miscCategory => 'Varios';

  @override
  String get streak => 'Racha Actual';

  @override
  String get bestStreak => 'Mejor Racha';

  @override
  String get consistency => 'Consistencia';

  @override
  String get startedOn => 'Iniciado el';

  @override
  String get habitMap => 'Mapa de Calor de Hábitos';

  @override
  String get weeklyGraph => 'Comparación Semanal';

  @override
  String get weekBreakdown => 'Desglose por día de la semana';

  @override
  String get weeklyProgress => 'Progreso semanal';

  @override
  String get monthlyProgress => 'Progreso mensual';

  @override
  String get overallAnalytics => 'Estadísticas generales';

  @override
  String get notEnoughData => 'No hay suficientes datos';

  @override
  String get calendar => 'Calendario';

  @override
  String get monthly => 'Mensualmente';

  @override
  String get yearly => 'Anualmente';

  @override
  String get lookAndFeel => 'Apariencia';

  @override
  String get lookAndFeelDesc => 'Personaliza la aplicación de varias maneras';

  @override
  String get appTheme => 'Tema de la App';

  @override
  String get system => 'Sistema';

  @override
  String get dark => 'Oscuro';

  @override
  String get light => 'Claro';

  @override
  String get materialTheme => 'Tema Material You';

  @override
  String get materialThemeDesc => 'Usa colores basados en el fondo de pantalla';

  @override
  String get materialThemeUnavailable => 'No disponible en esta plataforma';

  @override
  String get useAmoled => 'Paleta Amoled';

  @override
  String get useAmoledDesc => 'Se ve mejor en pantallas AMOLED';

  @override
  String get selectSeed => 'Seleccionar color base';

  @override
  String get selectSeedDesc => 'Seleccionar color para generar la paleta';

  @override
  String get paletteStyle => 'Estilo de Paleta';

  @override
  String get font => 'Fuente';

  @override
  String get systemDefault => 'Por defecto del sistema';

  @override
  String get behaviour => 'Comportamiento';

  @override
  String get behaviourDesc => 'Cambia cómo se comporta la aplicación';

  @override
  String get use24Hr => 'Usar reloj de 24 horas';

  @override
  String get use24HrDesc => 'Usa el reloj de 24 horas para establecer la hora';

  @override
  String get startingDay => 'Comenzar semanas en domingo';

  @override
  String get showHabits => 'Mostrar hábitos primero';

  @override
  String get showHabitsDesc =>
      'Mostrar la página de hábitos primero al iniciar la aplicación';

  @override
  String get pauseNotifications => 'Pausar Notificaciones';

  @override
  String get pauseNotificationsDesc =>
      'Pausar todas las notificaciones de la aplicación';

  @override
  String get language => 'Idioma';

  @override
  String get about => 'Acerca de';

  @override
  String get aboutMotivation =>
      'Hay muchas apps de tareas y seguimiento de hábitos, pero pocas combinan las funciones y el diseño cuidado de Grit. Esta reescritura en Flutter lleva Grit a una única base de código que funciona en las seis plataformas de Flutter (iOS, Android, web, macOS, Windows y Linux), incluido iOS, que la original no cubre.';

  @override
  String get sourceCode => 'Código fuente';

  @override
  String get originalApp => 'Basado en Grit de shub39';

  @override
  String get license => 'Licencia';

  @override
  String get changelog => 'Registro de cambios';

  @override
  String get backup => 'Copia de Seguridad';

  @override
  String get backupDesc => 'Exporta o restaura tus tareas y hábitos';

  @override
  String get export => 'Exportar datos';

  @override
  String get exportDesc => 'Todos los datos exportados a Descargas/Grit';

  @override
  String get restore => 'Restaurar';

  @override
  String get restoreDesc =>
      'Restaura tareas y hábitos desde el archivo seleccionado';

  @override
  String get restoreWarning =>
      '¿Restaurar desde el archivo seleccionado? La copia se combinará con tus datos actuales.';

  @override
  String get exportDone => 'Copia exportada';

  @override
  String get restoreDone => 'Copia restaurada';

  @override
  String get restoreInvalid => 'No se pudo restaurar: archivo no válido';

  @override
  String get restoreSchemaMismatch =>
      'No se pudo restaurar: versión de copia incompatible';

  @override
  String get version => 'Versión';
}
