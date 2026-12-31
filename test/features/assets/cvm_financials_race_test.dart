import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/cvm_financials_section.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/market_intelligence_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

const _missing = ReadingMissing<CvmFinancialsEntity>(ReadingGap.notAvailable);

class _Remote extends Mock implements MarketRemoteDataSource {}

CvmFinancialsEntity data(String ticker, String company) => CvmFinancialsEntity(
  ticker: ticker,
  companyName: company,
  source: 'synthetic',
  updatedAt: '2026-12-26',
  ratios: const CvmRatiosEntity(),
  incomes: const [],
  balances: const [],
  cashFlows: const [],
  documents: const [],
);

void main() {
  late _Remote remote;
  late CvmFinancialsBloc bloc;
  late List<Completer<Reading<CvmFinancialsEntity>>> requests;
  late List<CancelToken?> tokens;
  late List<String> symbols;
  setUpAll(() => registerFallbackValue(StatementPeriod.annual));
  setUp(() {
    remote = _Remote();
    requests = [];
    tokens = [];
    symbols = [];
    when(
      () => remote.getFinancials(
        any(),
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((call) {
      symbols.add(call.positionalArguments.first as String);
      tokens.add(call.namedArguments[#cancelToken] as CancelToken?);
      final pending = Completer<Reading<CvmFinancialsEntity>>();
      requests.add(pending);
      return pending.future;
    });
    getIt.registerFactory<CvmFinancialsBloc>(
      () => bloc = CvmFinancialsBloc(MarketIntelligenceRepositoryImpl(remote)),
    );
    addTearDown(() async {
      await getIt.unregister<CvmFinancialsBloc>();
    });
  });
  test('CVM preserva a empresa atual quando a resposta do ativo anterior chega por último', () async {
    final current = getIt<CvmFinancialsBloc>();
    addTearDown(current.close);
    Future<void> select(String ticker) async {
      final started = current.stream.firstWhere(
        (state) => state.loading && state.ticker == ticker,
      );
      current.add(CvmTickerChanged(ticker));
      await started;
    }

    await select('AAAA3');
    await select('BBBB4');
    final ready = current.stream.firstWhere((state) => state.data != null);
    requests.last.complete(ReadingReady(data('BBBB4', 'Atual')));
    expect((await ready).data?.ticker, 'BBBB4');
    requests.first.complete(ReadingReady(data('AAAA3', 'Anterior')));
    await Future<void>.delayed(Duration.zero);
    expect(
      [current.state.ticker, current.state.data?.ticker],
      ['BBBB4', 'BBBB4'],
    );
    await select('AAAA3');
    expect(symbols, ['AAAA3', 'BBBB4', 'AAAA3']);
    requests.last.complete(_missing);
    await current.stream.firstWhere((state) => state.notFound);
  });

  Future<void> show(WidgetTester tester, String ticker) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: CvmFinancialsSection(ticker: ticker),
          ),
        ),
      ),
    );
    // switchMap awaits cancellation of the previous stream outside the frame.
    await tester.runAsync(() async {});
    await tester.pump();
  }

  /// Antes de o esqueleto aparecer não há quadro agendado: o primeiro `pump` só
  /// entrega a resposta, e o segundo desenha.
  Future<void> deliver(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  for (final response in ['success', 'empty', 'error']) {
    testWidgets('CVM ignora $response tardio após trocar de empresa', (
      tester,
    ) async {
      await show(tester, 'aaaa3.sa');
      await show(tester, 'BBBB4');
      expect(symbols, ['AAAA3', 'BBBB4']);
      requests.last.complete(ReadingReady(data('BBBB4', 'Empresa atual')));
      await deliver(tester);
      expect(find.textContaining('Empresa atual'), findsOneWidget);
      if (response == 'error') {
        requests.first.completeError(StateError('anterior'));
      } else {
        requests.first.complete(
          response == 'empty'
              ? _missing
              : ReadingReady(data('AAAA3', 'Anterior')),
        );
      }
      await tester.pump();
      expect([bloc.state.ticker, bloc.state.data?.ticker], ['BBBB4', 'BBBB4']);
      expect(bloc.state.failure, isNull);
      expect(find.textContaining('Empresa atual'), findsOneWidget);
      expect(find.textContaining('Anterior'), findsNothing);
      expect(tokens.first?.isCancelled, isTrue);
    });
  }
  testWidgets(
    'CVM A → B → A descarta a primeira geração e limpa a tela na troca',
    (tester) async {
      await show(tester, 'AAAA3');
      await show(tester, 'BBBB4');
      requests[1].complete(ReadingReady(data('BBBB4', 'Segunda empresa')));
      await deliver(tester);
      expect(find.textContaining('Segunda empresa'), findsOneWidget);
      await show(tester, 'AAAA3');
      expect(find.textContaining('Segunda empresa'), findsNothing);
      expect(symbols, [
        'AAAA3',
        'BBBB4',
        'AAAA3',
      ], reason: bloc.state.toString());
      requests.last.complete(ReadingReady(data('AAAA3', 'Revisão nova')));
      await tester.pump();
      requests.first.complete(ReadingReady(data('AAAA3', 'Revisão antiga')));
      await tester.pump();
      expect(find.textContaining('Revisão nova'), findsOneWidget);
      expect(bloc.state.data?.companyName, 'Revisão nova');
    },
  );
  testWidgets('CVM cancela ao sair da B3 e ao fechar a seção', (tester) async {
    await show(tester, 'AAAA3');
    await show(tester, 'AAPL');
    expect(symbols, ['AAAA3']);
    expect(tokens.first?.isCancelled, isTrue);
    requests.first.complete(ReadingReady(data('AAAA3', 'Anterior')));
    await tester.pump();
    expect(bloc.state.data, isNull);
    await show(tester, 'BBBB4');
    expect(symbols, ['AAAA3', 'BBBB4']);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(tokens.last?.isCancelled, isTrue);
    requests.last.completeError(StateError('após fechar'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
  testWidgets('CVM não exibe uma resposta com ticker divergente', (
    tester,
  ) async {
    await show(tester, 'AAAA3');
    requests.first.complete(ReadingReady(data('BBBB4', 'Incorreta')));
    await tester.pump();
    expect(bloc.state.data, isNull);
    expect(bloc.state.failure, isNotNull);
    expect(find.textContaining('Incorreta'), findsNothing);
  });
  testWidgets('CVM diferencia dado ausente de falha atual', (tester) async {
    await show(tester, 'AAAA3');
    requests.first.complete(_missing);
    await tester.pump();
    expect(bloc.state.notFound, isTrue);
    expect(bloc.state.failure, isNull);
    await show(tester, 'BBBB4');
    requests.last.completeError(StateError('erro atual'));
    await tester.pump();
    expect(bloc.state.notFound, isFalse);
    expect(bloc.state.failure, isNotNull);
  });

  testWidgets('documento da CVM sem endereço é conteúdo, com endereço abre', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(720, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.light(),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: CvmFinancialsSection(ticker: 'AAAA3'),
          ),
        ),
      ),
    );
    await tester.pump();
    requests.last.complete(
      const ReadingReady(
        CvmFinancialsEntity(
          ticker: 'AAAA3',
          companyName: 'Empresa',
          source: 'synthetic',
          updatedAt: '2026-12-26',
          ratios: CvmRatiosEntity(),
          incomes: [],
          balances: [],
          cashFlows: [],
          documents: [
            CvmDocumentItemEntity(
              id: '1',
              category: 'ITR',
              title: 'Com arquivo',
              date: '2026-11-07',
              url: 'https://example.com/itr.pdf',
            ),
            CvmDocumentItemEntity(
              id: '2',
              category: 'Fato relevante',
              title: 'Sem arquivo',
              date: '2026-08-07',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Documentos'));
    await tester.pumpAndSettle();

    CntDataRow row(String title) => tester.widget<CntDataRow>(
      find.ancestor(of: find.text(title), matching: find.byType(CntDataRow)),
    );
    expect(row('Com arquivo').onTap, isNotNull);
    expect(row('Sem arquivo').onTap, isNull);
    expect(find.textContaining('sem arquivo para abrir'), findsOneWidget);
  });
}
