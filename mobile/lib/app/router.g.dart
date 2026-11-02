// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $appShellRoute,
  $bluetoothNeededRoute,
  $openingRoute,
  $scanRoute,
  $remoteGatesRoute,
  $remoteOpeningRoute,
  $contractsRoute,
  $myUnitRoute,
  $profileRoute,
  $loginRoute,
  $logsRoute,
];

RouteBase get $appShellRoute => StatefulShellRouteData.$route(
  factory: $AppShellRouteExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/',
          hasOverriddenOnExit: false,
          factory: $HomeRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/open',
          hasOverriddenOnExit: false,
          factory: $OpenRoute._fromState,
        ),
      ],
    ),
  ],
);

extension $AppShellRouteExtension on AppShellRoute {
  static AppShellRoute _fromState(GoRouterState state) => const AppShellRoute();
}

mixin $HomeRoute on GoRouteData {
  static HomeRoute _fromState(GoRouterState state) => const HomeRoute();

  @override
  String get location => GoRouteData.$location('/');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $OpenRoute on GoRouteData {
  static OpenRoute _fromState(GoRouterState state) => const OpenRoute();

  @override
  String get location => GoRouteData.$location('/open');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $bluetoothNeededRoute => GoRouteData.$route(
  path: '/bluetooth',
  hasOverriddenOnExit: false,
  factory: $BluetoothNeededRoute._fromState,
);

mixin $BluetoothNeededRoute on GoRouteData {
  static BluetoothNeededRoute _fromState(GoRouterState state) =>
      BluetoothNeededRoute(
        direction: _$OpenDirectionEnumMap._$fromName(
          state.uri.queryParameters['direction']!,
        )!,
      );

  BluetoothNeededRoute get _self => this as BluetoothNeededRoute;

  @override
  String get location => GoRouteData.$location(
    '/bluetooth',
    queryParams: {'direction': _$OpenDirectionEnumMap[_self.direction]},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

const _$OpenDirectionEnumMap = {
  OpenDirection.entry: 'entry',
  OpenDirection.exit: 'exit',
};

extension<T extends Enum> on Map<T, String> {
  T? _$fromName(String? value) =>
      entries.where((element) => element.value == value).firstOrNull?.key;
}

RouteBase get $openingRoute => GoRouteData.$route(
  path: '/opening',
  hasOverriddenOnExit: false,
  factory: $OpeningRoute._fromState,
);

mixin $OpeningRoute on GoRouteData {
  static OpeningRoute _fromState(GoRouterState state) =>
      OpeningRoute($extra: state.extra as OpeningRequest);

  OpeningRoute get _self => this as OpeningRoute;

  @override
  String get location => GoRouteData.$location('/opening');

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $scanRoute => GoRouteData.$route(
  path: '/scan',
  hasOverriddenOnExit: false,
  factory: $ScanRoute._fromState,
);

mixin $ScanRoute on GoRouteData {
  static ScanRoute _fromState(GoRouterState state) => ScanRoute(
    direction: _$OpenDirectionEnumMap._$fromName(
      state.uri.queryParameters['direction']!,
    )!,
  );

  ScanRoute get _self => this as ScanRoute;

  @override
  String get location => GoRouteData.$location(
    '/scan',
    queryParams: {'direction': _$OpenDirectionEnumMap[_self.direction]},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $remoteGatesRoute => GoRouteData.$route(
  path: '/remote',
  hasOverriddenOnExit: false,
  factory: $RemoteGatesRoute._fromState,
);

mixin $RemoteGatesRoute on GoRouteData {
  static RemoteGatesRoute _fromState(GoRouterState state) => RemoteGatesRoute(
    direction: _$OpenDirectionEnumMap._$fromName(
      state.uri.queryParameters['direction']!,
    )!,
  );

  RemoteGatesRoute get _self => this as RemoteGatesRoute;

  @override
  String get location => GoRouteData.$location(
    '/remote',
    queryParams: {'direction': _$OpenDirectionEnumMap[_self.direction]},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $remoteOpeningRoute => GoRouteData.$route(
  path: '/remote-opening',
  hasOverriddenOnExit: false,
  factory: $RemoteOpeningRoute._fromState,
);

mixin $RemoteOpeningRoute on GoRouteData {
  static RemoteOpeningRoute _fromState(GoRouterState state) =>
      RemoteOpeningRoute($extra: state.extra as RemoteOpeningRequest);

  RemoteOpeningRoute get _self => this as RemoteOpeningRoute;

  @override
  String get location => GoRouteData.$location('/remote-opening');

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $contractsRoute => GoRouteData.$route(
  path: '/contracts',
  hasOverriddenOnExit: false,
  factory: $ContractsRoute._fromState,
);

mixin $ContractsRoute on GoRouteData {
  static ContractsRoute _fromState(GoRouterState state) =>
      const ContractsRoute();

  @override
  String get location => GoRouteData.$location('/contracts');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $myUnitRoute => GoRouteData.$route(
  path: '/unit/:contractId/:unitId',
  hasOverriddenOnExit: false,
  factory: $MyUnitRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'add',
      hasOverriddenOnExit: false,
      factory: $AddMemberRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'member/:membershipId',
      hasOverriddenOnExit: false,
      factory: $EditMemberRoute._fromState,
    ),
  ],
);

mixin $MyUnitRoute on GoRouteData {
  static MyUnitRoute _fromState(GoRouterState state) => MyUnitRoute(
    contractId: state.pathParameters['contractId']!,
    unitId: state.pathParameters['unitId']!,
  );

  MyUnitRoute get _self => this as MyUnitRoute;

  @override
  String get location => GoRouteData.$location(
    '/unit/${Uri.encodeComponent(_self.contractId)}/${Uri.encodeComponent(_self.unitId)}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $AddMemberRoute on GoRouteData {
  static AddMemberRoute _fromState(GoRouterState state) => AddMemberRoute(
    contractId: state.pathParameters['contractId']!,
    unitId: state.pathParameters['unitId']!,
    $extra: state.extra as List<UnitMember>?,
  );

  AddMemberRoute get _self => this as AddMemberRoute;

  @override
  String get location => GoRouteData.$location(
    '/unit/${Uri.encodeComponent(_self.contractId)}/${Uri.encodeComponent(_self.unitId)}/add',
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

mixin $EditMemberRoute on GoRouteData {
  static EditMemberRoute _fromState(GoRouterState state) => EditMemberRoute(
    contractId: state.pathParameters['contractId']!,
    unitId: state.pathParameters['unitId']!,
    membershipId: state.pathParameters['membershipId']!,
    $extra: state.extra as UnitMember?,
  );

  EditMemberRoute get _self => this as EditMemberRoute;

  @override
  String get location => GoRouteData.$location(
    '/unit/${Uri.encodeComponent(_self.contractId)}/${Uri.encodeComponent(_self.unitId)}/member/${Uri.encodeComponent(_self.membershipId)}',
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $profileRoute => GoRouteData.$route(
  path: '/profile',
  hasOverriddenOnExit: false,
  factory: $ProfileRoute._fromState,
);

mixin $ProfileRoute on GoRouteData {
  static ProfileRoute _fromState(GoRouterState state) => const ProfileRoute();

  @override
  String get location => GoRouteData.$location('/profile');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $loginRoute => GoRouteData.$route(
  path: '/login',
  hasOverriddenOnExit: false,
  factory: $LoginRoute._fromState,
);

mixin $LoginRoute on GoRouteData {
  static LoginRoute _fromState(GoRouterState state) => const LoginRoute();

  @override
  String get location => GoRouteData.$location('/login');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $logsRoute => GoRouteData.$route(
  path: '/logs',
  hasOverriddenOnExit: false,
  factory: $LogsRoute._fromState,
);

mixin $LogsRoute on GoRouteData {
  static LogsRoute _fromState(GoRouterState state) =>
      LogsRoute(state.extra as Talker);

  LogsRoute get _self => this as LogsRoute;

  @override
  String get location => GoRouteData.$location('/logs');

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}
