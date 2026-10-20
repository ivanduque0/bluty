/// Why a member couldn't be changed, suspended, removed or restricted.
enum EditMemberFailure {
  offline,

  /// The unit has no slots left for the new role.
  limitReached,
  invalidSchedule,

  /// The administration set it: only it can undo it.
  setByAdministration,

  /// A primary member: read-only from the app.
  notManageable,

  /// No longer an active primary of the unit.
  notAllowed,

  /// Already suspended, or already active: someone changed it meanwhile.
  outOfDate,

  /// No longer in the unit.
  notFound,
  unknown,
}
