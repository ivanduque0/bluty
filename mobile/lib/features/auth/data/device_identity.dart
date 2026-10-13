import 'dart:io';

import 'package:android_id/android_id.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

/// Which phone this is, for the login that is bound to one device (ADR-0007).
@lazySingleton
class DeviceIdentity {
  DeviceIdentity(this._androidId, this._deviceInfo, this._storage);

  final AndroidId _androidId;
  final DeviceInfoPlugin _deviceInfo;
  final FlutterSecureStorage _storage;
  String? _cached;

  static const _iosIdKey = 'device_identifier';

  /// ANDROID_ID on Android (survives reinstalls). On iOS a UUID generated once
  /// and kept in the Keychain, which also survives reinstalls
  /// (identifierForVendor doesn't).
  Future<String> get identifier async {
    if (_cached != null) return _cached!;
    if (Platform.isAndroid) {
      final id = await _androidId.getId();
      if (id == null || id.length < 8) {
        throw StateError('This Android device has no usable ANDROID_ID');
      }
      return _cached = id;
    }
    final stored = await _storage.read(key: _iosIdKey);
    if (stored != null) return _cached = stored;
    final created = const Uuid().v4();
    await _storage.write(
      key: _iosIdKey,
      value: created,
      // Kept when the app is deleted and reinstalled, never synced to other
      // devices.
      iOptions: const IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
    );
    return _cached = created;
  }

  /// "android" or "ios", as the API expects it.
  String get platform => Platform.isAndroid ? 'android' : 'ios';

  /// Shown in the CMS so staff recognise the phone, e.g. "Pixel 8" or "iPhone".
  Future<String?> get name async {
    if (Platform.isAndroid) {
      final info = await _deviceInfo.androidInfo;
      return '${info.manufacturer} ${info.model}';
    }
    final info = await _deviceInfo.iosInfo;
    return info.name;
  }
}
