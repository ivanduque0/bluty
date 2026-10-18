import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_validity.freezed.dart';

/// How long the last sync lets the app open gates without internet.
@freezed
abstract class SyncValidity with _$SyncValidity {
  const factory SyncValidity({
    required DateTime syncedAt,
    required int validityDays,
  }) = _SyncValidity;

  const SyncValidity._();

  /// From here on, Bluetooth opens are refused until the next sync.
  DateTime get validUntil => syncedAt.add(Duration(days: validityDays));

  bool isValidAt(DateTime now) => now.isBefore(validUntil);

  /// Whole days left at [now] ("valid 6 more days" right after a 7-day sync);
  /// 0 on the last day and once expired.
  int daysLeftAt(DateTime now) {
    final left = validUntil.difference(now);
    return left.isNegative ? 0 : left.inDays;
  }
}
