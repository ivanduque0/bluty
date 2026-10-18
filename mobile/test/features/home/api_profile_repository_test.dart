import 'package:bluty/api/generated/bluty_api.dart';
import 'package:bluty/api/generated/clients/app_auth_client.dart';
import 'package:bluty/api/generated/models/app_membership_dto_role.dart';
import 'package:bluty/core/result.dart';
import 'package:bluty/features/auth/domain/auth_failure.dart';
import 'package:bluty/features/home/data/api_profile_repository.dart';
import 'package:bluty/features/home/domain/profile.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockApi extends Mock implements BlutyApi;

class _MockAuthClient extends Mock implements AppAuthClient;

void main() {
  late _MockAuthClient client;
  late ApiProfileRepository repository;

  setUp(() {
    client = _MockAuthClient();
    final api = _MockApi();
    when(() => api.appAuth).thenReturn(client);
    repository = ApiProfileRepository(api);
  });

  test('turns the API profile into the domain one', () async {
    when(() => client.appAuthMe()).thenAnswer((_) async => profileDto);

    expect(
      await repository.profile(),
      const Result<Profile, AuthFailure>.ok(profile),
    );
  });

  test('keeps a role this version of the app does not know', () async {
    final dto = profileDto.copyWith(
      memberships: [
        profileDto.memberships.single.copyWith(
          role: AppMembershipDtoRole.$unknown,
        ),
      ],
    );
    when(() => client.appAuthMe()).thenAnswer((_) async => dto);

    final result = await repository.profile();

    expect(
      (result as Ok<Profile, AuthFailure>).value.memberships.single.role,
      MemberRole.unknown,
    );
  });

  test('says when there is no network', () async {
    when(() => client.appAuthMe()).thenThrow(
      DioException.connectionError(
        requestOptions: RequestOptions(),
        reason: 'offline',
      ),
    );

    expect(
      await repository.profile(),
      const Result<Profile, AuthFailure>.failure(AuthFailure.offline),
    );
  });

  test('any other error is unknown', () async {
    when(() => client.appAuthMe()).thenThrow(
      DioException.badResponse(
        statusCode: 500,
        requestOptions: RequestOptions(),
        response: Response(requestOptions: RequestOptions(), statusCode: 500),
      ),
    );

    expect(
      await repository.profile(),
      const Result<Profile, AuthFailure>.failure(AuthFailure.unknown),
    );
  });
}
