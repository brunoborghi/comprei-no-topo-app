import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/contracts/api_health.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/api_health_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  group('ApiHealthStatus serialization (openapi.yaml)', () {
    test('parses valid /api/health JSON payload', () {
      final json = <String, dynamic>{
        'status': 'ok',
        'service': 'comprei-no-topo-api',
        'version': '2.3.0',
        'aiConfigured': true,
        'timestamp': '2026-12-18T13:00:00.000Z',
      };

      final model = ApiHealthService.parse(json);

      expect(model.status, 'ok');
      expect(model.isOperational, isTrue);
      expect(model.service, 'comprei-no-topo-api');
      expect(model.version, '2.3.0');
      expect(model.aiConfigured, isTrue);
      expect(model.timestamp, DateTime.parse('2026-12-18T13:00:00.000Z'));
    });

    test('tolerates missing optional fields safely', () {
      final model = ApiHealthService.parse(const <String, dynamic>{});

      expect(model.isOperational, isFalse);
      expect(model.service, 'comprei-no-topo-api');
      expect(model.aiConfigured, isFalse);
    });
  });

  group('ApiHealthService', () {
    late _MockDio mockDio;
    late ApiHealthService service;

    setUp(() {
      mockDio = _MockDio();
      service = ApiHealthService(mockDio);
    });

    test(
      'returns Success(ApiHealthStatus) when /api/health responds 200',
      () async {
        when(
          () => mockDio.get<Map<String, dynamic>>(
            '/api/health',
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: '/api/health'),
            statusCode: 200,
            data: const {
              'status': 'ok',
              'service': 'comprei-no-topo-api',
              'version': '2.3.0',
              'aiConfigured': true,
              'timestamp': '2026-12-18T13:00:00.000Z',
            },
          ),
        );

        final result = await service.start().result;

        expect(result, isA<Success<ApiHealthStatus>>());
        expect(result.dataOrNull?.isOperational, isTrue);
      },
    );

    test(
      'cancel reaches the HTTP request and invalid fields return a failure',
      () async {
        late CancelToken token;
        when(
          () => mockDio.get<Map<String, dynamic>>(
            '/api/health',
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((invocation) async {
          token = invocation.namedArguments[#cancelToken] as CancelToken;
          return Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: '/api/health'),
            data: const {'status': 17},
          );
        });
        final check = service.start();
        check.cancel();
        expect(token.isCancelled, isTrue);
        expect((await check.result).failureOrNull?.code, 'invalid_format');
      },
    );

    test('maps DioException timeout to NetworkFailure', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          '/api/health',
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/health'),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      final result = await service.start().result;

      expect(result, isA<Err<ApiHealthStatus>>());
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('maps HTTP 503 response to ServerFailure with statusCode', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          '/api/health',
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/health'),
          type: DioExceptionType.badResponse,
          response: Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: '/api/health'),
            statusCode: 503,
            data: const {'error': 'Service unavailable'},
          ),
        ),
      );

      final result = await service.start().result;

      expect(result, isA<Err<ApiHealthStatus>>());
      final failure = result.failureOrNull as ServerFailure;
      expect(failure.statusCode, 503);
      expect(failure.message, CntFailureCopy.unavailable);
    });
  });
}
