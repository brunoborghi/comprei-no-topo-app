import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/dados_de_mercado_widgets.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Curva de juros com e sem juro real. Da Onda 4 de `brapi-acompanhamento`.
const panoramaCurvaScreens = <ScreenStory>[
  ScreenStory('Panorama, Curva de juros', [
    ScreenState('Com juro real', _full),
    ScreenState('Prazos sem juro real', _partial),
    ScreenState('Só prefixada', _nominal),
    ScreenState('Última curva lida', _retained),
  ]),
];

Widget _full(BuildContext _) =>
    const CurvePreview(CurveKind.full, key: ValueKey('completa'));
Widget _partial(BuildContext _) =>
    const CurvePreview(CurveKind.partial, key: ValueKey('parcial'));
Widget _nominal(BuildContext _) =>
    const CurvePreview(CurveKind.nominal, key: ValueKey('prefixada'));
Widget _retained(BuildContext _) =>
    const CurvePreview(CurveKind.retained, key: ValueKey('retida'));

enum CurveKind { full, partial, nominal, retained }

/// A seção de taxas com uma curva fictícia de contratos de DI, sem rede.
class CurvePreview extends StatelessWidget {
  const CurvePreview(this.kind, {super.key});
  final CurveKind kind;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        MarketSeriesBloc(_Curves(kind))
          ..add(const MarketSeriesRequested(MarketSection.macro)),
    child: ColoredBox(
      color: context.cnt.canvas,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(
          CntPageScaffold.marginFor(MediaQuery.sizeOf(context).width),
        ),
        child: const BcbMacroAndEttjSection(),
      ),
    ),
  );
}

class _Curves implements MarketIntelligenceRepository {
  const _Curves(this.kind);
  final CurveKind kind;

  @override
  Future<Result<MacroSnapshotEntity>> getMacroSnapshot({
    MarketRead? read,
  }) async => Success(
    MacroSnapshotEntity(
      source: 'mixed',
      updatedAt: '2026-12-30T12:00:00Z',
      referenceDate: '2026-12-29',
      currentRates: const MacroCurrentRatesEntity(
        selicPct: 12,
        cdiPct: 11.9,
        ipca12mPct: 4.32,
        usdBrl: 5.41,
      ),
      focus: const [],
      yieldCurves: catalogCurve(kind),
      history8w: const [],
    ),
  );

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Um ponto por contrato, com o código no lugar do nome, como a API manda.
List<YieldCurvePointEntity> catalogCurve(CurveKind kind) => [
  for (final (i, (contract, months)) in const [
    ('DI1F27', 1),
    ('DI1J27', 4),
    ('DI1N27', 7),
    ('DI1F28', 13),
    ('DI1F29', 25),
    ('DI1F30', 37),
    ('DI1F31', 49),
    ('DI1F32', 61),
    ('DI1F33', 73),
    ('DI1F35', 97),
    ('DI1F37', 121),
  ].indexed)
    YieldCurvePointEntity(
      maturityMonths: months,
      label: contract,
      preRatePct: 11.9 + i * .12,
      ipcaRealRatePct: _linked(kind, i) ? 7.4 - i * .04 : null,
      impliedInflationPct: _linked(kind, i) ? 4.2 + i * .14 : null,
      provenance: {
        'source': 'b3_di1',
        'referenceDate': '2026-12-29',
        'state': kind == CurveKind.retained ? 'retained' : 'observed',
      },
    ),
];

bool _linked(CurveKind kind, int i) => switch (kind) {
  CurveKind.nominal => false,
  CurveKind.partial => i > 2 && i != 6 && i != 9,
  _ => true,
};
