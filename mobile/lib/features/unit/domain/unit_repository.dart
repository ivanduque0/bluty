import 'package:bluty/core/result.dart';
import 'package:bluty/features/unit/domain/unit_failure.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';

/// A unit as its primary members manage it, straight from the backend.
abstract interface class UnitRepository {
  /// Everyone in the unit (primaries included, read-only), ordered by name.
  Future<Result<List<UnitMember>, UnitFailure>> members({
    required String contractId,
    required String unitId,
  });
}
