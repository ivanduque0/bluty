/// Why a phone couldn't be looked up, or someone couldn't be added.
enum AddMemberFailure {
  offline,

  /// The unit has no slots left for that role.
  limitReached,

  /// The phone is already a member of the unit.
  alreadyInUnit,
  invalidPhone,

  /// A new person needs a name.
  fullNameRequired,
  invalidSchedule,

  /// Too many look-ups in an hour.
  tooManyLookups,

  /// No longer an active primary of the unit.
  notAllowed,
  unknown,
}
