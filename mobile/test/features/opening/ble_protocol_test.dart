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
    /// The MAC of the command the app sent (the command test's).
    final mac = _hex(
      '187ec27341c0ae25e88b95031bca4d344bef9538654af2e8298d2ba194163d07',
    );

    ControllerStatus? read(Uint8List result, {Uint8List? nonce}) =>
        readResult(result, nonce: nonce ?? _nonce, key: _key, commandMac: mac);

    Uint8List sign(int status) =>
        signResult(status, nonce: _nonce, key: _key, commandMac: mac);

    test("the command's MAC is its last 32 bytes", () {
      final command = encodeCommand(_command, nonce: _nonce, key: _key);
      expect(commandMacOf(command), mac);
    });

    test('a status signed for this nonce and this command is read back', () {
      for (final (code, tag, status) in [
        (0, '1a6d6452504af817d79e19337d37526c', ControllerStatus.ok),
        (1, 'd6279e885220d7781be00d6473e207af', ControllerStatus.badHmac),
        (2, 'cefa8b8520aabbe3ce6baef3056ea226', ControllerStatus.nonceExpired),
      ]) {
        expect(read(Uint8List.fromList([code, ..._hex(tag)])), status);
      }
    });

    test('the statuses for what the actuator did', () {
      expect(read(sign(0x05)), ControllerStatus.actuatorUnreachable);
      expect(read(sign(0x06)), ControllerStatus.actuatorRejected);
    });

    test('signing and reading agree, for every status', () {
      for (final status in ControllerStatus.values.where(
        (s) => s != ControllerStatus.unknown,
      )) {
        expect(read(sign(status.code)), status);
      }
    });

    test('a wrong tag, another nonce or another key is no answer', () {
      final ok = sign(0);
      final tampered = Uint8List.fromList(ok)..[16] ^= 1;
      expect(read(tampered), isNull);
      expect(
        read(ok, nonce: Uint8List(16)),
        isNull,
        reason: 'signed for another connection',
      );
      expect(
        readResult(ok, nonce: _nonce, key: Uint8List(32), commandMac: mac),
        isNull,
        reason: 'another controller',
      );
    });

    test('an answer to another command is no answer, even with this nonce: '
        "a recorded one can't be replayed by a fake controller", () {
      final recorded = signResult(
        0,
        nonce: _nonce,
        key: _key,
        commandMac: Uint8List(32)..fillRange(0, 32, 9),
      );
      expect(read(recorded), isNull);
    });

    test('an answer signed the old way (without the command) is no answer', () {
      expect(
        read(
          Uint8List.fromList([0, ..._hex('dbf59e8315de69c28fd511cdb1129505')]),
        ),
        isNull,
      );
    });

    test('a zero-nonce tag is never accepted: the app reads a nonce first', () {
      expect(
        read(
          Uint8List.fromList([2, ..._hex('c38a95a59cf2b1b4baa0ed4803787d81')]),
        ),
        isNull,
      );
    });

    test('a status this version does not know, properly signed: unknown', () {
      expect(read(sign(0x7f)), ControllerStatus.unknown);
    });

    test('the wrong length is no answer', () {
      expect(read(Uint8List(16)), isNull);
      expect(read(Uint8List(18)), isNull);
    });
  });

  test('a command MAC and a result tag never match (0x00 vs the version)', () {
    final command = encodeCommand(_command, nonce: _nonce, key: _key);
    final result = signResult(
      0,
      nonce: _nonce,
      key: _key,
      commandMac: commandMacOf(command),
    );
    expect(
      command.sublist(command.length - 32, command.length - 16),
      isNot(result.sublist(1)),
    );
  });
}
