import 'dart:async';

import 'package:comprei_no_topo_app/app/insights/asset.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/earnings_note.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/thesis_drafts.dart';
import 'package:comprei_no_topo_app/features/insights/domain/usecases/insights_usecases.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_ai_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/thesis_copy.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/fake_insights_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/raiox_fixture.dart';

class _Portfolio extends Cubit<PortfolioState> implements PortfolioBloc {
  _Portfolio(super.initialState);

  void show(PortfolioState state) => emit(state);

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

class _Settings extends Cubit<SettingsState> implements SettingsCubit {
  _Settings(super.initialState);

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

final _day = DateTime(2026, 12, 20);
final _note = EarningsNote(
  ticker: raioxStock,
  quarter: '3T26',
  generatedAt: _day,
  headline: 'Lucro maior com receita parada',
  changes: const ['O lucro subiu.', 'A receita parou.', 'A dívida caiu.'],
  attention: 'A margem subiu por corte de despesas.',
);

PortfolioState _state(String owner, {bool held = true}) => PortfolioState(
  ownerId: owner,
  isAuthenticated: true,
  status: PortfolioLoadStatus.ready,
  snapshot: held
      ? raioxSnapshot()
      : const PortfolioSnapshot(assets: [], transactions: []),
);

/// A tese e o balanço ligados à API, como o app os entrega ao Raio-X.
void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  late FakeInsightsRepository api;
  late _Portfolio portfolio;

  /// A aba do Raio-X em que o bloco está.
  late ValueNotifier<bool> visible;

  void put<T extends Object>(T value) {
    if (getIt.isRegistered<T>()) getIt.unregister<T>();
    getIt.registerSingleton<T>(value);
    addTearDown(() => getIt.unregister<T>());
  }

  Future<void> show(
    WidgetTester tester, {
    required bool thesis,
    bool held = true,
    bool aiEnabled = true,
    List<Thesis> theses = const [],
  }) async {
    api = FakeInsightsRepository(note: _note, theses: theses, now: () => _day);
    put(LoadTheses(api));
    put(SaveThesis(api));
    put(DeleteThesis(api));
    put(CheckThesis(api));
    put(ThesisDrafts(generation: () => 1));
    visible = ValueNotifier(true);
    addTearDown(visible.dispose);
    put(LoadEarningsNote(api));
    portfolio = _Portfolio(_state('uid', held: held));
    final settings = _Settings(
      SettingsState(
        settings: RemoteSettings(aiEnabled: aiEnabled),
        sessions: SettingsState.initial(_day).sessions,
      ),
    );
    addTearDown(portfolio.close);
    addTearDown(settings.close);
    final PortfolioAssetEntity asset = raioxAsset(raioxStock);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<SettingsCubit>.value(value: settings),
          AppPortfolioScope.value(value: portfolio),
        ],
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: ValueListenableBuilder(
                valueListenable: visible,
                builder: (context, shown, _) => !shown
                    ? const Text('outra aba')
                    : (thesis
                              ? assetInsights.thesis(context, asset: asset)
                              : assetInsights.earningsNote(
                                  context,
                                  asset: asset,
                                )) ??
                          const Text('sem bloco'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field() => find.byType(EditableText);

  testWidgets('escrever a tese: o aviso vem antes do envio', (tester) async {
    await show(tester, thesis: true);
    expect(find.text(ThesisCopy.privacy), findsOneWidget);
    expect(api.calls, ['loadTheses']);
    await tester.enterText(field(), 'Paga proventos todo ano.');
    await tester.tap(find.text(ThesisCopy.save));
    await tester.pumpAndSettle();
    expect(field(), findsNothing);
    expect(find.text('Paga proventos todo ano.'), findsOneWidget);
    expect(find.text('Sem dado para conferir'), findsOneWidget);
  });

  for (final saved in [false, true]) {
    testWidgets(
      'trocar de aba mantém o texto digitado, ${saved ? 'com' : 'sem'} tese',
      (tester) async {
        await show(
          tester,
          thesis: true,
          theses: [
            if (saved)
              Thesis(
                ticker: raioxStock,
                text: 'A gravada.',
                version: 1,
                updatedAt: _day,
              ),
          ],
        );
        Future<void> leaveAndReturn() async {
          visible.value = false;
          await tester.pumpAndSettle();
          expect(field(), findsNothing);
          visible.value = true;
          await tester.pumpAndSettle();
        }

        if (saved) {
          await tester.tap(find.text(ThesisCopy.edit));
          await tester.pumpAndSettle();
        }
        await tester.enterText(field(), 'Pela metade');
        await leaveAndReturn();
        expect(find.text('Pela metade'), findsOneWidget);
        expect(api.calls.where((call) => call.startsWith('save')), isEmpty);
        if (saved) {
          await tester.tap(find.text(ThesisCopy.cancel));
        } else {
          await tester.tap(find.text(ThesisCopy.save));
        }
        await tester.pumpAndSettle();
        await leaveAndReturn();
        expect(field(), findsNothing);
        expect(find.text(saved ? 'A gravada.' : 'Pela metade'), findsOneWidget);
      },
    );
  }

  testWidgets('falha ao gravar: o texto continua, e dá para tentar de novo', (
    tester,
  ) async {
    await show(tester, thesis: true);
    api.failure = const NetworkFailure();
    await tester.enterText(field(), 'Paga proventos todo ano.');
    await tester.tap(find.text(ThesisCopy.save));
    await tester.pumpAndSettle();
    expect(find.text(ThesisCopy.saveFailed), findsOneWidget);
    expect(find.text('Paga proventos todo ano.'), findsOneWidget);
    api.failure = null;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(field(), findsNothing);
  });

  testWidgets('primeira gravação em conflito: a atual e o texto digitado', (
    tester,
  ) async {
    await show(tester, thesis: true);
    api.theses[raioxStock] = Thesis(
      ticker: raioxStock,
      text: 'Do celular.',
      version: 1,
      updatedAt: _day,
    );
    await tester.enterText(field(), 'Da Web.');
    await tester.tap(find.text(ThesisCopy.save));
    await tester.pumpAndSettle();
    expect(find.text(ThesisCopy.conflict), findsOneWidget);
    expect(find.text('Do celular.'), findsOneWidget);
    expect(find.text('Da Web.'), findsOneWidget);
    // Cancelar fica com a atual, e o aviso não volta na próxima edição.
    await tester.tap(find.text(ThesisCopy.cancel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ThesisCopy.edit));
    await tester.pumpAndSettle();
    expect(find.text(ThesisCopy.conflict), findsNothing);
  });

  testWidgets('troca de conta: nada da anterior fica na tela', (tester) async {
    await show(
      tester,
      thesis: true,
      theses: [
        Thesis(
          ticker: raioxStock,
          text: 'Da primeira conta.',
          version: 1,
          updatedAt: _day,
        ),
      ],
    );
    expect(find.text('Da primeira conta.'), findsOneWidget);
    api.theses.clear();
    final gate = Completer<void>();
    api.hold = gate.future;
    portfolio.show(_state('outra'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Da primeira conta.'), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text(ThesisCopy.question), findsOneWidget);
  });

  testWidgets('balanço de ativo da carteira vem sozinho, com o peso', (
    tester,
  ) async {
    await show(tester, thesis: false);
    expect(api.calls, ['loadEarningsNote $raioxStock']);
    expect(find.text(_note.headline), findsOneWidget);
    expect(find.text('Pesa 12,8% da sua carteira.'), findsOneWidget);
  });

  testWidgets('balanço fora da carteira espera o botão', (tester) async {
    await show(tester, thesis: false, held: false);
    expect(api.calls, isEmpty);
    await tester.tap(find.text(EarningsCopy.ask));
    await tester.pumpAndSettle();
    expect(find.text(_note.headline), findsOneWidget);
    expect(find.textContaining('da sua carteira'), findsNothing);
  });

  testWidgets('IA desligada: nenhum balanço é pedido', (tester) async {
    await show(tester, thesis: false, aiEnabled: false);
    expect(api.calls, isEmpty);
    expect(find.text(InsightAiCopy.off), findsOneWidget);
  });
}
