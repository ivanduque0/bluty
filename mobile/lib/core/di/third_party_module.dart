import 'package:android_id/android_id.dart';
import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/core/config/app_config.dart';
import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/core/network/auth_interceptor.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/local_auth.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Registrations for classes the app doesn't own.
@module
abstract class ThirdPartyModule {
  @lazySingleton
  AppConfig get config => AppConfig.fromEnvironment();

  /// Logs kept in memory only, shown in the in-app viewer in dev builds.
  @lazySingleton
  Talker get talker => TalkerFlutter.init();

  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  @lazySingleton
  DeviceInfoPlugin get deviceInfo => DeviceInfoPlugin();

  @lazySingleton
  AndroidId get androidId => const AndroidId();

  /// The fingerprint / Face ID prompt.
  @lazySingleton
  LocalAuthentication get localAuth => LocalAuthentication();

  /// Tells when the network comes back, to sync then.
  @lazySingleton
  Connectivity get connectivity => Connectivity();

  /// The API client: every request carries the access token, renewed when it
  /// expires.
  @lazySingleton
  Dio dio(AppConfig config, AuthInterceptor auth, Talker talker) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.apiUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );
    dio.interceptors.add(auth);
    if (config.hasDebugTools) {
      dio.interceptors.add(
        TalkerDioLogger(
          talker: talker,
          settings: const TalkerDioLoggerSettings(
            // Tokens never reach the logs.
            hiddenHeaders: {'authorization'},
            printRequestData: false,
            printResponseData: false,
          ),
        ),
      );
    }
    return dio;
  }

  @lazySingleton
  BlutyApi api(Dio dio) => BlutyApi(dio);

  /// The synced data, in the app's documents folder (`bluty.sqlite`).
  @lazySingleton
  AppDatabase database() => AppDatabase(driftDatabase(name: 'bluty'));
}
