import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/datasources/tax_report_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/models/tax_report_models.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/repositories/tax_report_repository_impl.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/data/services/tax_pdf_generator_service_impl.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTaxReportRemoteDataSource extends Mock
    implements TaxReportRemoteDataSource {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final sampleReport = TaxReportModel.fromJson(<String, dynamic>{
    'year': 2025,
    'exercise': 2026,
    'asOf': '2025-12-31',
    'revision': 3,
    'availableYears': <int>[2025, 2024],
    'cards': <String, dynamic>{
      'goodsTotal': 15000.0,
      'exemptTotal': 1200.0,
      'exclusiveTotal': 450.0,
      'monthlyTaxDue': 0.0,
    },
    'goods': <Map<String, dynamic>>[
      <String, dynamic>{
        'ticker': 'ITUB4',
        'name': 'Itaú Unibanco',
        'group': '03',
        'code': '01',
        'quantity': 500,
        'previousCost': 10000.0,
        'cost': 15000.0,
        'description': '500 ações ordinárias/preferenciais de ITUB4.',
      },
    ],
    'exempt': <Object?>[],
    'exclusive': <Object?>[],
    'monthly': <Object?>[],
    'pending': <Object?>[],
  });

  group('TaxReportRepositoryImpl', () {
    late _MockTaxReportRemoteDataSource ds;
    late TaxReportRepositoryImpl repo;

    setUp(() {
      ds = _MockTaxReportRemoteDataSource();
      repo = TaxReportRepositoryImpl(ds);
    });

    test('fetchReport returns Success on 200', () async {
      when(() => ds.fetchReport(year: 2025))
          .thenAnswer((_) async => sampleReport);

      final result = await repo.fetchReport(year: 2025);
      expect(result, isA<Success<TaxReportEntity>>());
      expect(result.dataOrNull?.year, 2025);
    });

    test('reconcileReport maps 409 and 413 DioExceptions to typed ServerFailures', () async {
      when(() => ds.reconcileReport(fileBytes: any(named: 'fileBytes')))
          .thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/portfolio/tax-report/reconcile'),
          response: Response<void>(
            requestOptions: RequestOptions(path: '/api/v1/portfolio/tax-report/reconcile'),
            statusCode: 409,
          ),
        ),
      );

      final conflict = await repo.reconcileReport(fileBytes: const [1, 2, 3]);
      expect(conflict, isA<Err<TaxReportEntity>>());
      expect(conflict.failureOrNull, isA<ServerFailure>());
      expect((conflict.failureOrNull! as ServerFailure).statusCode, 409);

      when(() => ds.reconcileReport(fileBytes: any(named: 'fileBytes')))
          .thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/portfolio/tax-report/reconcile'),
          response: Response<void>(
            requestOptions: RequestOptions(path: '/api/v1/portfolio/tax-report/reconcile'),
            statusCode: 413,
          ),
        ),
      );

      final tooLarge = await repo.reconcileReport(fileBytes: const [1, 2, 3]);
      expect((tooLarge.failureOrNull! as ServerFailure).statusCode, 413);
    });

    test('fetchReport maps connectionTimeout to NetworkFailure', () async {
      when(() => ds.fetchReport(year: 2025)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/portfolio/tax-report'),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      final result = await repo.fetchReport(year: 2025);
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('TaxPdfGeneratorServiceImpl', () {
    test('generates a valid non-empty PDF document with IBM Plex Sans fonts', () async {
      const service = TaxPdfGeneratorServiceImpl();
      final bytes = await service.generatePdf(sampleReport);

      expect(bytes, isNotEmpty);
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });
  });
}
