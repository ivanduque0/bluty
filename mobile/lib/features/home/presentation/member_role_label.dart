import 'package:bluty/features/home/domain/profile.dart';
import 'package:bluty/l10n/app_localizations.dart';

/// The role as shown to the person; empty for one this app doesn't know.
String memberRoleLabel(AppLocalizations l10n, MemberRole role) =>
    switch (role) {
      MemberRole.primary => l10n.rolePrimary,
      MemberRole.secondary => l10n.roleSecondary,
      MemberRole.employee => l10n.roleEmployee,
      MemberRole.unknown => '',
    };
