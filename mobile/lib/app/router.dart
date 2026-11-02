import 'dart:async';

import 'package:bluty/app/app_shell.dart';
import 'package:bluty/features/auth/presentation/login/login_page.dart';
import 'package:bluty/features/auth/presentation/session/session_cubit.dart';
import 'package:bluty/features/home/presentation/contracts_page.dart';
import 'package:bluty/features/home/presentation/home_page.dart';
import 'package:bluty/features/home/presentation/profile_page.dart';
import 'package:bluty/features/opening/domain/ble_protocol.dart';
import 'package:bluty/features/opening/presentation/bluetooth_needed_page.dart';
import 'package:bluty/features/opening/presentation/open_page.dart';
import 'package:bluty/features/opening/presentation/opening_cubit.dart';
import 'package:bluty/features/opening/presentation/opening_page.dart';
import 'package:bluty/features/opening/presentation/scan_page.dart';
import 'package:bluty/features/remote_opening/presentation/remote_gates_page.dart';
import 'package:bluty/features/remote_opening/presentation/remote_opening_cubit.dart';
import 'package:bluty/features/remote_opening/presentation/remote_opening_page.dart';
import 'package:bluty/features/unit/domain/unit_member.dart';
import 'package:bluty/features/unit/presentation/add_member_page.dart';
import 'package:bluty/features/unit/presentation/edit_member_page.dart';
import 'package:bluty/features/unit/presentation/my_unit_page.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:talker_flutter/talker_flutter.dart';

part 'router.g.dart';

/// The two tabs, "Inicio" and "Abrir", each keeping its own state. Screens
/// opened from them (contracts, profile, My unit) are routes of their own, so
/// they cover the tab bar.
@TypedStatefulShellRoute<AppShellRoute>(
  branches: [
    TypedStatefulShellBranch<HomeBranch>(
      routes: [TypedGoRoute<HomeRoute>(path: '/')],
    ),
    TypedStatefulShellBranch<OpenBranch>(
      routes: [TypedGoRoute<OpenRoute>(path: '/open')],
    ),
  ],
)
class AppShellRoute extends StatefulShellRouteData {
  const AppShellRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) => AppShell(navigationShell: navigationShell);
}

class HomeBranch extends StatefulShellBranchData {
  const HomeBranch();
}

class OpenBranch extends StatefulShellBranchData {
  const OpenBranch();
}

/// "Inicio".
class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const HomePage();
}

/// "Abrir".
class OpenRoute extends GoRouteData with $OpenRoute {
  const OpenRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const OpenPage();
}

/// "Activa el Bluetooth", from "Abrir"; pops `true` once Bluetooth is ready.
@TypedGoRoute<BluetoothNeededRoute>(path: '/bluetooth')
class BluetoothNeededRoute extends GoRouteData with $BluetoothNeededRoute {
  const BluetoothNeededRoute({required this.direction});

  final OpenDirection direction;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      BluetoothNeededPage(direction: direction);
}

/// Opening a gate found nearby, and how it ended.
@TypedGoRoute<OpeningRoute>(path: '/opening')
class OpeningRoute extends GoRouteData with $OpeningRoute {
  const OpeningRoute({required this.$extra});

  final OpeningRequest $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      OpeningPage(request: $extra);
}

/// Searching for the accesses nearby over Bluetooth, from "Abrir".
@TypedGoRoute<ScanRoute>(path: '/scan')
class ScanRoute extends GoRouteData with $ScanRoute {
  const ScanRoute({required this.direction});

  final OpenDirection direction;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScanPage(direction: direction);
}

/// The gates of the active contract to open over the internet, from
/// "Abrir".
@TypedGoRoute<RemoteGatesRoute>(path: '/remote')
class RemoteGatesRoute extends GoRouteData with $RemoteGatesRoute {
  const RemoteGatesRoute({required this.direction});

  final OpenDirection direction;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      RemoteGatesPage(direction: direction);
}

/// Opening a gate over the internet, and how it ended.
@TypedGoRoute<RemoteOpeningRoute>(path: '/remote-opening')
class RemoteOpeningRoute extends GoRouteData with $RemoteOpeningRoute {
  const RemoteOpeningRoute({required this.$extra});

  final RemoteOpeningRequest $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      RemoteOpeningPage(request: $extra);
}

/// "My contracts", to switch the active one.
@TypedGoRoute<ContractsRoute>(path: '/contracts')
class ContractsRoute extends GoRouteData with $ContractsRoute {
  const ContractsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ContractsPage();
}

/// "My unit", for a primary member of it.
@TypedGoRoute<MyUnitRoute>(
  path: '/unit/:contractId/:unitId',
  routes: [
    TypedGoRoute<AddMemberRoute>(path: 'add'),
    TypedGoRoute<EditMemberRoute>(path: 'member/:membershipId'),
  ],
)
class MyUnitRoute extends GoRouteData with $MyUnitRoute {
  const MyUnitRoute({required this.contractId, required this.unitId});

  final String contractId;
  final String unitId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      MyUnitPage(contractId: contractId, unitId: unitId);
}

/// "Add user", from "My unit"; pops `true` once added. Its members come along
/// to count the slots used.
class AddMemberRoute extends GoRouteData with $AddMemberRoute {
  const AddMemberRoute({
    required this.contractId,
    required this.unitId,
    this.$extra,
  });

  final String contractId;
  final String unitId;

  /// Null when opened by its address: the page then shows no slots.
  final List<UnitMember>? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      AddMemberPage(contractId: contractId, unitId: unitId, members: $extra);
}

/// "Edit user", from "My unit"; pops whether anything changed.
class EditMemberRoute extends GoRouteData with $EditMemberRoute {
  const EditMemberRoute({
    required this.contractId,
    required this.unitId,
    required this.membershipId,
    this.$extra,
  });

  final String contractId;
  final String unitId;
  final String membershipId;

  /// The member as "My unit" shows them; null when opened by its address.
  final UnitMember? $extra;

  /// Without the member there's nothing to edit: back to "My unit".
  @override
  String? redirect(BuildContext context, GoRouterState state) => $extra == null
      ? MyUnitRoute(contractId: contractId, unitId: unitId).location
      : null;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      EditMemberPage(contractId: contractId, unitId: unitId, member: $extra!);
}

/// "My profile".
@TypedGoRoute<ProfileRoute>(path: '/profile')
class ProfileRoute extends GoRouteData with $ProfileRoute {
  const ProfileRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProfilePage();
}

@TypedGoRoute<LoginRoute>(path: '/login')
class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const LoginPage();
}

/// The in-app log viewer, to debug in the field. Only reachable in builds with
/// debugging tools (dev and staging).
@TypedGoRoute<LogsRoute>(path: '/logs')
class LogsRoute extends GoRouteData with $LogsRoute {
  const LogsRoute(this.$extra);

  final Talker $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      TalkerScreen(talker: $extra);
}

/// Routes follow the session: without one, only the login screen; with one,
/// never it.
GoRouter createRouter(SessionCubit session) => GoRouter(
  routes: $appRoutes,
  refreshListenable: _StreamListenable(session.stream),
  redirect: (context, state) {
    final onLogin = state.matchedLocation == const LoginRoute().location;
    return switch (session.state) {
      SessionUnknown() => null,
      Authenticated() => onLogin ? const HomeRoute().location : null,
      Unauthenticated() => onLogin ? null : const LoginRoute().location,
    };
  },
);

/// Lets go_router re-run its redirect whenever the session changes.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
