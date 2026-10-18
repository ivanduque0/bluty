import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// The controllers' keys for the Bluetooth challenge–response (ADR-0004), in
/// the Keychain (iOS) / Keystore (Android): never in the local database,
/// never in the logs.
@lazySingleton
class ControllerSecretStore {
  ControllerSecretStore(this._storage);

  final FlutterSecureStorage _storage;

  static const _prefix = 'controller_secret_';

  Future<String?> read(String controllerId) =>
      _storage.read(key: '$_prefix$controllerId');

  /// Leaves exactly [secrets] (controller id → secret): the ones of
  /// controllers no longer synced are deleted.
  Future<void> replaceAll(Map<String, String> secrets) async {
    for (final key in await _keys()) {
      if (!secrets.containsKey(key.substring(_prefix.length))) {
        await _storage.delete(key: key);
      }
    }
    for (final MapEntry(key: id, value: secret) in secrets.entries) {
      await _storage.write(key: '$_prefix$id', value: secret);
    }
  }

  /// Forgets every secret; the session's tokens stay.
  Future<void> clear() async {
    for (final key in await _keys()) {
      await _storage.delete(key: key);
    }
  }

  /// A copy: the callers delete while they go through it.
  Future<List<String>> _keys() async => (await _storage.readAll()).keys
      .where((key) => key.startsWith(_prefix))
      .toList();
}
