// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Bluty';

  @override
  String get loginTagline => 'Tu edificio, a un toque.';

  @override
  String get loginTitle => 'Inicia sesión';

  @override
  String get loginSubtitle =>
      'Usa el teléfono que registró la administración de tu edificio.';

  @override
  String get phoneLabel => 'Teléfono';

  @override
  String get phoneHint => '412 123 4567';

  @override
  String get countryCode => 'Código de país';

  @override
  String get countrySearch => 'Buscar país';

  @override
  String get loginBindingInfo => 'Tu cuenta quedará vinculada a este teléfono.';

  @override
  String get loginButton => 'Continuar';

  @override
  String get loginErrorInvalidPhone => 'Ese número no es válido.';

  @override
  String get loginErrorNotRegistered =>
      'Este número no tiene acceso a ningún edificio. Pídele a la administración que te agregue.';

  @override
  String get loginErrorDeviceMismatch =>
      'Tu cuenta está activa en otro teléfono. Pídele a la administración que lo libere para usar este.';

  @override
  String get loginErrorTooManyAttempts =>
      'Demasiados intentos. Espera un minuto e intenta de nuevo.';

  @override
  String get loginErrorOffline =>
      'No hay conexión con el servidor. Revisa tu internet.';

  @override
  String get loginErrorUnknown => 'No se pudo entrar. Intenta de nuevo.';

  @override
  String get signedOutExpired => 'Tu sesión terminó. Vuelve a entrar.';

  @override
  String get signedOutDeviceReleased =>
      'La administración liberó este teléfono. Vuelve a entrar para vincularlo.';

  @override
  String get signedOutNotRegistered => 'Ya no tienes acceso a ningún edificio.';

  @override
  String get greetingMorning => 'Buenos días,';

  @override
  String get greetingAfternoon => 'Buenas tardes,';

  @override
  String get greetingEvening => 'Buenas noches,';

  @override
  String get activeContract => 'Contrato activo';

  @override
  String changeContract(int count) {
    return 'Cambiar contrato · $count contratos';
  }

  @override
  String get myContracts => 'Mis contratos';

  @override
  String get myContractsSubtitle => 'Elige cuál quieres ver';

  @override
  String get contractsBluetoothHint =>
      'Con Bluetooth puedes abrir en cualquiera de tus contratos: la app detecta en cuál estás.';

  @override
  String get back => 'Volver';

  @override
  String get myUnit => 'Mi unidad';

  @override
  String get myUnitSubtitle => 'Usuarios y registro de accesos';

  @override
  String get unitUsers => 'Usuarios';

  @override
  String get accessLog => 'Registro de accesos';

  @override
  String get memberAccesses => 'Accesos';

  @override
  String filterAll(int count) {
    return 'Todos · $count';
  }

  @override
  String get filterSecondaries => 'Secundarios';

  @override
  String get filterEmployees => 'Empleados';

  @override
  String memberYou(String name) {
    return '$name (tú)';
  }

  @override
  String get unitOffline => 'Sin conexión. Mi unidad necesita internet.';

  @override
  String get unitNotAllowed => 'Ya no puedes administrar esta unidad.';

  @override
  String get unitError => 'No se pudo cargar la unidad.';

  @override
  String get weekdayMon => 'Lun';

  @override
  String get weekdayTue => 'Mar';

  @override
  String get weekdayWed => 'Mié';

  @override
  String get weekdayThu => 'Jue';

  @override
  String get weekdayFri => 'Vie';

  @override
  String get weekdaySat => 'Sáb';

  @override
  String get weekdaySun => 'Dom';

  @override
  String get addUser => 'Agregar usuario';

  @override
  String get lookupExisting => 'Ya usa Bluty: se agregará con su nombre';

  @override
  String get lookupNew => 'Aún no usa Bluty: escribe su nombre';

  @override
  String get fullNameLabel => 'Nombre completo';

  @override
  String get lookupAlreadyInUnit => 'Ya está en esta unidad';

  @override
  String get roleLabel => 'Rol';

  @override
  String get scheduleLabel => 'Horario';

  @override
  String get scheduleAlways => 'Siempre';

  @override
  String get scheduleScheduled => 'Por horario';

  @override
  String slotsSecondary(int left, int max) {
    return 'Secundarios disponibles: $left de $max';
  }

  @override
  String slotsEmployee(int left, int max) {
    return 'Empleados disponibles: $left de $max';
  }

  @override
  String get addToUnit => 'Agregar a la unidad';

  @override
  String get addScheduleWindow => 'Agregar horario';

  @override
  String get removeWindow => 'Quitar';

  @override
  String get scheduleDays => 'Días';

  @override
  String get scheduleFrom => 'Desde';

  @override
  String get scheduleTo => 'Hasta';

  @override
  String get save => 'Guardar';

  @override
  String get scheduleNoDays => 'Elige al menos un día';

  @override
  String get scheduleEndBeforeStart =>
      'La hora de fin debe ser después de la de inicio';

  @override
  String get scheduleEmpty => 'Agrega al menos un horario';

  @override
  String get addLimitReached => 'No quedan cupos para ese rol';

  @override
  String get addInvalidPhone => 'Revisa el número';

  @override
  String get addFullNameRequired => 'Escribe su nombre';

  @override
  String get addInvalidSchedule => 'Revisa el horario';

  @override
  String get addTooManyLookups => 'Demasiadas búsquedas. Prueba en un rato.';

  @override
  String get addOffline => 'Sin conexión. Inténtalo de nuevo.';

  @override
  String get addError => 'No se pudo agregar. Inténtalo de nuevo.';

  @override
  String get myProfile => 'Mi perfil';

  @override
  String get myProfileSubtitle => 'Huella / Face ID, idioma y sesión';

  @override
  String get biometrics => 'Huella / Face ID para abrir';

  @override
  String get biometricsSubtitle => 'Pide tu huella antes de cada apertura';

  @override
  String get biometricsUnavailable =>
      'Tu teléfono no tiene huella ni Face ID configurados';

  @override
  String get biometricsReason =>
      'Confirma que eres tú para cambiar este ajuste';

  @override
  String get language => 'Idioma';

  @override
  String get appearance => 'Apariencia';

  @override
  String get appearanceSystem => 'Sistema';

  @override
  String get appearanceLight => 'Claro';

  @override
  String get appearanceDark => 'Oscuro';

  @override
  String get boundPhone => 'Teléfono vinculado';

  @override
  String boundPhoneSince(String name, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$name · desde el $dateString';
  }

  @override
  String boundPhoneSinceUnnamed(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Desde el $dateString';
  }

  @override
  String get contractChangeError =>
      'No se pudo cambiar el contrato. Inténtalo de nuevo.';

  @override
  String dataValid(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Datos al día · válidos $days días más sin internet',
      one: 'Datos al día · válidos 1 día más sin internet',
      zero: 'Datos al día · válidos menos de un día más sin internet',
    );
    return '$_temp0';
  }

  @override
  String dataExpiring(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tus datos vencen en $days días',
      one: 'Tus datos vencen en 1 día',
      zero: 'Tus datos vencen en menos de un día',
    );
    return '$_temp0';
  }

  @override
  String get dataExpiringBody =>
      'Actualízalos con internet para seguir abriendo por Bluetooth.';

  @override
  String get dataExpiredTitle => 'Tus datos vencieron';

  @override
  String dataExpiredBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Hace $days días que no te conectas. Conéctate a internet para volver a abrir por Bluetooth.',
      one: 'Hace 1 día que no te conectas. Conéctate a internet para volver a abrir por Bluetooth.',
    );
    return '$_temp0';
  }

  @override
  String get updateNow => 'Actualizar ahora';

  @override
  String get updateFailed => 'No se pudo actualizar. Revisa tu conexión.';

  @override
  String get noUnits => 'No perteneces a ninguna unidad.';

  @override
  String get suspended => 'Suspendido';

  @override
  String get rolePrimary => 'Principal';

  @override
  String get roleSecondary => 'Secundario';

  @override
  String get roleEmployee => 'Empleado';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get retry => 'Reintentar';

  @override
  String get profileError => 'No se pudo cargar tu información.';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabOpen => 'Abrir';

  @override
  String get openTitle => 'Abrir';

  @override
  String get openEnter => 'Entrar';

  @override
  String get openLeave => 'Salir';

  @override
  String get openSearchHint => 'Busca los accesos cercanos';

  @override
  String get openUnavailable => 'No disponible sin actualizar';

  @override
  String get byBluetooth => 'Por Bluetooth';

  @override
  String get openByInternet => 'Abrir por internet';

  @override
  String get bluetoothNeededTitle => 'Activa el Bluetooth';

  @override
  String get bluetoothNeededBody =>
      'Bluty lo usa para hablar con la puerta, incluso sin internet. Solo busca dispositivos de tus edificios.';

  @override
  String get bluetoothNeededAction => 'Activar Bluetooth';

  @override
  String get bluetoothNeededHint =>
      'Si negaste el permiso, el botón abre los ajustes del teléfono.';

  @override
  String get bluetoothUnsupported =>
      'Este teléfono no tiene Bluetooth LE: puede abrir por internet.';

  @override
  String get searchNameOrPhone => 'Nombre o teléfono';

  @override
  String get filterAccesses => 'Filtrar accesos';

  @override
  String get clearFilters => 'Limpiar';

  @override
  String get datesLabel => 'Fechas';

  @override
  String accessDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get directionLabel => 'Sentido';

  @override
  String get directionAll => 'Todos';

  @override
  String get directionEntries => 'Entradas';

  @override
  String get directionExits => 'Salidas';

  @override
  String get resultLabel => 'Resultado';

  @override
  String get resultAll => 'Todos';

  @override
  String get resultGranted => 'Abiertas';

  @override
  String get resultDenied => 'Denegadas';

  @override
  String get resultFailed => 'Fallidas';

  @override
  String get gateLabel => 'Puerta';

  @override
  String get allGates => 'Todas las puertas';

  @override
  String get applyFilters => 'Aplicar filtros';

  @override
  String get dayToday => 'Hoy';

  @override
  String get dayYesterday => 'Ayer';

  @override
  String dayHeader(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String accessTime(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$timeString';
  }

  @override
  String accessWhenToday(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Hoy, $timeString';
  }

  @override
  String accessWhenYesterday(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Ayer, $timeString';
  }

  @override
  String accessWhen(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString, $timeString';
  }

  @override
  String get directionEntry => 'Entrada';

  @override
  String get directionExit => 'Salida';

  @override
  String get channelBluetooth => 'Bluetooth';

  @override
  String get channelInternet => 'Internet';

  @override
  String get accessGranted => 'Abierto';

  @override
  String get accessDenied => 'Denegado';

  @override
  String get accessFailed => 'Fallido';

  @override
  String get accessUnknown => 'Desconocido';

  @override
  String get reasonGateNotInContract => 'La puerta no es del edificio';

  @override
  String get reasonMembershipDeleted => 'Ya no está en la unidad';

  @override
  String get reasonMembershipNotYetValid => 'Su acceso aún no empieza';

  @override
  String get reasonMembershipExpired => 'Su acceso venció';

  @override
  String get reasonInvalidChannel => 'Vía no permitida';

  @override
  String get reasonInvalidRole => 'Rol sin acceso';

  @override
  String get reasonInvalidScheduleMode => 'Horario no válido';

  @override
  String get reasonMembershipSuspended => 'Usuario suspendido';

  @override
  String get reasonServiceRestricted => 'Apertura restringida';

  @override
  String get reasonGateRestricted => 'Puerta restringida';

  @override
  String get reasonOutsideSchedule => 'Fuera de su horario';

  @override
  String get reasonSyncExpired => 'Datos vencidos';

  @override
  String get reasonBluetoothFailed => 'No conectó por Bluetooth';

  @override
  String get reasonControllerRejected => 'La puerta lo rechazó';

  @override
  String get reasonTimeout => 'Sin respuesta';

  @override
  String get reasonActuatorUnreachable =>
      'El actuador de la puerta no respondió';

  @override
  String get reasonActuatorRejected => 'El actuador de la puerta lo rechazó';

  @override
  String get reasonUnknownTimeZone => 'Zona horaria no reconocida';

  @override
  String get reasonNotInSyncedData => 'Faltaban datos en la app';

  @override
  String get reasonMissingKey => 'Faltaba la clave de la puerta';

  @override
  String get reasonInvalidKey => 'Clave de la puerta no válida';

  @override
  String get detailPerson => 'Persona';

  @override
  String get detailChannel => 'Vía';

  @override
  String get detailWhen => 'Fecha y hora';

  @override
  String get close => 'Cerrar';

  @override
  String get noAccesses => 'Aún no hay accesos.';

  @override
  String get noAccessesFiltered => 'No hay accesos con estos filtros.';

  @override
  String get accessesMoreError => 'No se pudieron cargar más.';

  @override
  String get accessesRefreshError => 'No se pudo actualizar el registro.';

  @override
  String get editUser => 'Editar usuario';

  @override
  String get scheduleEmptyKeepsSaved =>
      'Agrega al menos un horario. Mientras tanto sigue el horario guardado.';

  @override
  String memberPhoneRole(String phone, String role) {
    return '$phone · $role';
  }

  @override
  String get suspendUser => 'Suspender';

  @override
  String get reactivateUser => 'Reactivar';

  @override
  String get removeUser => 'Eliminar';

  @override
  String removeUserTitle(String name) {
    return '¿Eliminar a $name?';
  }

  @override
  String get removeUserBody => 'Ya no podrá abrir las puertas de la unidad.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get suspendedByAdministration => 'Suspendido por la administración';

  @override
  String get restrictedByAdministration => 'Restringido por la administración';

  @override
  String get remoteOpen => 'Apertura por internet';

  @override
  String get bleOpen => 'Apertura por Bluetooth';

  @override
  String get gatesSection => 'Puertas';

  @override
  String get openingSection => 'Formas de abrir';

  @override
  String get accessesError => 'No se pudieron cargar sus accesos.';

  @override
  String get noGates => 'El edificio aún no tiene puertas.';

  @override
  String get editSetByAdministration =>
      'Esto lo definió la administración; solo ella puede cambiarlo.';

  @override
  String get editNotManageable =>
      'A los principales solo los gestiona la administración.';

  @override
  String get editOutOfDate => 'Ya había cambiado. Vuelve y prueba de nuevo.';

  @override
  String get editNotFound => 'Ya no está en la unidad.';

  @override
  String get editError => 'No se pudo guardar el cambio. Inténtalo de nuevo.';

  @override
  String get scanSearching => 'Buscando accesos cercanos…';

  @override
  String get scanGetCloser => 'Acércate a la entrada';

  @override
  String scanFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accesos cerca de ti',
      one: '1 acceso cerca de ti',
      zero: 'Ningún acceso disponible cerca',
    );
    return '$_temp0';
  }

  @override
  String get scanSearchAgain => 'Buscar de nuevo';

  @override
  String get scanOnlyDetected => 'Solo accesos de controladores detectados';

  @override
  String get scanNoneTitle => 'No hay accesos cerca';

  @override
  String get scanNoneBody =>
      'No encontramos controladores de tus contratos. Acércate a la entrada e inténtalo de nuevo.';

  @override
  String get signalStrong => 'señal fuerte';

  @override
  String get signalMedium => 'señal media';

  @override
  String get signalWeak => 'señal débil';

  @override
  String get gateEntry => 'Entrada';

  @override
  String get gateExit => 'Salida';

  @override
  String get gateTypeVehicle => 'Vehicular';

  @override
  String get gateTypePedestrian => 'Peatonal';

  @override
  String get openGate => 'Abrir';

  @override
  String get deniedRestrictedByBuilding => 'Restringido por el edificio';

  @override
  String get deniedRestrictedForUnit => 'Restringido para tu unidad';

  @override
  String get deniedRestrictedForYou => 'Restringido para ti';

  @override
  String get deniedRestricted => 'Restringido';

  @override
  String get deniedBluetoothRestricted => 'Apertura por Bluetooth restringida';

  @override
  String get deniedSuspended => 'Acceso suspendido';

  @override
  String get deniedOutsideSchedule => 'Fuera de tu horario';

  @override
  String get deniedSyncExpired => 'Actualiza tus datos para abrir';

  @override
  String get deniedUpdateApp => 'Actualiza la app para abrir';

  @override
  String get deniedNoAccess => 'Sin acceso';

  @override
  String get simulateControllers => 'Simular controladores';

  @override
  String get simulateControllersHint =>
      'Solo en dev: abre sin un controlador real';

  @override
  String get openingConnecting => 'Conectando…';

  @override
  String get openingKeepClose => 'Mantén el teléfono cerca del portón';

  @override
  String get openingStepFound => 'Controlador encontrado';

  @override
  String get openingStepConnecting => 'Conectando por Bluetooth';

  @override
  String get openingStepVerifying => 'Verificando acceso';

  @override
  String get openingWorksOffline => 'Funciona sin internet';

  @override
  String get openingBiometricReason => 'Confirma que eres tú para abrir';

  @override
  String get openedTitle => '¡Puerta abierta!';

  @override
  String openedToday(String contract, String time) {
    return '$contract · hoy $time';
  }

  @override
  String get openedByBluetooth => 'Abierto por Bluetooth';

  @override
  String get openedDone => 'Listo';

  @override
  String get backHome => 'Volver al inicio';

  @override
  String get deniedScheduleTitle => 'Fuera de tu horario';

  @override
  String deniedScheduleToday(String time) {
    return 'Podrás abrir esta puerta de nuevo hoy a las $time.';
  }

  @override
  String deniedScheduleTomorrow(String time) {
    return 'Podrás abrir esta puerta de nuevo mañana a las $time.';
  }

  @override
  String deniedScheduleOn(String day, String time) {
    return 'Podrás abrir esta puerta de nuevo el $day a las $time.';
  }

  @override
  String get deniedScheduleNone => 'No tienes horarios para abrir esta puerta.';

  @override
  String get yourSchedule => 'TU HORARIO';

  @override
  String get deniedSuspendedTitle => 'Acceso suspendido';

  @override
  String deniedSuspendedBody(String unit) {
    return 'Tu acceso en $unit está suspendido. Para reactivarlo, habla con la administración del edificio.';
  }

  @override
  String get deniedRestrictedTitle => 'Puerta restringida';

  @override
  String get deniedRestrictedBuildingBody =>
      'La administración del edificio restringió esta puerta.';

  @override
  String get deniedRestrictedUnitBody =>
      'La administración del edificio restringió esta puerta para tu unidad.';

  @override
  String get deniedRestrictedYouBody => 'Esta puerta está restringida para ti.';

  @override
  String get deniedBluetoothBody => 'Tu acceso no permite abrir por Bluetooth.';

  @override
  String get deniedRestrictedWho =>
      'Quién puede cambiarlo: la administración (si lo restringió el titular de tu unidad, él).';

  @override
  String get deniedGenericTitle => 'No puedes abrir esta puerta';

  @override
  String get failedTitle => 'No se pudo abrir';

  @override
  String get failedNotConnected =>
      'No pudimos conectar con el controlador. Acércate al portón e inténtalo de nuevo.';

  @override
  String get failedNoAnswer =>
      'El controlador no respondió. Puede que el portón se haya abierto igual: revisa antes de intentar de nuevo.';

  @override
  String get failedRejected =>
      'El controlador rechazó la apertura. Actualiza tus datos e inténtalo de nuevo.';

  @override
  String get openInternetHint => 'Elige la puerta a abrir';

  @override
  String get byInternet => 'Por internet';

  @override
  String get remoteGatesNone =>
      'Aún no hay puertas para abrir. Actualiza tus datos con internet.';

  @override
  String get remoteGatesGreyHint =>
      'Las puertas en gris parecen bloqueadas: se confirma al abrir.';

  @override
  String get deniedInternetRestricted => 'Apertura por internet restringida';

  @override
  String get remoteOpeningWaiting => 'Abriendo…';

  @override
  String get remoteOpeningWaitingBody =>
      'Esperando la respuesta del portón. Puede tardar unos segundos.';

  @override
  String get openedByInternet => 'Abierto por internet';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get openOverBluetooth => 'Abrir por Bluetooth';

  @override
  String get remoteDeniedNotInContract =>
      'Esta puerta ya no es de tu contrato.';

  @override
  String get remoteDeniedDeleted => 'Tu acceso a este edificio fue eliminado.';

  @override
  String get remoteDeniedSuspended =>
      'Tu acceso está suspendido. Para reactivarlo, habla con la administración del edificio.';

  @override
  String get remoteDeniedNotYetValid => 'Tu acceso todavía no ha comenzado.';

  @override
  String get remoteDeniedExpired =>
      'Tu acceso venció. Habla con la administración del edificio.';

  @override
  String get remoteDeniedChannel =>
      'Esta puerta no se puede abrir por internet.';

  @override
  String get remoteDeniedInternetBody =>
      'Tu acceso no permite abrir por internet.';

  @override
  String get remoteDeniedGateRestricted =>
      'Esta puerta está restringida para ti en este momento.';

  @override
  String get remoteDeniedOutsideSchedule =>
      'Estás fuera de tu horario para esta puerta.';

  @override
  String get remoteDeniedOther =>
      'Las reglas del edificio no lo permiten en este momento.';

  @override
  String get remoteOfflineControllerTitle => 'El portón no está conectado';

  @override
  String get remoteOfflineControllerBody =>
      'Su controlador no está en línea ahora. Si estás cerca del portón, ábrelo por Bluetooth.';

  @override
  String get remoteFailedTimeout =>
      'El portón no respondió a tiempo. Puede que se haya abierto igual: revisa antes de intentar de nuevo.';

  @override
  String get remoteFailedUnreachable =>
      'El controlador no pudo comunicarse con el actuador de la puerta. Inténtalo de nuevo o avisa a la administración.';

  @override
  String get remoteFailedRejected =>
      'El actuador de la puerta rechazó la apertura. Inténtalo de nuevo o avisa a la administración.';

  @override
  String get remoteFailedUnknown =>
      'No pudimos confirmar qué pasó. Revisa el portón antes de intentar de nuevo.';

  @override
  String get remoteOfflineTitle => 'Necesitas internet';

  @override
  String get remoteOfflineBody =>
      'No pudimos conectar con el servidor. Conéctate y reintenta, o ábrelo por Bluetooth si estás cerca del portón.';

  @override
  String get remoteErrorTitle => 'No se pudo enviar la apertura';

  @override
  String get remoteErrorMembership =>
      'Este acceso ya no es tuyo. Actualiza tus datos.';

  @override
  String get remoteErrorGate =>
      'Esta puerta ya no existe en tu contrato. Actualiza tus datos.';

  @override
  String get remoteErrorDevice =>
      'Tu cuenta ahora está vinculada a otro teléfono. Vuelve a iniciar sesión en este para usarlo.';

  @override
  String get remoteErrorEventId =>
      'Algo salió mal con este intento. Inténtalo de nuevo.';

  @override
  String get remoteErrorTooMany =>
      'Demasiados intentos en poco tiempo. Espera un minuto y reintenta.';

  @override
  String get remoteErrorUnexpected =>
      'Algo salió mal. Reintenta en un momento.';
}
