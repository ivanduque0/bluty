import 'dart:convert';
import 'dart:typed_data';

import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:flutter_test/flutter_test.dart';

/// Reference values computed apart (Python's hmac / hashlib), so the test
/// doesn't trust the code it checks.
const _secret = 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8';
final _key = Uint8List.fromList(List.generate(32, (i) => i));
final _nonce = Uint8List.fromList(List.generate(16, (i) => 100 + i));

Uint8List _hex(String hex) => Uint8List.fromList([
  for (var i = 0; i < hex.length; i += 2)
    int.parse(hex.substring(i, i + 2), radix: 16),
]);

final _command = OpeningCommand(
  gateId: 'g1',
  membershipId: 'm1',
  deviceIdentifier: '9774d56d682e549c',
  direction: OpenDirection.entry,
  occurredAt: DateTime.fromMillisecondsSinceEpoch(1792473066221, isUtc: true),
  eventId: 'e1',
);

void main() {
  test('the key is the unpadded base64url secret, decoded: 32 bytes', () {
    expect(controllerKey(_secret), _key);
  });

  test('the command: version, the JSON body, and the HMAC over nonce, '
      'version and body', () {
    final bytes = encodeCommand(_command, nonce: _nonce, key: _key);

    expect(bytes.first, 0x01);
    final body = utf8.decode(bytes.sublist(1, bytes.length - 32));
    expect(jsonDecode(body), {
      'gateId': 'g1',
      'membershipId': 'm1',
      'deviceIdentifier': '9774d56d682e549c',
      'direction': 'entry',
      'occurredAt': 1792473066221,
      'eventId': 'e1',
    });
    expect(
      body,
      '{"gateId":"g1","membershipId":"m1","deviceIdentifier":'
      '"9774d56d682e549c","direction":"entry","occurredAt":1792473066221,'
      '"eventId":"e1"}',
    );
    expect(
      bytes.sublist(bytes.length - 32),
      _hex('187ec27341c0ae25e88b95031bca4d344bef9538654af2e8298d2ba194163d07'),
    );
  });

  test('leaving: "exit"', () {
    final bytes = encodeCommand(
      OpeningCommand(
        gateId: 'g1',
        membershipId: 'm1',
        deviceIdentifier: 'd',
        direction: OpenDirection.exit,
        occurredAt: DateTime.utc(2026),
        eventId: 'e1',
      ),
      nonce: _nonce,
      key: _key,
    );
    final body = utf8.decode(bytes.sublist(1, bytes.length - 32));
    expect(jsonDecode(body), containsPair('direction', 'exit'));
  });

  group('the result', () {
    test('a signed status is read back', () {
      for (final (code, tag, status) in [
        (0, 'dbf59e8315de69c28fd511cdb1129505', ControllerStatus.ok),
        (1, 'd59542a8c22469f522ed40eeee9c40e1', ControllerStatus.badHmac),
        (2, 'd3088fe55e41b4d3c5cbdc31d7b67ea3', ControllerStatus.nonceExpired),
      ]) {
        final result = Uint8List.fromList([code, ..._hex(tag)]);
        expect(readResult(result, nonce: _nonce, key: _key), status);
      }
    });

    test('signing and reading agree, for every status', () {
      for (final status in ControllerStatus.values.where(
        (s) => s != ControllerStatus.unknown,
      )) {
        expect(
          readResult(
            signResult(status.code, nonce: _nonce, key: _key),
            nonce: _nonce,
            key: _key,
          ),
          status,
        );
      }
    });

    test('a wrong tag, another nonce or another key is no answer', () {
      final ok = signResult(0, nonce: _nonce, key: _key);
      final tampered = Uint8List.fromList(ok)..[16] ^= 1;
      expect(readResult(tampered, nonce: _nonce, key: _key), isNull);
      expect(
        readResult(ok, nonce: Uint8List(16), key: _key),
        isNull,
        reason: 'signed for another connection',
      );
      expect(
        readResult(ok, nonce: _nonce, key: Uint8List(32)),
        isNull,
        reason: 'another controller',
      );
    });

    test('a zero-nonce tag is never accepted: the app reads a nonce first', () {
      final zero = Uint8List.fromList([
        2,
        ..._hex('6fae3d910742a325f550af51fd26f794'),
      ]);
      expect(readResult(zero, nonce: _nonce, key: _key), isNull);
    });

    test('a status this version does not know, properly signed: unknown', () {
      expect(
        readResult(
          signResult(0x7f, nonce: _nonce, key: _key),
          nonce: _nonce,
          key: _key,
        ),
        ControllerStatus.unknown,
      );
    });

    test('the wrong length is no answer', () {
      expect(readResult(Uint8List(16), nonce: _nonce, key: _key), isNull);
      expect(readResult(Uint8List(18), nonce: _nonce, key: _key), isNull);
    });
  });

  test('a command MAC and a result tag never match (0x00 vs the version)', () {
    final command = encodeCommand(_command, nonce: _nonce, key: _key);
    final result = signResult(0, nonce: _nonce, key: _key);
    expect(
      command.sublist(command.length - 32, command.length - 16),
      isNot(result.sublist(1)),
    );
  });
}
