import 'dart:convert';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/repositories/ai_import_export_repository_impl.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/device_transfer_files.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/ai_import_export_repository.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_deduplication_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Preview extends Mock implements AiImportExportRepository {}

class _Portfolio extends Mock implements PortfolioRepository {}

class _Local extends Mock implements PortfolioLocalDataSource {}

class _Record extends Mock implements RecordTransactionUseCase {}

void main() {
  late Dio dio;
  late AiImportExportRepositoryImpl repository;
  late List<RequestOptions> requests;
  late List<RequestInterceptorHandler> handlers;
  Future<void> settle() async => Future<void>.delayed(Duration.zero);
  Future<void> received(int count) async {
    for (var i = 0; i < 100 && requests.length < count; i++) {
      await settle();
    }
    expect(requests, hasLength(count));
  }

  setUp(() {
    dio = Dio();
    requests = [];
    handlers = [];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          requests.add(request);
          handlers.add(handler);
        },
      ),
    );
    repository = AiImportExportRepositoryImpl(
      dio,
      LocalFileParserAndExporter(const PortfolioExportService()),
    );
  });
  tearDown(() async {
    for (final (i, handler) in handlers.indexed) {
      handler.resolve(
        Response(
          requestOptions: requests[i],
          statusCode: 200,
          data: <String, dynamic>{},
        ),
      );
    }
    await settle();
    dio.close();
  });
  test('E07 · progresso interrompido cancela somente a consulta', () async {
    final op = CancellationSignal();
    final ds = PortfolioApiDataSourceImpl(dio);
    final work = ds.importProgress('a', 'test', cancellation: op);
    await received(1);
    expect(requests.single.method, 'GET');
    expect(requests.single.extra['expectedOwnerId'], 'a');
    final stopped = expectLater(
      work,
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.cancel,
        ),
      ),
    );
    op.cancel();
    await stopped;
    expect(requests.single.cancelToken?.isCancelled, isTrue);
  });
  test('E10 · cancelamento do progresso retorna uma falha tipada', () async {
    final op = CancellationSignal();
    final portfolio = PortfolioRepositoryImpl(
      _Local(),
      PortfolioApiDataSourceImpl(dio),
    );
    final work = portfolio.importProgress('A', 'test', cancellation: op);
    await received(1);
    op.cancel();
    final result = await work;
    expect(result.failureOrNull?.code, 'cancelled');
    expect(requests.single.cancelToken?.isCancelled, isTrue);
  });
  test(
    'E07 · cancelar o progresso no BLoC impede a leitura da prévia',
    () async {
      final local = _Local();
      final portfolio = PortfolioRepositoryImpl(
        local,
        PortfolioApiDataSourceImpl(dio),
      );
      final preview = _Preview();
      final bloc = SmartImportBloc(
        preview,
        const ImportDeduplicationService(),
        _Record(),
        portfolio,
        PortfolioCommandCoordinator(),
        DeviceTransferFiles(),
      );
      addTearDown(bloc.close);
      bloc.add(
        SmartImportFileSelected(
          ownerId: 'A',
          fileName: 'x.csv',
          bytes: utf8.encode('dados'),
          existingSnapshot: const PortfolioSnapshot(),
        ),
      );
      await received(1);
      expect(requests.single.method, 'GET');
      expect(requests.single.extra['expectedOwnerId'], 'A');
      expect(requests.single.path, startsWith('/api/v1/portfolio/imports/'));
      final idle = bloc.stream.firstWhere((s) => s is SmartImportIdle);
      bloc.add(const SmartImportReset());
      await idle;
      await settle();
      expect(requests.single.cancelToken?.isCancelled, isTrue);
      expect(bloc.state, isA<SmartImportIdle>());
      verifyZeroInteractions(preview);
      verifyZeroInteractions(local);
    },
  );
  const briefing = AiMarketBriefingRequested(
    portfolioTickers: ['TEST3'],
    allocationSummary: {},
    headlines: [],
    focus: [],
  );
  test(
    'E07 · trocar o ativo preserva o boletim e fechar cancela ambos',
    () async {
      final date = DateTime.utc(2026);
      final asset = AiAssetAnalysisRequested(
        asset: PortfolioAssetEntity(
          id: 'test',
          ownerId: 'A',
          ticker: 'TEST3',
          name: 'Teste',
          assetClass: AssetClass.acoesBr,
          sector: 'Teste',
          currency: CurrencyCode.brl,
          quantity: 1,
          avgPrice: 10,
          currentPrice: 12,
          fxRate: 1,
          balanceBrl: 12,
          investedBrl: 10,
          createdAt: date,
          updatedAt: date,
        ),
      );
      final bloc = AiAnalystBloc(repository);
      bloc.add(briefing);
      await received(1);
      bloc.add(asset);
      await received(2);
      bloc.add(asset);
      await received(3);
      expect(requests.map((r) => r.cancelToken?.isCancelled), [
        false,
        true,
        false,
      ]);
      await bloc.close();
      expect(requests.every((r) => r.cancelToken?.isCancelled == true), isTrue);
    },
  );
  test('E07 · substituir o boletim cancela o transporte anterior', () async {
    final bloc = AiAnalystBloc(repository);
    addTearDown(bloc.close);
    bloc.add(briefing);
    await received(1);
    bloc.add(briefing);
    await received(2);
    expect(requests, hasLength(2));
    expect(requests.first.cancelToken?.isCancelled, isTrue);
    expect(requests.last.cancelToken?.isCancelled, isFalse);
  });
  test('E07 · fechar o analista interrompe o boletim', () async {
    final bloc = AiAnalystBloc(repository);
    bloc.add(briefing);
    await received(1);
    await bloc.close();
    expect(requests.single.cancelToken?.isCancelled, isTrue);
  });
  for (final close in [false, true]) {
    test(
      'E07 · ${close ? 'fechar' : 'cancelar'} a prévia encerra a chamada de IA',
      () async {
        final bloc = SmartImportBloc(
          repository,
          const ImportDeduplicationService(),
          _Record(),
          _Portfolio(),
          PortfolioCommandCoordinator(),
          DeviceTransferFiles(),
        );
        addTearDown(bloc.close);
        bloc.add(
          SmartImportFileSelected(
            fileName: 'privado.csv',
            bytes: utf8.encode('coluna;outra\nconteudo-sintetico;12345'),
            existingSnapshot: const PortfolioSnapshot(),
          ),
        );
        await received(1);
        expect(requests.single.path, '/api/ai/analyze-import');
        expect(
          jsonEncode(requests.single.data),
          isNot(contains('conteudo-sintetico')),
        );
        expect(
          jsonEncode(requests.single.data),
          isNot(contains('privado.csv')),
        );
        if (close) {
          await bloc.close();
        } else {
          bloc.add(const SmartImportReset());
          await settle();
          expect(bloc.state, isA<SmartImportIdle>());
        }
        expect(requests.single.cancelToken?.isCancelled, isTrue);
      },
    );
  }
}
