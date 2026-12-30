import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/tax_report_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_document.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_report_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../support/cnt_app.dart';
import 'tax_response.dart';
import 'tax_workspace_test.dart' show sample;

class _Portfolio extends Mock implements PortfolioBloc {}

const _pending = 'PART11: tipo do fundo a conferir.';

/// Dezembro com um ganho isento e uma venda que a API não apurou. Os números
/// são da resposta: o app não os recalcula.
TaxData _report() {
  final report = sample();
  final periods = (report['assessment'] as TaxData)['periods'] as List;
  final month = periods.last as TaxData;
  month['warnings'] = <String>[_pending];
  for (final balance in (month['balances'] as List).cast<TaxData>()) {
    balance['estimate'] = 0;
  }
  final common = (month['balances'] as List).first as TaxData;
  common.addAll({
    'sales': 5000,
    'cost': 4200,
    'result': 800,
    'exempt': 800,
    'base': 0,
    'estimate': null,
  });
  for (final section in (report['sections'] as List).cast<TaxData>()) {
    if (section['title'] != 'Renda variável') continue;
    section['rows'] = [
      for (final (ticker, status) in [
        ('INFR11', 'matched'),
        ('PART11', 'incomplete'),
      ])
        <String, dynamic>{
          'title': '$ticker · Fundos Listados',
          'status': status,
          'detail': 'Confira notas, custos e IRRF.',
          'copy': 'ref',
          'origin': <String, dynamic>{
            'ticker': ticker,
            'product': 'Fundos Listados',
            'recordedBrl': 5000,
            'month': 12,
            'kind': 'Venda',
          },
        },
    ];
  }
  return report;
}

void main() {
  for (final width in [390.0, 1280.0]) {
    testWidgets(
      'exibe a apuração de Fundos Listados que a API manda · $width',
      (tester) async {
        tester.view
          ..physicalSize = Size(width, 6000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final privacy = await testPrivacy();
        addTearDown(privacy.close);
        final portfolio = _Portfolio();
        when(() => portfolio.state).thenReturn(const PortfolioState());
        when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
        getIt.registerFactory<TaxReportBloc>(
          () => taxBloc((_) async => _report()),
        );
        addTearDown(() => getIt.unregister<TaxReportBloc>());
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              AppPortfolioScope.value(value: portfolio),
              BlocProvider<PrivacyCubit>.value(value: privacy),
            ],
            child: MaterialApp(
              theme: CntTheme.dark(),
              home: const Scaffold(body: TaxReportPage()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.textContaining(
            RegExp(r'Operações comuns: .*800,00 de ganho isento neste mês'),
          ),
          findsOneWidget,
        );
        expect(find.textContaining(_pending), findsWidgets);
        expect(find.text('INFR11'), findsOneWidget);
        expect(find.text('PART11'), findsOneWidget);
        expect(find.textContaining('Fundos Listados'), findsWidgets);
        expect(find.text('A conferir'), findsWidgets);
        expect(find.text('Imposto estimado A conferir'), findsOneWidget);
      },
    );
  }

  test('o PDF aceita as duas linhas', () async {
    expect(await taxPdf(_report()), isNotEmpty);
  });
}
