import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';

void main() {
  setUp(appTalker.cleanHistory);

  test('a successful operation passes its value through', () async {
    expect(await guardFailure(() async => 7), 7);
  });

  test('a Dio transport failure becomes a typed AppFailure', () async {
    await expectLater(
      guardFailure<void>(
        () async => throw DioException(
          requestOptions: RequestOptions(path: '/journal'),
          type: DioExceptionType.connectionError,
        ),
      ),
      throwsA(
        isA<AppFailure>().having(
          (f) => f.reason,
          'reason',
          AppFailureReason.network,
        ),
      ),
    );
  });

  test(
    'a cancelled request becomes a typed failure without a diagnostic log',
    () async {
      await expectLater(
        guardFailure<void>(
          () async => throw DioException(
            requestOptions: RequestOptions(path: '/notifications'),
            type: DioExceptionType.cancel,
          ),
        ),
        throwsA(
          isA<AppFailure>().having(
            (f) => f.reason,
            'reason',
            AppFailureReason.cancelled,
          ),
        ),
      );

      expect(appTalker.history, isEmpty);
    },
  );

  test('a backend envelope failure keeps its business reason', () async {
    await expectLater(
      guardFailure<void>(
        () async => throw DioException(
          requestOptions: RequestOptions(path: '/journal/pin/unlock'),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/journal/pin/unlock'),
            statusCode: 423,
            data: const <String, dynamic>{
              'success': false,
              'message': 'Too many incorrect PIN attempts',
              'error': <String, dynamic>{
                'code': 'AUTH-004',
                'meta': <String, dynamic>{
                  'lockedUntil': '2026-09-28T12:00:00.000Z',
                },
              },
            },
          ),
        ),
      ),
      throwsA(
        isA<AppFailure>()
            .having(
              (f) => f.reason,
              'reason',
              AppFailureReason.journalLockedOut,
            )
            .having(
              (f) => f.lockedUntil,
              'lockedUntil',
              DateTime.utc(2026, 9, 28, 12),
            ),
      ),
    );
  });

  test('a non-transport throwable is still contained', () async {
    await expectLater(
      guardFailure<void>(() async => throw const FormatException('bad json')),
      throwsA(isA<AppFailure>()),
    );
  });

  test(
    'an AppFailure thrown by an inner guard is rethrown unchanged',
    () async {
      const inner = AppFailure(
        AppFailureReason.journalWrongPin,
        attemptsLeft: 2,
      );

      await expectLater(
        guardFailure<void>(
          () async => guardFailure<void>(() async => throw inner),
        ),
        throwsA(same(inner)),
      );
    },
  );

  test('the synchronous guard contains a local failure too', () {
    expect(
      () =>
          guardFailureSync<void>(() => throw const SocketException('no route')),
      throwsA(
        isA<AppFailure>().having(
          (f) => f.reason,
          'reason',
          AppFailureReason.network,
        ),
      ),
    );
  });

  test('no transport object escapes the guard', () async {
    Object? caught;
    try {
      await guardFailure<void>(
        () async => throw DioException(
          requestOptions: RequestOptions(path: '/journal'),
          type: DioExceptionType.receiveTimeout,
        ),
      );
    } catch (error) {
      caught = error;
    }

    expect(caught, isA<AppFailure>());
    expect(caught, isNot(isA<DioException>()));
    expect((caught! as AppFailure).toString(), 'AppFailure(timeout)');
  });
}
