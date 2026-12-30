import 'dart:async';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/transaction_actions.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/widgets/statement_widgets.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/transaction_correction.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _Sent = ({
  String id,
  TransactionCorrection? correction,
  int? revision,
  Completer<Result<PortfolioSnapshot?>> answer,
});

class _Repo extends Fake implements PortfolioRepository {
  final sent = <_Sent>[];
  int reads = 0;
  PortfolioSnapshot book = const PortfolioSnapshot();

  @override
  Stream<PortfolioSnapshot> watchPortfolio({
    required String ownerId,
    required bool isAuthenticated,
  }) {
    reads++;
    return Stream.value(book);
  }

  @override
  Future<Result<PortfolioSnapshot?>> amendTransaction({
    required String ownerId,
    required String transactionId,
    required TransactionCorrection? correction,
    required int? expectedRevision,
  }) {
    final answer = Completer<Result<PortfolioSnapshot?>>();
    sent.add((
      id: transactionId,
      correction: correction,
      revision: expectedRevision,
      answer: answer,
    ));
    return answer.future;
  }
}

// A conciliação diária é outra gravação, com recibo próprio.
class _AlreadyRefreshed implements PortfolioDailyAttempts {
  @override
  Future<bool> reserve(String owner, String day) async => false;
}

class _Market extends Mock implements MarketQuotesRepository {}

final _at = DateTime.utc(2026, 12, 1);

PortfolioTransactionEntity _tx({
  double quantity = 10,
  double total = 100,
  String? externalId,
  TransactionGroup group = TransactionGroup.negociacao,
}) => PortfolioTransactionEntity(
  id: 'tx-1',
  ownerId: 'account-a',
  date: '2026-11-10',
  group: group,
  type: TransactionType.compra,
  ticker: 'TESTE3',
  assetClass: AssetClass.acoesBr,
  quantity: quantity,
  unitPrice: 10,
  totalBrl: total,
  feesBrl: 0,
  status: 'Confirmado',
  notes: 'nota de corretagem',
  externalId: externalId,
  createdAt: _at,
  updatedAt: _at,
);

const _valuation = PortfolioValuationService();

PortfolioSnapshot _book(
  List<PortfolioTransactionEntity> rows, {
  int revision = 7,
  String? recovered,
}) => PortfolioSnapshot(
  transactions: rows,
  revision: revision,
  recoveredOperation: recovered,
);

void main() {
  late _Repo repo;
  late PortfolioBloc bloc;
  late PrivacyCubit privacy;

  Future<void> open(
    WidgetTester tester,
    PortfolioTransactionEntity tx, {
    List<PortfolioTransactionEntity>? ledger,
    double width = 1200,
    bool masked = false,
    Widget? page,
    PortfolioSnapshot? book,
  }) async {
    tester.view.physicalSize = Size(width, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    privacy = PrivacyCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
    await privacy.setMasked(masked);
    addTearDown(privacy.close);
    final market = _Market();
    when(() => market.fetchQuotes(any())).thenAnswer(
      (_) async => Success(
        MarketQuotesBatchEntity(
          quotes: const {},
          liveCount: 0,
          requestedCount: 0,
          fetchedAt: _at,
        ),
      ),
    );
    repo = _Repo();
    bloc = PortfolioBloc(
      repo,
      market,
      _valuation,
      RecordTransactionUseCase(repo, _valuation, const CustomCurveEngine()),
      SaveClassTargetsUseCase(repo),
      PortfolioCommandCoordinator(_AlreadyRefreshed()),
    );
    addTearDown(bloc.close);
    final shown = book ?? _book(ledger ?? [tx]);
    // ignore: invalid_use_of_visible_for_testing_member
    bloc.emit(
      PortfolioState(
        ownerId: 'account-a',
        isAuthenticated: true,
        status: PortfolioLoadStatus.ready,
        snapshot: shown,
        summary: _valuation.computeSummary(shown),
      ),
    );
    await tester.pumpWidget(
      AppPortfolioScope.value(
        value: bloc,
        child: BlocProvider<PrivacyCubit>.value(
          value: privacy,
          child: MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(
              body:
                  page ??
                  Builder(
                    builder: (context) => TextButton(
                      onPressed: () => showTransactionDetail(context, tx),
                      child: const Text('abrir'),
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
    if (page == null) await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.widgetWithText(CntButton, label);
  bool enabled(WidgetTester tester, String label) =>
      tester.widget<CntButton>(button(label)).onPressed != null;
  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate((w) => w is CntTextField && w.label == label),
    matching: find.byType(TextField),
  );
  String text(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).controller!.text;

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(button(label).last);
    await tester.tap(button(label).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> edit(WidgetTester tester, String quantity) async {
    await tap(tester, 'Editar');
    await tester.enterText(field('Quantidade'), quantity);
    await tester.pump();
  }

  testWidgets('um provento calculado, fora do livro, não tem ações', (
    tester,
  ) async {
    await open(tester, _tx(), ledger: const []);
    expect(button('Editar'), findsNothing);
    expect(button('Excluir'), findsNothing);
  });

  for (final (name, tx, reason) in [
    ('importada', _tx(externalId: 'b3-1'), 'foi importada'),
    ('de conversão', _tx(group: TransactionGroup.conversao), 'conversão'),
  ]) {
    testWidgets('movimentação $name mostra o motivo e trava as duas ações', (
      tester,
    ) async {
      await open(tester, tx);
      expect(find.textContaining(reason), findsOneWidget);
      expect(enabled(tester, 'Editar'), isFalse);
      expect(enabled(tester, 'Excluir'), isFalse);
    });
  }

  for (final width in [360.0, 1200.0]) {
    testWidgets('corrige com antes e depois numa só revisão · $width', (
      tester,
    ) async {
      await open(tester, _tx(), width: width);
      await tap(tester, 'Editar');
      expect(text(tester, 'Quantidade'), '10');
      expect(text(tester, 'Total em reais'), '100,00');
      expect(enabled(tester, 'Revisar correção'), isFalse);

      await tester.enterText(field('Quantidade'), '12,5');
      await tester.pump();
      // O total acompanhava a conta e segue acompanhando.
      expect(text(tester, 'Total em reais'), '125,00');
      await tester.enterText(field('Data'), '02/12/2026');
      await tester.pump();
      await tap(tester, 'Revisar correção');
      expect(find.text('10 → 12,5'), findsOneWidget);
      expect(find.text('10/11/2026 → 02/12/2026'), findsOneWidget);
      expect(find.textContaining('muda de mês'), findsOneWidget);
      expect(repo.sent, isEmpty);

      await tap(tester, 'Salvar correção');
      final sent = repo.sent.single;
      expect(sent.id, 'tx-1');
      expect(sent.revision, 7);
      expect(
        sent.correction,
        const TransactionCorrection(
          date: '2026-12-02',
          type: TransactionType.compra,
          quantity: 12.5,
          unitPrice: 10,
          totalBrl: 125,
          feesBrl: 0,
          notes: 'nota de corretagem',
        ),
      );
      sent.answer.complete(
        Success(_book([_tx(quantity: 12.5, total: 125)], revision: 8)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Editar movimentação'), findsNothing);
      expect(button('Excluir'), findsNothing);
      expect(bloc.state.snapshot.revision, 8);
      expect(bloc.state.feedbackMessage, 'Movimentação corrigida.');
      expect(bloc.state.canUndo, isFalse);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('um total informado à parte não muda com a quantidade', (
    tester,
  ) async {
    await open(tester, _tx(total: 103.5));
    await edit(tester, '11');
    expect(text(tester, 'Total em reais'), '103,50');
  });

  testWidgets('campos inválidos não chegam à confirmação', (tester) async {
    await open(tester, _tx());
    await edit(tester, '');
    await tap(tester, 'Revisar correção');
    expect(find.text('Informe uma quantidade maior que zero.'), findsOneWidget);
    expect(repo.sent, isEmpty);
  });

  testWidgets(
    '409 atualiza a carteira, guarda o digitado e pede nova confirmação',
    (tester) async {
      await open(tester, _tx());
      await edit(tester, '12');
      await tap(tester, 'Revisar correção');
      await tap(tester, 'Salvar correção');
      repo.book = _book([_tx()], revision: 9);
      repo.sent.single.answer.complete(
        const Err(
          ServerFailure(message: CntFailureCopy.changed, statusCode: 409),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.reads, 1);
      expect(repo.sent, hasLength(1));
      expect(find.text(CntFailureCopy.reviewAgain), findsOneWidget);
      expect(text(tester, 'Quantidade'), '12');

      await tap(tester, 'Revisar correção');
      await tap(tester, 'Salvar correção');
      expect(repo.sent, hasLength(2));
      expect(repo.sent.last.revision, 9);
      repo.sent.last.answer.complete(Success(_book([_tx()], revision: 10)));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('422 explica a recusa e deixa tentar de novo', (tester) async {
    await open(tester, _tx());
    await edit(tester, '1');
    await tap(tester, 'Revisar correção');
    await tap(tester, 'Salvar correção');
    final message = CntFailureCopy.amendment('position_oversold', null)!;
    repo.sent.single.answer.complete(
      Err(ServerFailure(message: message, statusCode: 422)),
    );
    await tester.pumpAndSettle();
    expect(find.text(message), findsOneWidget);
    expect(repo.reads, 0);
    expect(enabled(tester, 'Revisar correção'), isTrue);
    expect(text(tester, 'Quantidade'), '1');
  });

  testWidgets('resposta perdida bloqueia até a leitura confirmar pelo recibo', (
    tester,
  ) async {
    await open(tester, _tx());
    await edit(tester, '12');
    await tap(tester, 'Revisar correção');
    await tap(tester, 'Salvar correção');
    repo.sent.single.answer.complete(
      const Err(
        NetworkFailure(
          code: 'transaction_uncertain',
          message: CntFailureCopy.uncertainAmendment,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(CntFailureCopy.uncertainAmendment), findsWidgets);
    expect(enabled(tester, 'Revisar correção'), isFalse);
    repo.book = _book([_tx(quantity: 12)], revision: 8, recovered: 'edit');
    await tap(tester, 'Atualizar carteira');
    await tester.pumpAndSettle();
    expect(find.text('Editar movimentação'), findsNothing);
    expect(bloc.state.transactionStatus, PortfolioTransactionStatus.confirmed);
    expect(bloc.state.feedbackMessage, 'Movimentação corrigida.');
    expect(repo.sent, hasLength(1));
  });

  testWidgets('a exclusão mostra o que sai e só grava depois do sim', (
    tester,
  ) async {
    await open(tester, _tx());
    await tap(tester, 'Excluir');
    expect(find.text('Excluir compra?'), findsOneWidget);
    expect(find.text('10/11/2026'), findsWidgets);
    await tap(tester, 'Cancelar');
    expect(repo.sent, isEmpty);
    await tap(tester, 'Excluir');
    await tap(tester, 'Excluir');
    expect(repo.sent.single.correction, isNull);
    repo.sent.single.answer.complete(Success(_book(const [], revision: 8)));
    await tester.pumpAndSettle();
    expect(button('Excluir'), findsNothing);
    expect(bloc.state.feedbackMessage, 'Movimentação excluída.');
    expect(bloc.state.snapshot.transactions, isEmpty);
  });

  testWidgets(
    'com valores ocultos, nem o detalhe nem o formulário os mostram',
    (tester) async {
      await open(tester, _tx(), masked: true);
      expect(find.textContaining('100,00'), findsNothing);
      expect(find.text('nota de corretagem'), findsNothing);
      await tap(tester, 'Editar');
      expect(find.text('Valores ocultos'), findsOneWidget);
      expect(field('Quantidade'), findsNothing);
    },
  );

  testWidgets('a mesma tentativa não grava duas vezes', (tester) async {
    await open(tester, _tx());
    await edit(tester, '12');
    await tap(tester, 'Revisar correção');
    await tap(tester, 'Salvar correção');
    expect(bloc.state.transactionStatus, PortfolioTransactionStatus.pending);
    expect(enabled(tester, 'Revisar correção'), isFalse);
    bloc.add(const PortfolioLiveQuotesRequested());
    await tester.pump(const Duration(milliseconds: 50));
    expect(repo.sent, hasLength(1));
    repo.sent.single.answer.complete(Success(_book([_tx()], revision: 8)));
    await tester.pumpAndSettle();
  });

  testWidgets('o Raio-X abre a movimentação com as mesmas ações', (
    tester,
  ) async {
    final asset = PortfolioAssetEntity(
      id: 'TESTE3',
      ownerId: 'account-a',
      ticker: 'TESTE3',
      name: 'Teste',
      assetClass: AssetClass.rendaFixa,
      sector: 'Teste',
      currency: CurrencyCode.brl,
      quantity: 10,
      avgPrice: 10,
      currentPrice: 10,
      fxRate: 1,
      balanceBrl: 100,
      investedBrl: 100,
      createdAt: _at,
      updatedAt: _at,
    );
    await open(tester, _tx(), page: SecurityRaioXPane(asset: asset));
    await tester.ensureVisible(find.text('Movimentações'));
    await tester.tap(find.text('Movimentações'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('nota de corretagem'));
    await tester.tap(find.text('nota de corretagem'));
    await tester.pumpAndSettle();
    expect(enabled(tester, 'Editar'), isTrue);
    expect(enabled(tester, 'Excluir'), isTrue);
  });

  Future<void> openStatement(
    WidgetTester tester,
    PortfolioSnapshot book,
  ) async {
    getIt.registerFactory(
      () => DividendsLedgerBloc.withoutMarket(
        const DividendLedgerService(DividendsAnalyticsService()),
      ),
    );
    addTearDown(() => getIt.unregister<DividendsLedgerBloc>());
    await open(
      tester,
      _tx(),
      book: book,
      page: DividendsLedgerPage(openLedger: true, history: () => null),
    );
    await tester.tap(find.byType(StatementRecord), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Valor do registro'), findsWidgets);
  }

  testWidgets('o Extrato exclui e volta sem a movimentação', (tester) async {
    await openStatement(tester, _book([_tx()]));
    expect(enabled(tester, 'Editar'), isTrue);
    await tap(tester, 'Excluir');
    await tap(tester, 'Excluir');
    expect(repo.sent.single.id, 'tx-1');
    repo.sent.single.answer.complete(Success(_book(const [], revision: 8)));
    await tester.pumpAndSettle();
    expect(find.byType(StatementRecord), findsNothing);
    expect(find.text('Valor do registro'), findsNothing);
  });

  testWidgets('o Extrato não oferece ações num provento calculado', (
    tester,
  ) async {
    await openStatement(
      tester,
      const PortfolioSnapshot(
        revision: 7,
        dividendsSummary: DividendsConsolidatedSummaryEntity(
          totalAllTimeBrl: 5,
          total12mBrl: 5,
          monthlyAverage12mBrl: 0,
          yoyGrowthPct: 0,
          projectedAnnualBrl: 0,
          monthlySeries: [],
          byTicker: [],
          entries: [
            ConsolidatedDividendEntryEntity(
              id: 'evento#1',
              date: '2026-11-20',
              exDate: '2026-11-10',
              ticker: 'TESTE3',
              assetClass: AssetClass.acoesBr,
              type: 'Dividendo',
              quantity: 10,
              unitAmountNative: .5,
              currency: 'BRL',
              fxRate: 1,
              netTotalBrl: 5,
              source: 'B3',
              label: '',
            ),
          ],
        ),
      ),
    );
    expect(button('Editar'), findsNothing);
    expect(button('Excluir'), findsNothing);
  });
}
