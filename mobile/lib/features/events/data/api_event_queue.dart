import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/models/event_report_result_dto_status.dart';
import 'package:bluty/api/generated/models/event_snapshot_dto.dart';
import 'package:bluty/api/generated/models/report_events_dto.dart';
import 'package:bluty/api/generated/models/reported_event_dto.dart';
import 'package:bluty/api/generated/models/reported_event_dto_direction.dart';
import 'package:bluty/api/generated/models/reported_event_dto_reason.dart';
import 'package:bluty/api/generated/models/reported_event_dto_result.dart';
import 'package:bluty/core/database/app_database.dart';
import 'package:bluty/core/network/offline.dart';
import 'package:bluty/features/auth/data/device_identity.dart';
import 'package:bluty/features/events/domain/access_attempt.dart';
import 'package:bluty/features/events/domain/event_queue.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// The attempts in the local database ([PendingEvents]), uploaded to
/// `POST /app/events/batch`.
@LazySingleton(as: EventQueue)
class ApiEventQueue implements EventQueue {
  ApiEventQueue(this._api, this._device, this._db, this._talker);

  final BlutyApi _api;
  final DeviceIdentity _device;
  final AppDatabase _db;
  final Talker _talker;

  /// The API takes up to 100 events a request.
  static const _batchSize = 100;

  /// The API refuses events older than 30 days; a day more for the phone's
  /// clock.
  static const _maxAge = Duration(days: 31);

  Future<void>? _uploading;
  bool _uploadAgain = false;

  @override
  Future<void> record(AccessAttempt attempt) async {
    try {
      final user = await _db.select(_db.users).getSingleOrNull();
      if (user == null) {
        _talker.warning('Attempt not recorded: nobody synced');
        return;
      }
      await _db
          .into(_db.pendingEvents)
          .insert(
            PendingEventsCompanion.insert(
              id: attempt.eventId,
              userId: user.id,
              gateId: attempt.gateId,
              membershipId: attempt.membershipId,
              direction: attempt.direction.wire,
              result: attempt.result.name,
              reason: Value(_reasonOf(attempt.reason)?.json),
              occurredAtMs: attempt.occurredAt.millisecondsSinceEpoch,
              // The API's limits: a longer name would refuse the whole batch.
              userFullName: _cut(user.fullName, 120),
              userPhone: _cut(user.phone, 32),
              unitLabel: _cut(attempt.unitLabel, 60),
              contractName: _cut(attempt.contractName, 120),
              gateName: _cut(attempt.gateName, 60),
            ),
            mode: InsertMode.insertOrIgnore,
          );
      // The opening must go on whatever happens here.
      // ignore: avoid_catches_without_on_clauses
    } catch (error) {
      _talker.warning('Attempt not recorded (${error.runtimeType})');
    }
  }

  @override
  Future<void> upload() {
    if (_uploading case final uploading?) {
      _uploadAgain = true;
      return uploading;
    }
    return _uploading = _uploadUntilDone();
  }

  Future<void> _uploadUntilDone() async {
    try {
      do {
        _uploadAgain = false;
        try {
          await _uploadWaiting();
          // Nothing is lost: it's tried again next time.
          // ignore: avoid_catches_without_on_clauses
        } catch (error) {
          _talker.warning('Events not uploaded (${error.runtimeType})');
        }
      } while (_uploadAgain);
    } finally {
      // Right after the last check, with nothing awaited in between: an
      // upload asked from now on starts a new pass instead of joining this
      // one (cleared in `whenComplete`, one would join a finished pass).
      _uploading = null;
    }
  }

  Future<void> _uploadWaiting() async {
    final user = await _db.select(_db.users).getSingleOrNull();
    if (user == null) return;
    final oldest = DateTime.now().subtract(_maxAge).millisecondsSinceEpoch;
    await (_db.delete(
      _db.pendingEvents,
    )..where((e) => e.occurredAtMs.isSmallerThanValue(oldest))).go();

    while (true) {
      final batch =
          await (_db.select(_db.pendingEvents)
                ..where((e) => e.userId.equals(user.id))
                ..orderBy([(e) => OrderingTerm.asc(e.occurredAtMs)])
                ..limit(_batchSize))
              .get();
      if (batch.isEmpty) return;
      final done = await _send(batch);
      // Not sent, or nothing left the queue: next time.
      if (done == null || done.isEmpty) return;
      await (_db.delete(_db.pendingEvents)..where((e) => e.id.isIn(done))).go();
    }
  }

  /// The ids the API has now (stored, duplicate or rejected); null if it
  /// couldn't be asked.
  Future<Set<String>?> _send(List<PendingEvent> events) async {
    try {
      final response = await _api.appAccessEvents.appEventsBatch(
        xDeviceIdentifier: await _device.identifier,
        body: ReportEventsDto(events: [for (final e in events) _dtoOf(e)]),
      );
      // Only answers about what was sent: anything else could never leave
      // the queue, and the next batch would be the same one again.
      final sent = {for (final e in events) e.id};
      final done = <String>{};
      for (final result in response.results) {
        if (!sent.contains(result.eventId)) continue;
        if (result.status == EventReportResultDtoStatus.$unknown) continue;
        if (result.status == EventReportResultDtoStatus.rejected) {
          _talker.warning('Event rejected: ${result.reason?.json}');
        }
        done.add(result.eventId);
      }
      return done;
    } on DioException catch (error) {
      if (error.response?.statusCode == 400) {
        return await _sendEachAlone(events);
      }
      final why = error.isOffline ? 'offline' : '${error.response?.statusCode}';
      _talker.warning('Events not uploaded: $why');
      return null;
    }
  }

  /// One event the API can't read mustn't hold the others: each alone, and
  /// one refused alone is dropped.
  Future<Set<String>?> _sendEachAlone(List<PendingEvent> events) async {
    if (events.length == 1) {
      _talker.warning('Event dropped: the API refused it');
      return {events.single.id};
    }
    final done = <String>{};
    for (final event in events) {
      final sent = await _send([event]);
      if (sent == null) break;
      done.addAll(sent);
    }
    return done;
  }

  static ReportedEventDto _dtoOf(PendingEvent event) => ReportedEventDto(
    eventId: event.id,
    gateId: event.gateId,
    membershipId: event.membershipId,
    direction: ReportedEventDtoDirection.fromJson(event.direction),
    result: ReportedEventDtoResult.fromJson(event.result),
    reason: switch (event.reason) {
      final reason? => ReportedEventDtoReason.fromJson(reason),
      null => null,
    },
    occurredAt: DateTime.fromMillisecondsSinceEpoch(
      event.occurredAtMs,
      isUtc: true,
    ),
    snapshot: EventSnapshotDto(
      userFullName: event.userFullName,
      userPhone: event.userPhone,
      unitLabel: event.unitLabel,
      contractName: event.contractName,
      gateName: event.gateName,
    ),
  );

  static ReportedEventDtoReason? _reasonOf(
    AttemptReason? reason,
  ) => switch (reason) {
    null => null,
    AttemptReason.syncExpired => ReportedEventDtoReason.syncExpired,
    AttemptReason.membershipSuspended =>
      ReportedEventDtoReason.membershipSuspended,
    AttemptReason.serviceRestricted => ReportedEventDtoReason.serviceRestricted,
    AttemptReason.gateRestricted => ReportedEventDtoReason.gateRestricted,
    AttemptReason.invalidRole => ReportedEventDtoReason.invalidRole,
    AttemptReason.invalidScheduleMode =>
      ReportedEventDtoReason.invalidScheduleMode,
    AttemptReason.unknownTimeZone => ReportedEventDtoReason.unknownTimeZone,
    AttemptReason.outsideSchedule => ReportedEventDtoReason.outsideSchedule,
    AttemptReason.notInSyncedData => ReportedEventDtoReason.notInSyncedData,
    AttemptReason.bluetoothFailed => ReportedEventDtoReason.bleConnectionFailed,
    AttemptReason.timeout => ReportedEventDtoReason.timeout,
    AttemptReason.controllerRejected =>
      ReportedEventDtoReason.controllerRejected,
    AttemptReason.actuatorUnreachable =>
      ReportedEventDtoReason.actuatorUnreachable,
    AttemptReason.actuatorRejected => ReportedEventDtoReason.actuatorRejected,
    AttemptReason.missingKey => ReportedEventDtoReason.missingKey,
    AttemptReason.invalidKey => ReportedEventDtoReason.invalidKey,
  };

  /// At most [max] UTF-16 units, as the API counts them, never splitting a
  /// character in two.
  static String _cut(String text, int max) {
    if (text.length <= max) return text;
    final end = _isHighSurrogate(text.codeUnitAt(max - 1)) ? max - 1 : max;
    return text.substring(0, end);
  }

  static bool _isHighSurrogate(int unit) => unit >= 0xD800 && unit <= 0xDBFF;
}
