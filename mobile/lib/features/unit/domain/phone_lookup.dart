import 'package:freezed_annotation/freezed_annotation.dart';

part 'phone_lookup.freezed.dart';

/// What the backend says about a phone before adding it to the unit.
@freezed
abstract class PhoneLookup with _$PhoneLookup {
  const factory PhoneLookup({
    /// E.164, as the backend read it.
    required String phone,

    /// Partial ("José P."), when the phone already has an account: it's added
    /// with that name. Null for a new person, who needs one.
    required String? existingName,

    /// Already a member of this unit: can't be added again.
    required bool alreadyInUnit,
  }) = _PhoneLookup;
}
