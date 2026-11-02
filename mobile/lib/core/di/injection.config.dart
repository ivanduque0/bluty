// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:android_id/android_id.dart' as _i76;
import 'package:bluty/api/generated/bluty_api.dart' as _i574;
import 'package:bluty/core/config/app_config.dart' as _i701;
import 'package:bluty/core/database/app_database.dart' as _i230;
import 'package:bluty/core/di/third_party_module.dart' as _i299;
import 'package:bluty/core/network/auth_interceptor.dart' as _i224;
import 'package:bluty/features/auth/data/api_auth_repository.dart' as _i40;
import 'package:bluty/features/auth/data/device_identity.dart' as _i829;
import 'package:bluty/features/auth/data/session_store.dart' as _i364;
import 'package:bluty/features/auth/domain/auth_repository.dart' as _i60;
import 'package:bluty/features/auth/presentation/login/login_cubit.dart'
    as _i353;
import 'package:bluty/features/auth/presentation/session/session_cubit.dart'
    as _i979;
import 'package:bluty/features/events/data/api_event_queue.dart' as _i55;
import 'package:bluty/features/events/domain/event_queue.dart' as _i101;
import 'package:bluty/features/home/data/local_profile_repository.dart'
    as _i241;
import 'package:bluty/features/home/domain/profile_repository.dart' as _i424;
import 'package:bluty/features/home/presentation/profile_cubit.dart' as _i189;
import 'package:bluty/features/opening/data/fake_bluetooth_gateway.dart'
    as _i977;
import 'package:bluty/features/opening/data/local_bluetooth_simulation.dart'
    as _i836;
import 'package:bluty/features/opening/data/local_open_channel_repository.dart'
    as _i47;
import 'package:bluty/features/opening/data/local_opening_repository.dart'
    as _i272;
import 'package:bluty/features/opening/data/switching_bluetooth_gateway.dart'
    as _i467;
import 'package:bluty/features/opening/data/universal_ble_gateway.dart'
    as _i578;
import 'package:bluty/features/opening/domain/bluetooth_gateway.dart' as _i78;
import 'package:bluty/features/opening/domain/bluetooth_simulation.dart'
    as _i755;
import 'package:bluty/features/opening/domain/open_channel_repository.dart'
    as _i661;
import 'package:bluty/features/opening/domain/opening_repository.dart' as _i864;
import 'package:bluty/features/opening/presentation/bluetooth_readiness_cubit.dart'
    as _i1004;
import 'package:bluty/features/opening/presentation/open_channel_cubit.dart'
    as _i748;
import 'package:bluty/features/opening/presentation/opening_cubit.dart'
    as _i495;
import 'package:bluty/features/opening/presentation/scan_cubit.dart' as _i868;
import 'package:bluty/features/remote_opening/data/api_remote_opening_repository.dart'
    as _i930;
import 'package:bluty/features/remote_opening/domain/remote_opening_repository.dart'
    as _i183;
import 'package:bluty/features/remote_opening/presentation/remote_gates_cubit.dart'
    as _i248;
import 'package:bluty/features/remote_opening/presentation/remote_opening_cubit.dart'
    as _i735;
import 'package:bluty/features/settings/data/local_biometric_repository.dart'
    as _i393;
import 'package:bluty/features/settings/data/local_settings_repository.dart'
    as _i506;
import 'package:bluty/features/settings/domain/biometric_repository.dart'
    as _i173;
import 'package:bluty/features/settings/domain/settings_repository.dart'
    as _i389;
import 'package:bluty/features/settings/presentation/appearance_cubit.dart'
    as _i643;
import 'package:bluty/features/settings/presentation/biometric_cubit.dart'
    as _i370;
import 'package:bluty/features/settings/presentation/language_cubit.dart'
    as _i182;
import 'package:bluty/features/sync/data/api_sync_repository.dart' as _i740;
import 'package:bluty/features/sync/data/controller_secret_store.dart'
    as _i1044;
import 'package:bluty/features/sync/domain/sync_repository.dart' as _i298;
import 'package:bluty/features/sync/presentation/sync_scheduler.dart' as _i539;
import 'package:bluty/features/unit/data/api_unit_repository.dart' as _i225;
import 'package:bluty/features/unit/domain/unit_member.dart' as _i969;
import 'package:bluty/features/unit/domain/unit_repository.dart' as _i571;
import 'package:bluty/features/unit/presentation/add_member_cubit.dart'
    as _i128;
import 'package:bluty/features/unit/presentation/edit_member_cubit.dart'
    as _i600;
import 'package:bluty/features/unit/presentation/unit_accesses_cubit.dart'
    as _i688;
import 'package:bluty/features/unit/presentation/unit_members_cubit.dart'
    as _i708;
import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:device_info_plus/device_info_plus.dart' as _i833;
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:local_auth/local_auth.dart' as _i152;
import 'package:talker_flutter/talker_flutter.dart' as _i207;

const String _app = 'app';
const String _test = 'test';

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final thirdPartyModule = _$ThirdPartyModule();
    gh.lazySingleton<_i701.AppConfig>(() => thirdPartyModule.config);
    gh.lazySingleton<_i207.Talker>(() => thirdPartyModule.talker);
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => thirdPartyModule.secureStorage,
    );
    gh.lazySingleton<_i833.DeviceInfoPlugin>(() => thirdPartyModule.deviceInfo);
    gh.lazySingleton<_i76.AndroidId>(() => thirdPartyModule.androidId);
    gh.lazySingleton<_i152.LocalAuthentication>(
      () => thirdPartyModule.localAuth,
    );
    gh.lazySingleton<_i895.Connectivity>(() => thirdPartyModule.connectivity);
    gh.lazySingleton<_i230.AppDatabase>(() => thirdPartyModule.database());
    gh.lazySingleton<_i578.UniversalBleGateway>(
      () => _i578.UniversalBleGateway(gh<_i207.Talker>()),
      registerFor: {_app},
    );
    gh.lazySingleton<_i78.BluetoothGateway>(
      () => _i977.FakeBluetoothGateway.empty(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i364.SessionStore>(
      () => _i364.SessionStore(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i1044.ControllerSecretStore>(
      () => _i1044.ControllerSecretStore(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i755.BluetoothSimulation>(
      () => _i836.LocalBluetoothSimulation(
        gh<_i230.AppDatabase>(),
        gh<_i701.AppConfig>(),
      ),
    );
    gh.lazySingleton<_i173.BiometricRepository>(
      () => _i393.LocalBiometricRepository(
        gh<_i152.LocalAuthentication>(),
        gh<_i230.AppDatabase>(),
      ),
    );
    gh.factory<_i370.BiometricCubit>(
      () => _i370.BiometricCubit(
        gh<_i173.BiometricRepository>(),
        gh<_i207.Talker>(),
      ),
    );
    gh.lazySingleton<_i389.SettingsRepository>(
      () => _i506.LocalSettingsRepository(gh<_i230.AppDatabase>()),
    );
    gh.lazySingleton<_i864.OpeningRepository>(
      () => _i272.LocalOpeningRepository(
        gh<_i230.AppDatabase>(),
        gh<_i1044.ControllerSecretStore>(),
      ),
    );
    gh.lazySingleton<_i661.OpenChannelRepository>(
      () => _i47.LocalOpenChannelRepository(gh<_i230.AppDatabase>()),
    );
    gh.lazySingleton<_i424.ProfileRepository>(
      () => _i241.LocalProfileRepository(gh<_i230.AppDatabase>()),
    );
    gh.factory<_i748.OpenChannelCubit>(
      () => _i748.OpenChannelCubit(gh<_i661.OpenChannelRepository>()),
    );
    gh.lazySingleton<_i78.BluetoothGateway>(
      () => _i467.SwitchingBluetoothGateway(
        gh<_i578.UniversalBleGateway>(),
        gh<_i755.BluetoothSimulation>(),
        gh<_i864.OpeningRepository>(),
        gh<_i1044.ControllerSecretStore>(),
      ),
      registerFor: {_app},
    );
    gh.factory<_i248.RemoteGatesCubit>(
      () => _i248.RemoteGatesCubit(
        gh<_i864.OpeningRepository>(),
        gh<_i424.ProfileRepository>(),
      ),
    );
    gh.lazySingleton<_i829.DeviceIdentity>(
      () => _i829.DeviceIdentity(
        gh<_i76.AndroidId>(),
        gh<_i833.DeviceInfoPlugin>(),
        gh<_i558.FlutterSecureStorage>(),
      ),
    );
    gh.lazySingleton<_i224.AuthInterceptor>(
      () => _i224.AuthInterceptor(
        gh<_i364.SessionStore>(),
        gh<_i829.DeviceIdentity>(),
        gh<_i701.AppConfig>(),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => thirdPartyModule.dio(
        gh<_i701.AppConfig>(),
        gh<_i224.AuthInterceptor>(),
        gh<_i207.Talker>(),
      ),
    );
    gh.lazySingleton<_i574.BlutyApi>(
      () => thirdPartyModule.api(gh<_i361.Dio>()),
    );
    gh.factory<_i1004.BluetoothReadinessCubit>(
      () => _i1004.BluetoothReadinessCubit(gh<_i78.BluetoothGateway>()),
    );
    gh.lazySingleton<_i643.AppearanceCubit>(
      () => _i643.AppearanceCubit(gh<_i389.SettingsRepository>()),
    );
    gh.lazySingleton<_i182.LanguageCubit>(
      () => _i182.LanguageCubit(gh<_i389.SettingsRepository>()),
    );
    gh.lazySingleton<_i183.RemoteOpeningRepository>(
      () => _i930.ApiRemoteOpeningRepository(
        gh<_i361.Dio>(),
        gh<_i829.DeviceIdentity>(),
        gh<_i207.Talker>(),
      ),
    );
    gh.lazySingleton<_i571.UnitRepository>(
      () => _i225.ApiUnitRepository(gh<_i574.BlutyApi>()),
    );
    gh.lazySingleton<_i60.AuthRepository>(
      () => _i40.ApiAuthRepository(
        gh<_i574.BlutyApi>(),
        gh<_i364.SessionStore>(),
        gh<_i829.DeviceIdentity>(),
      ),
    );
    gh.factoryParam<_i600.EditMemberCubit, _i969.UnitMember, dynamic>(
      (member, _) => _i600.EditMemberCubit(gh<_i571.UnitRepository>(), member),
    );
    gh.lazySingleton<_i101.EventQueue>(
      () => _i55.ApiEventQueue(
        gh<_i574.BlutyApi>(),
        gh<_i829.DeviceIdentity>(),
        gh<_i230.AppDatabase>(),
        gh<_i207.Talker>(),
      ),
    );
    gh.lazySingleton<_i298.SyncRepository>(
      () => _i740.ApiSyncRepository(
        gh<_i574.BlutyApi>(),
        gh<_i829.DeviceIdentity>(),
        gh<_i230.AppDatabase>(),
        gh<_i1044.ControllerSecretStore>(),
        gh<_i207.Talker>(),
      ),
    );
    gh.factory<_i495.OpeningCubit>(
      () => _i495.OpeningCubit(
        gh<_i78.BluetoothGateway>(),
        gh<_i864.OpeningRepository>(),
        gh<_i298.SyncRepository>(),
        gh<_i173.BiometricRepository>(),
        gh<_i829.DeviceIdentity>(),
        gh<_i101.EventQueue>(),
      ),
    );
    gh.lazySingleton<_i979.SessionCubit>(
      () => _i979.SessionCubit(gh<_i60.AuthRepository>()),
    );
    gh.factory<_i353.LoginCubit>(
      () => _i353.LoginCubit(gh<_i60.AuthRepository>()),
    );
    gh.factory<_i688.UnitAccessesCubit>(
      () => _i688.UnitAccessesCubit(gh<_i571.UnitRepository>()),
    );
    gh.factory<_i735.RemoteOpeningCubit>(
      () => _i735.RemoteOpeningCubit(
        gh<_i183.RemoteOpeningRepository>(),
        gh<_i173.BiometricRepository>(),
        gh<_i60.AuthRepository>(),
      ),
    );
    gh.factory<_i868.ScanCubit>(
      () => _i868.ScanCubit(
        gh<_i78.BluetoothGateway>(),
        gh<_i864.OpeningRepository>(),
        gh<_i298.SyncRepository>(),
      ),
    );
    gh.lazySingleton<_i539.SyncScheduler>(
      () => _i539.SyncScheduler(
        gh<_i298.SyncRepository>(),
        gh<_i60.AuthRepository>(),
        gh<_i979.SessionCubit>(),
        gh<_i895.Connectivity>(),
        gh<_i207.Talker>(),
        gh<_i101.EventQueue>(),
      ),
    );
    gh.factory<_i189.ProfileCubit>(
      () => _i189.ProfileCubit(
        gh<_i424.ProfileRepository>(),
        gh<_i539.SyncScheduler>(),
      ),
    );
    gh.factory<_i128.AddMemberCubit>(
      () => _i128.AddMemberCubit(
        gh<_i571.UnitRepository>(),
        gh<_i539.SyncScheduler>(),
      ),
    );
    gh.factory<_i708.UnitMembersCubit>(
      () => _i708.UnitMembersCubit(
        gh<_i571.UnitRepository>(),
        gh<_i539.SyncScheduler>(),
      ),
    );
    return this;
  }
}

class _$ThirdPartyModule extends _i299.ThirdPartyModule {}
