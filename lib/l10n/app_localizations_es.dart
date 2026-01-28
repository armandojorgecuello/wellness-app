// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Wellness';

  @override
  String get appSlogan => 'Equilibrio en cada paso';

  @override
  String get appTagline => 'Tu viaje hacia el bienestar';

  @override
  String get welcome => 'Bienvenido';

  @override
  String get email => 'Email';

  @override
  String get password => 'Contraseña';

  @override
  String get confirmPassword => 'Confirmar Contraseña';

  @override
  String get fullName => 'Nombre Completo';

  @override
  String get name => 'Nombre';

  @override
  String get login => 'Iniciar Sesión';

  @override
  String get signIn => 'Iniciar Sesión';

  @override
  String get register => 'Registrarse';

  @override
  String get signUp => 'Regístrate';

  @override
  String get createAccount => 'Crear Cuenta';

  @override
  String get beginYourJourney => 'Comienza tu viaje hacia el bienestar';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get resetPassword => 'Restablecer Contraseña';

  @override
  String get resetPasswordMessage =>
      'Ingresa tu email y te enviaremos un enlace para restablecer tu contraseña';

  @override
  String get send => 'Enviar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get dontHaveAccount => '¿No tienes cuenta? ';

  @override
  String get alreadyHaveAccount => '¿Ya tienes cuenta? ';

  @override
  String get home => 'Inicio';

  @override
  String get insights => 'Insights';

  @override
  String get profile => 'Perfil';

  @override
  String get yourSummary => 'Tu Resumen';

  @override
  String get appearance => 'Apariencia';

  @override
  String get darkMode => 'Modo oscuro';

  @override
  String get darkModeDescription =>
      'Activa el tema oscuro para una mejor experiencia visual';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get dailyTips => 'Consejos diarios';

  @override
  String get dailyTipsDescription => 'Recibe un consejo de bienestar cada día';

  @override
  String get notificationTime => 'Hora de notificación';

  @override
  String get selectTimeForTips => 'Selecciona la hora para recibir consejos';

  @override
  String get sendTestNotification => 'Enviar notificación de prueba';

  @override
  String get testNotificationSent => 'Notificación de prueba enviada';

  @override
  String get account => 'Cuenta';

  @override
  String get myData => 'Mis Datos';

  @override
  String get exportMyData => 'Exportar mis datos';

  @override
  String get deleteMyAccount => 'Eliminar mi cuenta y datos';

  @override
  String get signOut => 'Cerrar Sesión';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountConfirmation =>
      '¿Estás seguro de que deseas eliminar tu cuenta y todos tus datos? Esta acción es irreversible.';

  @override
  String get confirmDeletion => 'Confirmar eliminación';

  @override
  String get enterPasswordToConfirm => 'Ingresa tu contraseña para confirmar:';

  @override
  String get deletePermanently => 'Eliminar definitivamente';

  @override
  String get accountDeletedSuccessfully => 'Cuenta eliminada correctamente';

  @override
  String errorExportingData(String error) {
    return 'Error al exportar datos: $error';
  }

  @override
  String errorDeletingAccount(String error) {
    return 'Error al eliminar cuenta: $error';
  }

  @override
  String get myWellnessData => 'Mis datos de Wellness App';

  @override
  String get errorLoadingData => 'Error cargando datos';

  @override
  String routeNotFound(String route) {
    return 'Ruta no encontrada: $route';
  }

  @override
  String get pleaseEnterEmail => 'Por favor ingresa tu email';

  @override
  String get pleaseEnterValidEmail => 'Por favor ingresa un email válido';

  @override
  String get pleaseEnterPassword => 'Por favor ingresa tu contraseña';

  @override
  String get passwordMinLength =>
      'La contraseña debe tener al menos 8 caracteres';

  @override
  String get passwordMustContainUppercase =>
      'La contraseña debe contener al menos una mayúscula';

  @override
  String get passwordMustContainLowercase =>
      'La contraseña debe contener al menos una minúscula';

  @override
  String get passwordMustContainNumber =>
      'La contraseña debe contener al menos un número';

  @override
  String get pleaseEnterName => 'Por favor ingresa tu nombre';

  @override
  String get nameMinLength => 'El nombre debe tener al menos 2 caracteres';

  @override
  String get nameMaxLength => 'El nombre no puede exceder 50 caracteres';

  @override
  String get nameOnlyLetters => 'El nombre solo puede contener letras';

  @override
  String get pleaseEnterPhone => 'Por favor ingresa tu teléfono';

  @override
  String get pleaseEnterValidPhone => 'Por favor ingresa un teléfono válido';

  @override
  String get pleaseConfirmPassword => 'Por favor confirma tu contraseña';

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden';

  @override
  String get pleaseEnterValidAmount => 'Por favor ingresa un monto válido';

  @override
  String get amountMustBePositive => 'El monto debe ser mayor a cero';

  @override
  String get amountTooLarge =>
      'El monto es demasiado grande (máximo 1,000,000)';

  @override
  String pleaseEnter(String field) {
    return 'Por favor ingresa $field';
  }

  @override
  String mustBeAtLeast(String field, int min) {
    return '$field debe tener al menos $min caracteres';
  }

  @override
  String cannotExceed(String field, int max) {
    return '$field no puede exceder $max caracteres';
  }

  @override
  String get emailHint => 'tu@email.com';

  @override
  String get error => 'Error';

  @override
  String get loading => 'Cargando...';

  @override
  String get language => 'Idioma';

  @override
  String get spanish => 'Español';

  @override
  String get english => 'Inglés';

  @override
  String get settings => 'Configuración';

  @override
  String get settingsDescription => 'Gestiona tus preferencias y cuenta';

  @override
  String get hello => 'Hola';

  @override
  String get howDoYouFeelToday => '¿Cómo te sientes hoy?';

  @override
  String get user => 'Usuario';

  @override
  String memberSince(String date) {
    return 'Miembro desde $date';
  }

  @override
  String get dailyCheckIn => 'Check-in Diario';

  @override
  String get checkIn => 'Check-in';

  @override
  String get newCheckIn => 'Nuevo Check-in';

  @override
  String get checkInSavedSuccessfully => 'Check-in guardado exitosamente';

  @override
  String get errorSavingCheckIn => 'Error al guardar el check-in';

  @override
  String get emotionalState => 'Estado Emocional';

  @override
  String get health => 'Salud';

  @override
  String get finance => 'Finanzas';

  @override
  String get stress => 'Estrés';

  @override
  String get chatWithAI => 'Chat con IA';

  @override
  String get clearChat => 'Limpiar chat';

  @override
  String get add => 'Agregar';

  @override
  String get addExpense => 'Agregar Gasto';

  @override
  String get howWasYourFinancialDay => '¿Cómo estuvo tu día financiero?';

  @override
  String get didYouHaveFinancialWorriesToday =>
      '¿Tuviste preocupaciones financieras hoy?';

  @override
  String get emailLabel => 'Email';

  @override
  String get registrationDate => 'Fecha de registro';

  @override
  String get about => 'Acerca de';

  @override
  String get appVersion => 'Wellness App v1.0.0';

  @override
  String get next => 'Siguiente';

  @override
  String get previous => 'Anterior';

  @override
  String get save => 'Guardar';

  @override
  String get continueButton => 'Continuar';

  @override
  String get back => 'Atrás';

  @override
  String get finish => 'Finalizar';

  @override
  String get amount => 'Monto';

  @override
  String get category => 'Categoría';

  @override
  String get food => 'Alimentación';

  @override
  String get transport => 'Transporte';

  @override
  String get entertainment => 'Entretenimiento';

  @override
  String get housing => 'Vivienda';

  @override
  String get other => 'Otro';

  @override
  String get generateNewInsights => 'Generar nuevos insights';

  @override
  String get generalSummary => 'Resumen General';

  @override
  String get averageMood => 'Ánimo Promedio';

  @override
  String get sleepHours => 'Horas de Sueño';

  @override
  String get stressLevel => 'Nivel de Estrés';

  @override
  String get expenses => 'Gastos';

  @override
  String get last30Days => 'Últimos 30 días';

  @override
  String get average => 'Promedio';

  @override
  String get thisMonth => 'Este mes';

  @override
  String get recentInsights => 'Insights Recientes';

  @override
  String get viewAll => 'Ver todos';

  @override
  String get noInsightsYet => 'Sin insights aún';

  @override
  String get noInsightsMessage =>
      'Registra datos durante algunos días para recibir análisis personalizados';

  @override
  String get chatGreeting => 'Hola, soy tu asistente de bienestar';

  @override
  String get chatDescription =>
      'Pregúntame sobre tus patrones, correlaciones o cualquier aspecto de tu bienestar integral';

  @override
  String get correlations => 'Correlaciones';

  @override
  String get recommendations => 'Recomendaciones';

  @override
  String get now => 'Ahora';

  @override
  String get generating => 'Generando...';

  @override
  String get generateInsights => 'Generar Insights';

  @override
  String get work => 'Trabajo';

  @override
  String get family => 'Familia';

  @override
  String get money => 'Dinero';

  @override
  String get relationships => 'Relaciones';

  @override
  String get time => 'Tiempo';

  @override
  String get future => 'Futuro';

  @override
  String get mainInsight => 'Insight Principal';

  @override
  String get identifiedPatterns => 'Patrones Identificados';

  @override
  String get howDidYouHandleStressToday => '¿Cómo manejaste el estrés hoy?';

  @override
  String get stressLevelTitle => 'Nivel de Estrés';

  @override
  String stressLevelLabel(int level) {
    return 'Nivel de estrés: $level/10';
  }

  @override
  String get stressFactors => 'Factores estresantes:';

  @override
  String minutesAgo(int minutes) {
    return 'Hace ${minutes}m';
  }

  @override
  String hoursAgo(int hours) {
    return 'Hace ${hours}h';
  }

  @override
  String moodLevel(int level) {
    return 'Nivel de ánimo: $level/10';
  }

  @override
  String get predominantEmotions => 'Emociones predominantes:';

  @override
  String get joy => '😊 Alegría';

  @override
  String get sadness => '😢 Tristeza';

  @override
  String get anxiety => '😰 Ansiedad';

  @override
  String get anger => '😡 Enojo';

  @override
  String get calm => '😌 Calma';

  @override
  String get tired => '😴 Cansancio';

  @override
  String get gratitude => '🤗 Gratitud';

  @override
  String get frustration => '😔 Frustración';

  @override
  String get additionalNotes => 'Notas adicionales (opcional)';

  @override
  String get additionalNotesHint =>
      '¿Qué eventos significativos ocurrieron hoy?';

  @override
  String get howDidYouTakeCareOfYourBodyToday =>
      '¿Cómo cuidaste tu cuerpo hoy?';

  @override
  String sleepHoursLabel(String hours) {
    return 'Horas de sueño: ${hours}h';
  }

  @override
  String exerciseMinutes(int minutes) {
    return 'Minutos de ejercicio: $minutes min';
  }

  @override
  String get nutrition => 'Alimentación:';

  @override
  String get healthy => '🥗 Saludable';

  @override
  String get processed => '🍔 Procesada';

  @override
  String get sweets => '🍰 Dulces';

  @override
  String get dailyRecommendation => 'Recomendación del día';

  @override
  String get recordYourCurrentState =>
      'Registra tu estado actual para recibir recomendaciones personalizadas';

  @override
  String get doCheckIn => 'Hacer Check-in';

  @override
  String get writeYourMessage => 'Escribe tu mensaje...';

  @override
  String get todaysExpenses => 'Gastos del día:';

  @override
  String get noExpensesRecordedToday => 'No has registrado gastos hoy';

  @override
  String impact(String impact) {
    return 'Impacto: $impact';
  }

  @override
  String get errorRegistering => 'Error al registrar';

  @override
  String get high => 'Alta';

  @override
  String get medium => 'Media';

  @override
  String get low => 'Baja';

  @override
  String get goals => 'Objetivos';

  @override
  String get habits => 'Hábitos';

  @override
  String get badges => 'Logros';

  @override
  String get myGoals => 'Mis Objetivos';

  @override
  String get myHabits => 'Mis Hábitos';

  @override
  String get myBadges => 'Mis Logros';

  @override
  String get createGoal => 'Crear Objetivo';

  @override
  String get createHabit => 'Crear Hábito';

  @override
  String get goalTitle => 'Título del objetivo';

  @override
  String get habitName => 'Nombre del hábito';

  @override
  String get description => 'Descripción';

  @override
  String get targetValue => 'Valor objetivo';

  @override
  String get unit => 'Unidad';

  @override
  String get frequency => 'Frecuencia';

  @override
  String get daily => 'Diario';

  @override
  String get weekly => 'Semanal';

  @override
  String get monthly => 'Mensual';

  @override
  String get type => 'Tipo';

  @override
  String get sleep => 'Dormir';

  @override
  String get exercise => 'Ejercicio';

  @override
  String get mood => 'Ánimo';

  @override
  String get custom => 'Personalizado';

  @override
  String get meditation => 'Meditación';

  @override
  String get reading => 'Lectura';

  @override
  String get water => 'Agua';

  @override
  String get streak => 'Racha';

  @override
  String get currentStreak => 'Racha actual';

  @override
  String get longestStreak => 'Racha más larga';

  @override
  String get days => 'días';

  @override
  String get complete => 'Completar';

  @override
  String get completed => 'Completado';

  @override
  String get active => 'Activo';

  @override
  String get paused => 'Pausado';

  @override
  String get archived => 'Archivado';

  @override
  String get noGoals => 'No tienes objetivos aún';

  @override
  String get noGoalsMessage =>
      'Crea tu primer objetivo para comenzar tu viaje hacia el bienestar';

  @override
  String get noHabits => 'No tienes hábitos aún';

  @override
  String get noHabitsMessage =>
      'Crea tu primer hábito para construir rutinas saludables';

  @override
  String get noBadges => 'Aún no has ganado logros';

  @override
  String get noBadgesMessage =>
      'Completa objetivos y mantén rachas para ganar logros';

  @override
  String get addGoal => 'Agregar Objetivo';

  @override
  String get addHabit => 'Agregar Hábito';

  @override
  String get editGoal => 'Editar Objetivo';

  @override
  String get editHabit => 'Editar Hábito';

  @override
  String get deleteGoal => 'Eliminar Objetivo';

  @override
  String get deleteHabit => 'Eliminar Hábito';

  @override
  String get deleteGoalConfirmation =>
      '¿Estás seguro de que deseas eliminar este objetivo?';

  @override
  String get deleteHabitConfirmation =>
      '¿Estás seguro de que deseas eliminar este hábito?';

  @override
  String get reminder => 'Recordatorio';

  @override
  String get setReminder => 'Configurar recordatorio';

  @override
  String get reminderTime => 'Hora del recordatorio';

  @override
  String get goalCompleted => '¡Objetivo completado!';

  @override
  String get habitCompleted => '¡Hábito completado!';

  @override
  String streakMilestone(int days) {
    return '¡Racha de $days días!';
  }

  @override
  String get newBadgeEarned => '¡Nuevo logro desbloqueado!';

  @override
  String get hours => 'horas';

  @override
  String get times => 'veces';

  @override
  String get perWeek => 'por semana';

  @override
  String get perMonth => 'por mes';

  @override
  String get routines => 'Rutinas';

  @override
  String get routinesAndExercises => 'Rutinas y Ejercicios';

  @override
  String get breathing => 'Respiración';

  @override
  String get exerciseRoutines => 'Rutinas de Ejercicio';

  @override
  String get stressManagement => 'Manejo del Estrés';

  @override
  String get noRoutinesYet => 'No hay rutinas disponibles aún';

  @override
  String get benefits => 'Beneficios';

  @override
  String get exercises => 'Ejercicios';

  @override
  String get difficulty => 'Dificultad';

  @override
  String get minutes => 'minutos';

  @override
  String get startRoutine => 'Comenzar Rutina';

  @override
  String get routineCompleted => '¡Rutina Completada!';

  @override
  String get routineCompletedSuccessfully =>
      'Has completado la rutina exitosamente';

  @override
  String get errorSavingRoutine => 'Error al guardar la rutina';

  @override
  String get exitRoutine => 'Salir de la Rutina';

  @override
  String get exitRoutineConfirmation =>
      '¿Estás seguro de que deseas salir? Tu progreso no se guardará.';

  @override
  String get exit => 'Salir';

  @override
  String get breathingAndMeditation => 'Respiración y Meditación';

  @override
  String get suggestedRoutines => 'Rutinas Sugeridas';

  @override
  String get basedOnYourCheckIn => 'Basado en tu check-in de hoy';

  @override
  String get completeRoutineFromCheckIn => 'Completar Rutina desde Check-in';

  @override
  String get viewRoutines => 'Ver Rutinas';

  @override
  String get viewAllRoutines => 'Ver Todas las Rutinas';

  @override
  String get exercisesDescription =>
      'Ejercicios guiados de respiración, meditación y más';

  @override
  String get exerciseDisclaimer => 'Aviso Legal';

  @override
  String get exerciseDisclaimerText =>
      'Los ejercicios y técnicas presentados en esta aplicación son de dominio público y han sido obtenidos de fuentes disponibles en internet. Esta aplicación solo proporciona acceso a esta información y no se hace responsable del uso que se le dé a estos ejercicios. Siempre consulte con un profesional de la salud antes de comenzar cualquier rutina de ejercicio o técnica de respiración, especialmente si tiene condiciones médicas preexistentes.';

  @override
  String get enableVoiceInstructions => 'Activar instrucciones de voz';

  @override
  String get disableVoiceInstructions => 'Desactivar instrucciones de voz';

  @override
  String get community => 'Comunidad';

  @override
  String get feed => 'Feed';

  @override
  String get groups => 'Grupos';

  @override
  String get challenges => 'Desafíos';

  @override
  String get delete => 'Eliminar';

  @override
  String get justNow => 'Ahora mismo';

  @override
  String daysAgo(int days) {
    return 'Hace ${days}d';
  }

  @override
  String get members => 'miembros';

  @override
  String get join => 'Unirse';

  @override
  String get leave => 'Salir';

  @override
  String get fitness => 'Fitness';

  @override
  String get mindfulness => 'Mindfulness';

  @override
  String get general => 'General';

  @override
  String daysRemaining(int days) {
    return '$days días restantes';
  }

  @override
  String get target => 'Objetivo';

  @override
  String get yourProgress => 'Tu Progreso';

  @override
  String get joinChallenge => 'Unirse al Desafío';

  @override
  String get leaderboard => 'Clasificación';

  @override
  String get participants => 'participantes';

  @override
  String get shareAchievement => 'Compartir Logro';

  @override
  String get createPost => 'Crear Publicación';

  @override
  String get createGroup => 'Crear Grupo';

  @override
  String get joinGroup => 'Unirse al Grupo';

  @override
  String get leaveGroup => 'Salir del Grupo';

  @override
  String get myGroups => 'Mis Grupos';

  @override
  String get suggestedGroups => 'Grupos Sugeridos';

  @override
  String get noPostsYet => 'Sin publicaciones aún';

  @override
  String get beFirstToPost => '¡Sé el primero en publicar!';

  @override
  String get beFirstToShare => '¡Sé el primero en compartir un logro!';

  @override
  String shareWithGroup(String groupName) {
    return 'Compartir con $groupName';
  }

  @override
  String get whatsOnYourMind => '¿Qué tienes en mente?';

  @override
  String get shareYourProgress =>
      'Comparte tu progreso, logros o pensamientos...';

  @override
  String get contentTooShort => 'El contenido debe tener al menos 3 caracteres';

  @override
  String get imagesComingSoon =>
      'La subida de imágenes estará disponible pronto';

  @override
  String get postCreated => '¡Publicación creada!';

  @override
  String get errorCreatingPost => 'Error al crear la publicación';

  @override
  String get deletePostConfirmation =>
      '¿Estás seguro de que quieres eliminar esta publicación?';

  @override
  String get deletePost => 'Eliminar Publicación';

  @override
  String get chat => 'Chat';

  @override
  String get retry => 'Reintentar';

  @override
  String get noGroupsYet => 'No te has unido a ningún grupo';

  @override
  String get findGroups => 'Encuentra grupos que coincidan con tus metas';

  @override
  String get noChallengesActive => 'Sin desafíos activos';

  @override
  String get checkBackSoon => '¡Vuelve pronto para nuevos desafíos!';

  @override
  String get like => 'Me gusta';

  @override
  String get comment => 'Comentar';

  @override
  String get comments => 'Comentarios';

  @override
  String get writeComment => 'Escribe un comentario...';

  @override
  String get postShared => '¡Logro compartido!';

  @override
  String get groupJoined => '¡Te uniste al grupo!';

  @override
  String get groupLeft => 'Saliste del grupo';

  @override
  String get challengeJoined => '¡Te uniste al desafío!';

  @override
  String get searchGroups => 'Buscar grupos...';

  @override
  String get rank => 'Posición';

  @override
  String get progress => 'Progreso';

  @override
  String get weeklyChallenge => 'Desafío Semanal';

  @override
  String get activeChallenges => 'Desafíos Activos';

  @override
  String get groupChat => 'Chat del Grupo';

  @override
  String get sendMessage => 'Enviar mensaje';

  @override
  String get typeMessage => 'Escribe un mensaje...';

  @override
  String get groupName => 'Nombre del Grupo';

  @override
  String get publicGroup => 'Grupo Público';

  @override
  String get publicGroupDescription =>
      'Los grupos públicos pueden ser encontrados por otros usuarios';

  @override
  String get createChallenge => 'Crear Desafío';

  @override
  String get challengeCreated => '¡Desafío creado!';

  @override
  String get errorCreatingChallenge => 'Error al crear el desafío';

  @override
  String get errorCreatingGroup => 'Error al crear el grupo';

  @override
  String get groupCreated => '¡Grupo creado!';

  @override
  String get steps => 'Pasos';

  @override
  String get savings => 'Ahorros';

  @override
  String get hydration => 'Hidratación';

  @override
  String get welcomeToGroup => '¡Bienvenido al grupo!';

  @override
  String get emergencyMode => 'Modo Crisis/Emergencia';

  @override
  String get emergencyButton => 'Botón de Emergencia';

  @override
  String get emergencyButtonDescription =>
      'Presiona para llamar a emergencias y notificar a tu contacto de emergencia';

  @override
  String get callEmergency => 'Llamar a Emergencias';

  @override
  String get emergencyActionTriggered =>
      'Llamada de emergencia iniciada y SMS enviado a tu contacto de emergencia';

  @override
  String get emergencyActionError =>
      'Error al activar la acción de emergencia. Por favor intenta de nuevo.';

  @override
  String get emergencyResources => 'Recursos de Emergencia';

  @override
  String get nationalSuicidePrevention =>
      'Línea Nacional de Prevención del Suicidio';

  @override
  String get nationalSuicidePreventionDescription =>
      'Línea de ayuda 24/7 para crisis de salud mental';

  @override
  String get crisisTextLine => 'Línea de Texto de Crisis';

  @override
  String get crisisTextLineDescription =>
      'Envía HOME al 741741 para apoyo por texto';

  @override
  String get mentalHealthHotline => 'Línea de Salud Mental';

  @override
  String get mentalHealthHotlineDescription =>
      'Línea de ayuda para salud mental y abuso de sustancias';

  @override
  String get personalizedActionPlan => 'Plan de Acción Personalizado';

  @override
  String get refresh => 'Actualizar';

  @override
  String get noActionPlanAvailable => 'No hay plan de acción disponible';

  @override
  String get errorGeneratingActionPlan => 'Error al generar el plan de acción';

  @override
  String get emergencyContacts => 'Contactos de Emergencia';

  @override
  String get addContact => 'Agregar';

  @override
  String get noEmergencyContacts =>
      'No tienes contactos de emergencia configurados';

  @override
  String get addFirstContact => 'Agregar Primer Contacto';

  @override
  String get addEmergencyContact => 'Agregar Contacto de Emergencia';

  @override
  String get editEmergencyContact => 'Editar Contacto de Emergencia';

  @override
  String get deleteEmergencyContact => 'Eliminar Contacto de Emergencia';

  @override
  String get deleteEmergencyContactConfirmation =>
      '¿Estás seguro de que deseas eliminar este contacto de emergencia?';

  @override
  String get contactNameHint => 'Nombre del contacto';

  @override
  String get phoneNumber => 'Número de Teléfono';

  @override
  String get relationship => 'Relación';

  @override
  String get relationshipHint => 'Ej: Familia, Amigo, Terapeuta';

  @override
  String get setAsPrimary => 'Marcar como principal';

  @override
  String get primary => 'Principal';

  @override
  String get edit => 'Editar';

  @override
  String get errorCallingContact => 'Error al llamar al contacto';

  @override
  String get customEmergencyNumber => 'Número de Emergencia Personalizado';

  @override
  String get customEmergencyNumberDescription =>
      'Puedes configurar un número de emergencia personalizado que se mostrará en el botón principal.';

  @override
  String get addCustomNumber => 'Agregar Número Personalizado';

  @override
  String get configuredNumber => 'Número configurado:';

  @override
  String get enterCustomEmergencyNumber =>
      'Ingresa el número de emergencia que deseas usar. Este número se mostrará en el botón principal de emergencia.';

  @override
  String get customNumberLabel => 'Número de emergencia';

  @override
  String get customNumberHint => '911, 112, etc.';

  @override
  String get removeCustomNumber => 'Eliminar Número Personalizado';

  @override
  String get removeCustomNumberConfirmation =>
      '¿Estás seguro de que deseas eliminar tu número de emergencia personalizado? Se usará el número predeterminado de tu país.';

  @override
  String get personalizedNumber => 'Número personalizado';

  @override
  String get smartReminders => 'Recordatorios Inteligentes';

  @override
  String get smartRemindersDescription =>
      'Recordatorios contextuales basados en tus patrones y estado de bienestar';

  @override
  String get enableSmartReminders => 'Activar Recordatorios Inteligentes';

  @override
  String get contextualReminders => 'Recordatorios Contextuales';

  @override
  String get contextualRemindersDescription =>
      'Recordatorios después de días estresantes o cuando detectamos patrones';

  @override
  String get hydrationReminders => 'Recordatorios de Hidratación';

  @override
  String get hydrationRemindersDescription =>
      'Recibe recordatorios cada 2 horas para mantenerte hidratado';

  @override
  String get restReminders => 'Recordatorios de Descanso';

  @override
  String get restRemindersDescription =>
      'Recordatorios para relajarte y prepararte para descansar';

  @override
  String get patternBasedReminders => 'Recordatorios Basados en Patrones';

  @override
  String get patternBasedRemindersDescription =>
      'Recordatorios basados en patrones detectados en tus datos';

  @override
  String get remindersEnabled => 'Recordatorios activados';

  @override
  String get remindersDisabled => 'Recordatorios desactivados';

  @override
  String get riskAlerts => 'Alertas de Riesgo';

  @override
  String get riskAlertsDescription =>
      'Envía alertas automáticas a tu contacto de emergencia cuando se detecten factores de riesgo (estrés extremo, ánimo muy bajo, etc.)';

  @override
  String get enableRiskAlerts => 'Activar Alertas de Riesgo';

  @override
  String get riskAlertSent =>
      'Alerta de riesgo enviada a tu contacto de emergencia';

  @override
  String get noEmergencyContactConfigured =>
      'No hay contacto de emergencia configurado. Configura uno en la página de emergencias para recibir alertas.';

  @override
  String get backgroundNotifications => 'Notificaciones en Segundo Plano';

  @override
  String get backgroundNotificationsDescription =>
      'Configura los permisos para que las notificaciones funcionen cuando la app está cerrada';

  @override
  String get allPermissionsGranted => 'Todos los permisos concedidos';

  @override
  String get notificationsWillWorkInBackground =>
      'Las notificaciones funcionarán aunque la app esté cerrada';

  @override
  String get exactAlarmPermission => 'Permiso de Alarmas Exactas';

  @override
  String get exactAlarmPermissionDescription =>
      'Requerido para notificaciones a horas exactas';

  @override
  String get permissionRequested =>
      'Permiso solicitado. Por favor concédelo en configuración si se te solicita.';

  @override
  String get enable => 'Activar';

  @override
  String get batteryOptimization => 'Optimización de Batería';

  @override
  String get batteryOptimizationDescription =>
      'Desactiva la optimización de batería para que las notificaciones no sean bloqueadas';

  @override
  String get configure => 'Configurar';

  @override
  String get welcomeToWellness => 'Bienvenido a Wellness App';

  @override
  String get welcomeSubtitle => 'Tu viaje hacia el bienestar integral';

  @override
  String get emotionalWellness => 'Bienestar Emocional';

  @override
  String get emotionalWellnessDescription =>
      'Registra tus emociones diarias y mantén un seguimiento de tu estado de ánimo para entender mejor tus patrones emocionales.';

  @override
  String get physicalWellness => 'Bienestar Físico';

  @override
  String get physicalWellnessDescription =>
      'Monitorea tu sueño, ejercicio y alimentación para mantener un estilo de vida saludable y equilibrado.';

  @override
  String get financialWellness => 'Bienestar Financiero';

  @override
  String get financialWellnessDescription =>
      'Lleva un registro de tus gastos y preocupaciones financieras para tener mayor control y tranquilidad económica.';

  @override
  String get stressManagementDescription =>
      'Identifica tus factores estresantes y aprende técnicas para manejarlos de manera efectiva.';

  @override
  String get getStarted => 'Comenzar';

  @override
  String get skip => 'Omitir';

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String get noNotifications => 'No hay notificaciones';

  @override
  String get markAllAsRead => 'Marcar todas como leídas';

  @override
  String get allNotificationsMarkedAsRead =>
      'Todas las notificaciones marcadas como leídas';
}
