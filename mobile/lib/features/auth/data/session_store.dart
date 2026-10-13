import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Why the app has no session.
enum SignedOutReason {
  /// Never logged in, or logged out from the app.
  none,

  /// The session expired or was revoked (e.g. a password-less login elsewhere).
  expired,

  /// The CMS released this phone, or the number is now bound to another one.
  deviceReleased,

  /// The person no longer belongs to any unit.
  notRegistered,
}

/// The app's tokens, in the Keychain (iOS) / Keystore (Android), never in plain
/// storage. Also tells the app when the session ends, so it can go back to the
/// login screen.
@lazySingleton
class SessionStore {
  SessionStore(this._storage);

  final FlutterSecureStorage _storage;
  final _signedOut = StreamController<SignedOutReason>.broadcast();

  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  /// Emits whenever the session ends, with why.
  Stream<SignedOutReason> get signedOut => _signedOut.stream;

  Future<String?> get accessToken => _storage.read(key: _accessKey);

  Future<String?> get refreshToken => _storage.read(key: _refreshKey);

  Future<bool> get hasSession async => (await refreshToken) != null;

  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessKey, value: accessToken);
    await _storage.write(key: _refreshKey, value: refreshToken);
  }

  /// Forgets the tokens and tells the app why.
  Future<void> clear(SignedOutReason reason) async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    _signedOut.add(reason);
  }
}
