import 'dart:convert';

import 'package:comprei_no_topo_app/features/portfolio/application/transaction_draft.dart';

import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Market extends Fake implements MarketQuotesRepository {}

void main() {
  late Dio dio;
  late PortfolioApiDataSourceImpl api;
  late PortfolioRepositoryImpl repo;
  late int revision;
  late List<RequestOptions> writes;
  late List<Map<String, dynamic>> products, entries, assets, overrides;
  late List<String> lookups;
  late bool loseResponse;
  // Sem gravar: a API não conhece a operação, e a consulta a cancela.
  late bool dropWrite;
  late List<String> cancelled;
  late Map<String, dynamic> receipt;
  final now = DateTime.utc(2026, 12, 26);
  final product = CustomProductEntity(
    id: 'custom-PREV-A',
    ownerId: 'a',
    code: 'PREV-A',
    name: 'Previdência',
    category: 'VGBL',
    institution: 'Banco',
    taxRegime: 'Regressivo',
    curveType: YieldCurveType.ipcaPlus,
    rateValue: 6.5,
    notes: 'Teste',
    createdAt: now,
    updatedAt: now,
  );
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    revision = 7;
    products = [];
    entries = [];
    assets = [];
    overrides = [
      {'id': 'adj', 'ownerId': 'a', 'amount': 1.57},
    ];
    writes = [];
    lookups = [];
    loseResponse = false;
    dropWrite = false;
    cancelled = [];
    dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (r, h) {
          void reply(Map<String, dynamic> data) => h.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: r,
              statusCode: 200,
              data: data,
            ),
          );
          expect(r.extra['expectedOwnerId'], 'a');
          if (r.path.contains('/operations/')) {
            final id = r.path.split('/').last;
            if (r.method == 'DELETE') {
              cancelled.add(id);
              return reply({
                'receipt': {'operationId': id, 'status': 'cancelled'},
              });
            }
            lookups.add(id);
            if (dropWrite) {
              return h.reject(
                DioException(
                  requestOptions: r,
                  type: DioExceptionType.badResponse,
                  response: Response<Map<String, dynamic>>(
                    requestOptions: r,
                    statusCode: 404,
                    data: {'code': 'operation_not_found'},
                  ),
                ),
              );
            }
            return reply({'receipt': receipt});
          }
          if (r.method == 'GET') {
            return reply({
              'ownerId': 'a',
              'customProducts': products,
              'assets': assets,
              'transactions': entries,
              'corporateEventOverrides': overrides,
              'coverage': {
                'status': 'current',
                'revision': revision,
                'projectionRevision': revision,
                'targetRevision': 2,
                'complete': true,
                'rejected': 0,
                'assetCount': assets.length,
                'transactionCount': entries.length,
              },
            });
          }
          expect(r.extra['skipAutomaticRetry'], isTrue);
          expect(
            r.headers['Idempotency-Key'],
            matches(RegExp(r'^[0-9a-f]{32}$')),
          );
          expect(r.headers['X-Expected-Revision'], revision.toString());
          writes.add(r);
          if (dropWrite) {
            return h.reject(
              DioException(
                requestOptions: r,
                type: DioExceptionType.connectionTimeout,
              ),
            );
          }
          final (action, id) = switch (r.path) {
            '/api/v1/portfolio/custom-products' => (
              'custom-product',
              product.id,
            ),
            '/api/v1/portfolio/transactions' => ('add', 'server-id'),
            '/api/v1/portfolio/assets/PREV-A/valuation' => (
              'valuation',
              'PREV-A',
            ),
            '/api/v1/portfolio/reconcile' => ('reconcile', 'reconcile'),
            _ => throw StateError('Rota inesperada ${r.path}'),
          };
          if (action == 'custom-product') {
            products.add({...r.data as Map<String, dynamic>, 'ownerId': 'a'});
          }
          if (action == 'add') {
            entries.add({
              ...r.data as Map<String, dynamic>,
              'id': id,
              'ownerId': 'a',
            });
          }
          if (action == 'valuation') {
            assets.add({
              'ticker': id,
              'manualBalanceBrl': 100.5,
              'ownerId': 'a',
            });
          }
          receipt = {
            'operationId': r.headers['Idempotency-Key'],
            'action': action,
            'transactionId': id,
            'revision': ++revision,
            'recordedAt': now.toIso8601String(),
            'status': 'confirmed',
          };
          if (loseResponse) {
            h.reject(
              DioException(
                requestOptions: r,
                type: DioExceptionType.receiveTimeout,
              ),
            );
            return;
          }
          reply({'receipt': receipt});
        },
      ),
    );
    api = PortfolioApiDataSourceImpl(dio);
    repo = PortfolioRepositoryImpl(
      PortfolioLocalDataSourceImpl(await SharedPreferences.getInstance()),
      api,
    );
  });
  tearDown(() => dio.close());

  test(
    'criação, compra na revisão confirmada e leitura em outro dispositivo',
    () async {
      await api.fetchPortfolio(ownerId: 'a');
      final saved = await repo.upsertCustomProduct(
        ownerId: 'a',
        isAuthenticated: true,
        product: product,
      );
      expect(saved.dataOrNull?.revision, 8);
      expect(writes.single.data, {
        'id': product.id,
        'code': 'PREV-A',
        'name': 'Previdência',
        'category': 'VGBL',
        'institution': 'Banco',
        'taxRegime': 'Regressivo',
        'curveType': 'ipca_plus',
        'rateValue': 6.5,
        'notes': 'Teste',
      });
      final device = PortfolioApiDataSourceImpl(dio);
      final read = await device.fetchPortfolio(ownerId: 'a');
      expect(read.customProducts.single.id, product.id);
      await device.addTransaction(
        PortfolioTransactionEntity(
          id: 'local',
          ownerId: 'a',
          date: '2026-12-26',
          group: TransactionGroup.fluxoExterno,
          type: TransactionType.aporte,
          ticker: product.code,
          assetClass: AssetClass.previdenciaOutros,
          totalBrl: 100,
          feesBrl: 0,
          status: 'Confirmado',
          notes: '',
          createdAt: now,
          updatedAt: now,
          customProductId: read.customProducts.single.id,
        ),
      );
      expect(writes.last.data['customProductId'], product.id);
      expect(writes.last.headers['X-Expected-Revision'], '8');
      final book = await api.fetchPortfolio(ownerId: 'a');
      expect(book.transactions.single.id, 'server-id');
      final backup = jsonDecode(
        const PortfolioExportService().buildJsonBackup(book),
      ) as Map;
      expect(backup['corporateEventOverrides'], overrides);
      expect(backup['targetRevision'], 2);
    },
  );

  for (final inline in [false, true]) {
    test(
      'cadastro ${inline ? 'no lançamento' : 'no painel'} e compra usam a confirmação do produto',
      () async {
        const valuation = PortfolioValuationService();
        final bloc = PortfolioBloc(
          repo,
          _Market(),
          valuation,
          RecordTransactionUseCase(repo, valuation, const CustomCurveEngine()),
          SaveClassTargetsUseCase(repo),
          PortfolioCommandCoordinator(),
        );
        addTearDown(bloc.close);
        bloc.add(
          const PortfolioSubscriptionRequested(
            ownerId: 'a',
            isAuthenticated: true,
          ),
        );
        await bloc.stream.firstWhere(
          (s) => s.status == PortfolioLoadStatus.ready,
        );
        if (!inline) bloc.add(PortfolioCustomProductSaved(product));
        bloc.add(
          PortfolioTransactionRecorded(
            TransactionDraft(
              date: '2026-12-26',
              type: TransactionType.aporte,
              ticker: product.code,
              assetName: product.name,
              assetClass: AssetClass.previdenciaOutros,
              sector: 'Previdência',
              currency: CurrencyCode.brl,
              quantity: 1,
              unitPrice: 100,
              totalBrl: 100,
              feesBrl: 0,
              notes: '',
              customProductId: product.id,
              newCustomProduct: inline ? product : null,
              yieldCurve: YieldCurveConfig(
                curveType: product.curveType,
                rateValue: product.rateValue,
                cdiReferencePct: 11.25,
                ipcaReferencePct: 4.5,
              ),
              originOwnerId: 'a',
              originAuthenticated: true,
            ),
          ),
        );
        final finished = await bloc.stream.firstWhere(
          (s) => s.transactionStatus == PortfolioTransactionStatus.confirmed,
        );
        expect(writes.map((w) => w.path), [
          '/api/v1/portfolio/custom-products',
          '/api/v1/portfolio/transactions',
        ]);
        expect(writes.map((w) => w.headers['X-Expected-Revision']), ['7', '8']);
        expect(finished.snapshot.revision, 9);
        expect(
          finished.snapshot.transactions.single.customProductId,
          product.id,
        );
        expect(
          finished.snapshot.transactions.single.yieldCurve?.rateValue,
          6.5,
        );
      },
    );
  }

  test(
    'recibo de valuation perdido impede reenvio até a leitura compatível',
    () async {
      await api.fetchPortfolio(ownerId: 'a');
      loseResponse = true;
      await expectLater(
        api.updateAssetValuation(
          ownerId: 'a',
          ticker: 'prev-a',
          manualBalanceBrl: 100.5,
        ),
        throwsA(isA<DioException>()),
      );
      await expectLater(api.reconcilePortfolio(ownerId: 'a'), throwsStateError);
      expect(writes, hasLength(1));
      final read = await PortfolioApiDataSourceImpl(dio)
          .fetchPortfolio(ownerId: 'a');
      expect(read.recoveredOperation, 'valuation');
      expect(lookups, [writes.single.headers['Idempotency-Key']]);
      expect(read.assets.single.manualBalanceBrl, 100.5);
      expect(writes, hasLength(1));
    },
  );

  for (final saved in [true, false]) {
    test(
      'recálculo sem resposta e ${saved ? 'gravado mostra a carteira nova' : 'não gravado avisa a falha'}, sem reenviar',
      () async {
        const valuation = PortfolioValuationService();
        final bloc = PortfolioBloc(
          repo,
          _Market(),
          valuation,
          RecordTransactionUseCase(repo, valuation, const CustomCurveEngine()),
          SaveClassTargetsUseCase(repo),
          PortfolioCommandCoordinator(),
        );
        addTearDown(bloc.close);
        bloc.add(
          const PortfolioSubscriptionRequested(
            ownerId: 'a',
            isAuthenticated: true,
          ),
        );
        await bloc.stream.firstWhere(
          (s) => s.status == PortfolioLoadStatus.ready,
        );
        loseResponse = saved;
        dropWrite = !saved;
        bloc.add(const PortfolioReconcileRequested());
        final state = await bloc.stream.firstWhere(
          (s) => s.status != PortfolioLoadStatus.refreshing,
        );

        expect(
          state.status,
          saved ? PortfolioLoadStatus.ready : PortfolioLoadStatus.failure,
        );
        expect(state.readFailed, !saved);
        expect(state.snapshot.revision, saved ? 8 : 7);
        final id = writes.single.headers['Idempotency-Key'];
        expect(lookups, [id]);
        expect(cancelled, saved ? isEmpty : [id]);
      },
    );
  }

  test(
    'produto não é confirmado só por uma revisão sem o ID do recibo',
    () async {
      await api.fetchPortfolio(ownerId: 'a');
      loseResponse = true;
      await repo.upsertCustomProduct(
        ownerId: 'a',
        isAuthenticated: true,
        product: product,
      );
      final saved = products.removeLast();
      await expectLater(api.fetchPortfolio(ownerId: 'a'), throwsStateError);
      products.add(saved);
      expect(
        (await api.fetchPortfolio(ownerId: 'a')).recoveredOperation,
        'custom-product',
      );
      expect(writes, hasLength(1));
    },
  );

  test(
    'rejeita produto ou ajuste de outro titular antes de publicar',
    () async {
      products.add({'id': 'p', 'ownerId': 'b'});
      await expectLater(
        api.fetchPortfolio(ownerId: 'a'),
        throwsFormatException,
      );
      products.clear();
      overrides.single['ownerId'] = 'b';
      await expectLater(
        api.fetchPortfolio(ownerId: 'a'),
        throwsFormatException,
      );
    },
  );

  test(
    'recibo de outro produto não libera nem confirma o comando pendente',
    () async {
      await api.fetchPortfolio(ownerId: 'a');
      loseResponse = true;
      await repo.upsertCustomProduct(
        ownerId: 'a',
        isAuthenticated: true,
        product: product,
      );
      receipt['transactionId'] = 'produto-trocado';
      await expectLater(
        api.fetchPortfolio(ownerId: 'a'),
        throwsFormatException,
      );
      await expectLater(api.reconcilePortfolio(ownerId: 'a'), throwsStateError);
      receipt['transactionId'] = product.id;
      expect(
        (await api.fetchPortfolio(ownerId: 'a')).recoveredOperation,
        'custom-product',
      );
      expect(writes, hasLength(1));
    },
  );

  test('visitante lê e grava apenas a demonstração local', () async {
    final user = await repo
        .watchPortfolio(ownerId: 'guest', isAuthenticated: false)
        .first;
    final result = await repo.upsertCustomProduct(
      ownerId: 'guest',
      isAuthenticated: false,
      product: user.customProducts.first,
    );
    expect(result.dataOrNull?.customProducts, user.customProducts);
    expect(writes, isEmpty);
  });
}
