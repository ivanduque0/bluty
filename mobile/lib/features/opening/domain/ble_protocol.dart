import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// The BLE opening protocol between the app and a controller, as
/// docs/adr/0011-ble-opening-protocol.md defines it. Plain Dart: both the
/// app and the fake controller use it.
abstract final class BlutyBle {
  static const service = '80860153-6110-432a-bf15-4e2019cf2445';
  static const nonce = '95e69254-139f-4cc4-aaf4-e79fedd0c7cb';
  static const command = '20895bf8-42be-424b-8380-abd9c5a354f8';
  static const result = '8fb77f56-6ed4-48e6-be55-70015d1abab0';

  static const version = 0x01;
  static const nonceLength = 16;
  static const tagLength = 16;
  static const macLength = 32;
  static const int resultLength = 1 + tagLength;
  static const maxCommandLength = 512;

  /// Asked for on Android; iOS negotiates its own.
  static const mtu = 247;

  /// A nonce is good for this long, once.
  static const nonceLifetime = Duration(seconds: 10);
  static const scanTimeout = Duration(seconds: 8);
  static const connectTimeout = Duration(seconds: 5);

  /// The controller answers once the gate's actuator has: up to 3 s per
  /// network operation with it, plus the openings ahead.
  static const answerTimeout = Duration(seconds: 10);
}

/// Which way the person is going; the event's `direction`.
enum OpenDirection {
  entry('entry'),
  exit('exit');

  OpenDirection(this.wire);

  /// As the command and the backend spell it.
  final String wire;
}

/// What the app asks a controller to do (the command's body).
class OpeningCommand {
  const OpeningCommand({
    required this.gateId,
    required this.membershipId,
    required this.deviceIdentifier,
    required this.direction,
    required this.occurredAt,
    required this.eventId,
  });

  final String gateId;
  final String membershipId;

  /// As the app sends it in `X-Device-Identifier`.
  final String deviceIdentifier;
  final OpenDirection direction;
  final DateTime occurredAt;

  /// The same id the app reports to `POST /app/events/batch`.
  final String eventId;
}

/// What a controller answers, from its status byte.
enum ControllerStatus {
  ok(0x00),
  badHmac(0x01),
  nonceExpired(0x02),
  unknownGate(0x03),
  badRequest(0x04),

  /// It accepted the command, but the gate's actuator couldn't be reached or
  /// refused to open.
  actuatorUnreachable(0x05),
  actuatorRejected(0x06),

  /// Properly signed, but a status this version doesn't know.
  unknown(-1);

  ControllerStatus(this.code);

  final int code;

  static ControllerStatus fromCode(int code) =>
      values.firstWhere((status) => status.code == code, orElse: () => unknown);
}

/// The controller's secret as the HMAC key: the API sends 32 bytes as
/// unpadded base64url (43 characters), which a plain decode rejects.
Uint8List controllerKey(String secret) =>
    base64Url.decode(base64Url.normalize(secret));

/// `version ‖ body ‖ HMAC-SHA256(key, nonce ‖ version ‖ body)`, the body a
/// compact JSON object.
Uint8List encodeCommand(
  OpeningCommand command, {
  required Uint8List nonce,
  required Uint8List key,
}) {
  final body = utf8.encode(
    jsonEncode({
      'gateId': command.gateId,
      'membershipId': command.membershipId,
      'deviceIdentifier': command.deviceIdentifier,
      'direction': command.direction.wire,
      'occurredAt': command.occurredAt.millisecondsSinceEpoch,
      'eventId': command.eventId,
    }),
  );
  return signCommandBody(body, nonce: nonce, key: key);
}

/// `version ‖ body ‖ HMAC-SHA256(key, nonce ‖ version ‖ body)` for any
/// [body] (the fake controller's tests send malformed ones).
Uint8List signCommandBody(
  Uint8List body, {
  required Uint8List nonce,
  required Uint8List key,
}) {
  final signed = [BlutyBle.version, ...body];
  final mac = Hmac(sha256, key).convert([...nonce, ...signed]).bytes;
  return Uint8List.fromList([...signed, ...mac]);
}

/// The command's MAC: its last [BlutyBle.macLength] bytes. The answer is
/// bound to it, so it can only answer this command.
Uint8List commandMacOf(Uint8List command) =>
    command.sublist(command.length - BlutyBle.macLength);

/// `status ‖ HMAC-SHA256(key, nonce ‖ 0x00 ‖ status ‖ commandMac)[:16]`: a
/// controller's answer to the command whose MAC is [commandMac] (the fake
/// controller signs with it). Binding it to the command, which the app
/// chose, keeps a fake controller from replaying a recorded answer with its
/// recorded nonce.
Uint8List signResult(
  int status, {
  required Uint8List nonce,
  required Uint8List key,
  required Uint8List commandMac,
}) => Uint8List.fromList([status, ..._tag(status, nonce, key, commandMac)]);

/// The status, if [result] is a controller's answer for this [nonce], [key]
/// and command ([commandMac]); null otherwise (wrong length or tag): as if
/// nothing arrived.
ControllerStatus? readResult(
  Uint8List result, {
  required Uint8List nonce,
  required Uint8List key,
  required Uint8List commandMac,
}) {
  if (result.length != BlutyBle.resultLength) return null;
  final status = result.first;
  final expected = _tag(status, nonce, key, commandMac);
  if (!constantTimeEquals(result.sublist(1), expected)) return null;
  return ControllerStatus.fromCode(status);
}

List<int> _tag(
  int status,
  Uint8List nonce,
  Uint8List key,
  Uint8List commandMac,
) => Hmac(sha256, key)
    .convert([...nonce, 0x00, status, ...commandMac])
    .bytes
    .sublist(0, BlutyBle.tagLength);

/// Compares in time that doesn't depend on where they differ.
bool constantTimeEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var difference = 0;
  for (var i = 0; i < a.length; i++) {
    difference |= a[i] ^ b[i];
  }
  return difference == 0;
}
