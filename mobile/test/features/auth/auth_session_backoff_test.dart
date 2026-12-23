import 'dart:async';
import 'dart:convert';

import 'package:dco_mobile/core/storage/memory_token_store.dart';
import 'package:dco_mobile/features/auth/data/datasources/mock_auth_remote_datasource.dart';
import 'package:dco_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:dco_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:dco_mobile/features/auth/domain/auth_failure.dart';
import 'package:dco_mobile/features/auth/domain/entities/session.dart';
import 'package:dco_mobile/features/auth/data/datasources/dio_auth_remote_datasource.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class FailingRefresh extends MockAuthRemoteDataSource {
  FailingRefresh(this.failure);
  final AuthFailure failure;

  @override
  Future<Session> refresh({required String refreshToken}) async =>
      throw failure;
}

class DelayedRefresh extends MockAuthRemoteDataSource {
  final entered = Completer<void>();
  final response = Completer<Session>();
  @override
  Future<Session> refresh({required String refreshToken}) {
    entered.complete();
    return response.future;
  }
}

void main() {
  const user = User(
    id: 'owner',
    email: 'owner@test.local',
    username: 'owner',
    role: 'owner',
    plan: 'free',
    status: 'active',
    emailVerified: true,
    mustChangePassword: false,
  );
  test('temporary HTTP failures map to retryable auth failures', () {
    expect(mapStatusToAuthFailure(429, 'Wait'), isA<RateLimitedFailure>());
    expect(
      mapStatusToAuthFailure(503, 'Wait'),
      isA<ServiceUnavailableFailure>(),
    );
  });
  late MemoryTokenStore tokens;
  setUp(() async {
    tokens = MemoryTokenStore();
    await tokens.writeSession(
      accessToken: 'access',
      refreshToken: 'refresh',
      userJson: '{}',
    );
  });

  for (final code in ['unauthenticated', 'invalid_refresh']) {
    test('incomplete cache handles refresh 401 with $code', () async {
      final dio = Dio();
      addTearDown(() => dio.close(force: true));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response(
                  requestOptions: options,
                  statusCode: 401,
                  data: {
                    'error': {'code': code},
                  },
                ),
              ),
            );
          },
        ),
      );
      final repository = AuthRepositoryImpl(
        remote: DioAuthRemoteDataSource(dio),
        tokenStore: tokens,
      );
      if (code == 'invalid_refresh') {
        expect(await repository.restoreSession(), isNull);
        expect(await tokens.readRefreshToken(), isNull);
      } else {
        await expectLater(
          repository.restoreSession(),
          throwsA(isA<NetworkAuthFailure>()),
        );
        expect(await tokens.readRefreshToken(), 'refresh');
      }
    });
  }

  final expired =
      'header.${base64Url.encode(utf8.encode('{"exp":1}'))}.signature';
  final future =
      'header.${base64Url.encode(utf8.encode('{"exp":4102444800}'))}.signature';
  for (final entry in {
    'expired': expired,
    'valid': future,
    'unknown': 'refresh',
  }.entries) {
    test(
      'cached account opens immediately across restarts with ${entry.key} refresh token',
      () async {
        await tokens.writeSession(
          accessToken: 'expired-access',
          refreshToken: entry.value,
          userJson: jsonEncode(user.toJson()),
        );
        for (var restart = 0; restart < 2; restart++) {
          final remote = DelayedRefresh();
          final repository = AuthRepositoryImpl(
            remote: remote,
            tokenStore: tokens,
          );
          final session = await repository.restoreSession().timeout(
            const Duration(seconds: 1),
          );
          expect(session?.user.id, user.id);
          expect(session?.accessToken, 'expired-access');
          expect(remote.entered.isCompleted, isFalse);
          expect(await tokens.readRefreshToken(), entry.value);
        }
      },
    );
  }

  test('a blank owner ID cannot open an offline account', () async {
    await tokens.writeSession(
      accessToken: 'access',
      refreshToken: future,
      userJson: jsonEncode(user.copyWith(id: ' ').toJson()),
    );
    final repository = AuthRepositoryImpl(
      remote: FailingRefresh(const NetworkAuthFailure()),
      tokenStore: tokens,
    );
    await expectLater(
      repository.restoreSession(),
      throwsA(isA<NetworkAuthFailure>()),
    );
  });

  test(
    'a rate-limited restore preserves credentials and surfaces retry failure',
    () async {
      final repository = AuthRepositoryImpl(
        remote: FailingRefresh(const RateLimitedFailure()),
        tokenStore: tokens,
      );
      await expectLater(
        repository.restoreSession(),
        throwsA(isA<RateLimitedFailure>()),
      );
      expect(await tokens.readAccessToken(), 'access');
      expect(await tokens.readRefreshToken(), 'refresh');
    },
  );

  test('a service outage preserves credentials', () async {
    final repository = AuthRepositoryImpl(
      remote: FailingRefresh(const ServiceUnavailableFailure()),
      tokenStore: tokens,
    );
    await expectLater(
      repository.restoreSession(),
      throwsA(isA<ServiceUnavailableFailure>()),
    );
    expect(await tokens.readRefreshToken(), 'refresh');
  });

  for (final failure in <AuthFailure>[
    const NetworkAuthFailure(),
    const RateLimitedFailure(),
    const ServiceUnavailableFailure(),
    const UnknownAuthFailure(),
  ]) {
    test(
      '${failure.code} preserves expired credentials with incomplete cache',
      () async {
        await tokens.writeSession(
          accessToken: 'access',
          refreshToken: expired,
          userJson: '{}',
        );
        final repository = AuthRepositoryImpl(
          remote: FailingRefresh(failure),
          tokenStore: tokens,
        );
        await expectLater(repository.restoreSession(), throwsA(same(failure)));
        expect(await tokens.readRefreshToken(), expired);
      },
    );
  }

  test('refresh restores an incomplete cache after reconnecting', () async {
    final remote = DelayedRefresh();
    final restored = AuthRepositoryImpl(
      remote: remote,
      tokenStore: tokens,
    ).restoreSession();
    await remote.entered.future;
    remote.response.complete(
      const Session(
        accessToken: 'renewed-access',
        refreshToken: 'rotated-refresh',
        user: user,
      ),
    );
    expect((await restored)?.accessToken, 'renewed-access');
    expect(await tokens.readRefreshToken(), 'rotated-refresh');
  });

  for (final failure in <AuthFailure>[
    const InvalidCredentialsFailure(),
    const SessionExpiredFailure(),
    const ForbiddenFailure(),
  ]) {
    test(
      '${failure.code} clears rejected credentials during cache recovery',
      () async {
        final repository = AuthRepositoryImpl(
          remote: FailingRefresh(failure),
          tokenStore: tokens,
        );
        expect(await repository.restoreSession(), isNull);
        expect(await tokens.readUserJson(), isNull);
        expect(await tokens.readRefreshToken(), isNull);
      },
    );
  }
  for (final fails in [false, true]) {
    test(
      'late refresh fails=$fails cannot overwrite or clear a newer account',
      () async {
        final remote = DelayedRefresh();
        final repository = AuthRepositoryImpl(
          remote: remote,
          tokenStore: tokens,
        );
        final restore = repository.restoreSession();
        await remote.entered.future;
        await tokens.clear();
        await tokens.writeSession(
          accessToken: 'new-access',
          refreshToken: 'new-refresh',
          userJson: '{"id":"new"}',
        );
        if (fails) {
          remote.response.completeError(const InvalidCredentialsFailure());
          expect(await restore, isNull);
        } else {
          remote.response.complete(
            Session.fromJson({
              'access_token': 'old-access',
              'refresh_token': 'old-refresh',
              'user': {
                'id': 'old',
                'email': 'old@test.local',
                'username': 'old',
                'role': 'owner',
                'plan': 'free',
                'status': 'active',
                'email_verified': true,
                'must_change_password': false,
              },
            }),
          );
          await expectLater(restore, throwsStateError);
        }
        expect(await tokens.readRefreshToken(), 'new-refresh');
        expect(await tokens.readUserJson(), '{"id":"new"}');
      },
    );
  }
}
