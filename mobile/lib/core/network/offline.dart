import 'package:dio/dio.dart';

extension DioOffline on DioException {
  /// The request never reached the server (no network, or it timed out).
  bool get isOffline => switch (type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.sendTimeout => true,
    _ => false,
  };
}
