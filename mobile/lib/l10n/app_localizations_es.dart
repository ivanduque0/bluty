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
  String get loginTitle => 'Entra con tu teléfono';

  @override
  String get loginSubtitle =>
      'El número con el que la administración de tu edificio te registró.';

  @override
  String get phoneLabel => 'Teléfono';

  @override
  String get phoneHint => '0412-123-4567';

  @override
  String get loginButton => 'Entrar';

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
  String homeGreeting(String name) {
    return 'Hola, $name';
  }

  @override
  String get myUnits => 'Mis unidades';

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
  String get logs => 'Logs';
}
