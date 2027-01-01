import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/arranged_screen.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/bench_positions.dart';

const _pairable = {CntSpan.half, CntSpan.full};

/// Os blocos de Meus ativos que mudam de lugar. O aviso, a frase de abertura e
/// o saldo são fixos, e a lista é a cauda.
abstract final class AssetsBlock {
  static const allocation = 'allocation', session = 'session';
  static const paths = 'paths';

  /// Os que apoiam o saldo, ao lado dele quando há largura.
  static const summary = [allocation, session];
}

/// Meus ativos. [bench] diz que a Tabela está aberta: "Restaurar padrão" vale
/// também para as colunas dela.
///
/// A tela tem dois quadros desta superfície: o que fica ao lado do saldo e o de
/// baixo. Um bloco muda de lugar dentro do quadro dele.
CntArrangeSurface assetsSurface({required bool bench}) => CntArrangeSurface(
  id: AppDestination.ativos.id,
  title: AppDestination.ativos.label,
  specs: const [
    BlockSpec(id: AssetsBlock.allocation, title: 'Alocação por classe'),
    BlockSpec(id: AssetsBlock.session, title: 'Último pregão'),
    BlockSpec(id: AssetsBlock.paths, title: 'Caminhos'),
  ],
  defaults: (_, _) => const [...AssetsBlock.summary, AssetsBlock.paths],
  grid: const CntArrangeGrid(columns: 1, rowGap: CntSpace.x4),
  parts: [if (bench) BenchLayout.surface],
);

/// As colunas da Tabela como arranjo. A do ativo fica de fora: é sempre a
/// primeira.
///
/// Uma superfície não sabe dizer que um item começa oculto, e a visão só mostra
/// parte das colunas. Por isso o arranjo tem duas formas: a gravada, em que o
/// padrão é a ordem de [surface] sem ocultos, e a aberta ([open]), em que cada
/// coluna fora da tela está em [ScreenLayout.hidden].
abstract final class BenchLayout {
  static final surface = CntArrangeSurface(
    id: '${AppDestination.ativos.id}.tabela',
    title: AppDestination.ativos.label,
    byLens: true,
    specs: [
      for (final column in BenchColumn.values)
        BlockSpec(id: column.id, title: column.fullLabel),
    ],
    defaults: (lens, _) => _order(lens!),
  );

  /// As da visão vêm primeiro, e as demais na ordem da tabela.
  static List<String> _order(CntLens lens) {
    final first = BenchColumn.defaults(lens);
    return [
      for (final column in first) column.id,
      for (final column in BenchColumn.values)
        if (!first.contains(column)) column.id,
    ];
  }

  static ScreenLayout _standard(CntLens lens) =>
      surface.resolve(lens, CntLayoutForm.large, null);

  static ScreenLayout _showing(CntLens lens, Iterable<BenchColumn> columns) =>
      ScreenLayout(
        order: _standard(lens).order,
        side: const {},
        hidden: {
          for (final column in BenchColumn.values)
            if (!columns.contains(column)) column.id,
        },
      );

  /// O padrão da visão, na forma aberta.
  static ScreenLayout standard(CntLens lens) =>
      _showing(lens, BenchColumn.defaults(lens));

  static ScreenLayout open(CntLens lens, ScreenLayout saved) =>
      saved == _standard(lens) ? standard(lens) : saved;

  /// Volta à forma gravada, depois de mexer na aberta.
  static ScreenLayout close(CntLens lens, ScreenLayout opened) =>
      opened == standard(lens) ? _standard(lens) : opened;

  /// O que vai para a conta. Igual ao padrão da visão, nada.
  static ScreenLayout? toSave(CntLens lens, ScreenLayout opened) =>
      storedLayout(close(lens, opened), _standard(lens));

  /// As colunas de quem as escolheu antes de haver arranjo, na ordem da tabela,
  /// que era a única.
  static ScreenLayout fromDevice(CntLens lens, List<String> columns) {
    final chosen = BenchColumn.chosen(lens, columns);
    final order = [
      ...chosen,
      for (final column in BenchColumn.values)
        if (!chosen.contains(column)) column,
    ];
    return ScreenLayout(
      order: [for (final column in order) column.id],
      side: const {},
      hidden: {
        for (final column in BenchColumn.values)
          if (!chosen.contains(column)) column.id,
      },
    );
  }

  static List<BenchColumn> columns(
    ScreenLayout opened,
    Set<BenchColumn> offered,
  ) => [
    for (final id in opened.visible({for (final c in offered) c.id}))
      BenchColumn.byId(id),
  ];

  /// Marca ou desmarca uma coluna. Ela entra depois da que a precede na tabela,
  /// entre as que já estão na tela.
  static ScreenLayout toggle(
    ScreenLayout opened,
    BenchColumn column, {
    required bool on,
  }) {
    if (!on) return opened.hide(column.id);
    final before = BenchColumn.values
        .take(column.index)
        .toList()
        .reversed
        .where((other) => !opened.hidden.contains(other.id))
        .firstOrNull;
    final present = {for (final c in BenchColumn.values) c.id};
    final placed = before != null
        ? opened.moveAfter(column.id, before.id)
        : opened.moveBefore(
            column.id,
            opened.visible(present).firstOrNull,
            present,
          );
    return placed.show(column.id);
  }
}

/// As abas do Raio-X, por id.
abstract final class RaioXTabId {
  static const price = 'price', business = 'business';
  static const income = 'income', moves = 'moves';
}

abstract final class RaioXBlock {
  static const candles = 'candles', purchases = 'purchases';
  static const periods = 'period-returns', risk = 'risk';
  static const months = 'monthly-returns', distribution = 'distribution';
  static const position = 'position-chart', options = 'options';

  static const valuation = 'valuation', thesis = 'thesis';
  static const fund = 'fund', earnings = 'earnings-note';
  static const ceiling = 'price-ceiling', dividends = 'dividends';
  static const magic = 'magic-number', results = 'results';
  static const quality = 'quality', checklist = 'checklist';
  static const analysis = 'analysis', documents = 'documents';
  static const ownership = 'ownership';

  static const received = 'received', movements = 'movements';
}

/// O Raio-X: as abas e os blocos de cada uma. O arranjo vale para todos os
/// ativos, e um bloco que o ativo não tem fica fora da tela.
///
/// [lens] é falso em renda fixa, Tesouro e cripto, que não mudam com a visão.
abstract final class RaioXSurfaces {
  static const _id = 'raio-x', _title = 'Raio-X';

  /// A largura em que um bloco de texto e números fica como no celular. No
  /// painel a 1440 px, a metade tem 318.
  static const _narrow = 312.0;

  /// O Raio-X é um card só: as seções dele têm o mesmo espaço nas duas
  /// densidades.
  static const _grid = CntArrangeGrid(gap: CntSpace.x6, rowGap: CntSpace.x6);

  static CntArrangeSurface tabs({required bool lens}) => CntArrangeSurface(
    id: '$_id.abas',
    title: _title,
    byLens: lens,
    specs: const [
      BlockSpec(id: RaioXTabId.price, title: 'Técnica', hideable: false),
      BlockSpec(id: RaioXTabId.business, title: 'Fundamentos', hideable: false),
      BlockSpec(id: RaioXTabId.income, title: 'Proventos', hideable: false),
      BlockSpec(id: RaioXTabId.moves, title: 'Movimentações', hideable: false),
    ],
    defaults: (lens, _) => [
      if (lens == CntLens.price) ...[
        RaioXTabId.price,
        RaioXTabId.business,
      ] else ...[
        RaioXTabId.business,
        RaioXTabId.price,
      ],
      RaioXTabId.income,
      RaioXTabId.moves,
    ],
  );

  /// Os blocos da aba [tab], com as abas junto em "Restaurar padrão".
  static CntArrangeSurface of(String tab, {required bool lens}) {
    final specs = _specs[tab]!;
    return CntArrangeSurface(
      id: '$_id.$tab',
      title: _title,
      byLens: lens,
      specs: specs,
      defaults: (_, _) => [for (final spec in specs) spec.id],
      grid: _grid,
      parts: [tabs(lens: lens)],
    );
  }

  /// Na ordem de hoje. Tabela e velas pedem a largura toda.
  static const _specs = <String, List<BlockSpec>>{
    RaioXTabId.price: [
      BlockSpec(id: RaioXBlock.candles, title: 'Gráfico de preço'),
      BlockSpec(
        id: RaioXBlock.purchases,
        title: 'Suas compras',
        spans: _pairable,
        minWidth: _narrow,
      ),
      BlockSpec(
        id: RaioXBlock.periods,
        title: 'Rentabilidade por período',
        spans: _pairable,
        minWidth: _narrow,
      ),
      BlockSpec(
        id: RaioXBlock.risk,
        title: 'Risco',
        spans: _pairable,
        minWidth: _narrow,
      ),
      BlockSpec(id: RaioXBlock.months, title: 'Rentabilidade mensal'),
      BlockSpec(
        id: RaioXBlock.distribution,
        title: 'Distribuição de retornos',
        spans: _pairable,
        minWidth: CntChartTheme.mediumWidth,
      ),
      BlockSpec(
        id: RaioXBlock.position,
        title: 'Valor da posição',
        spans: _pairable,
        minWidth: CntChartTheme.mediumWidth,
      ),
      BlockSpec(
        id: RaioXBlock.options,
        title: 'Opções',
        spans: _pairable,
        minWidth: _narrow,
      ),
    ],
    RaioXTabId.business: [
      BlockSpec(
        id: RaioXBlock.valuation,
        title: 'Valuation',
        spans: _pairable,
        minWidth: _narrow,
      ),
      BlockSpec(
        id: RaioXBlock.thesis,
        title: 'Tese',
        spans: _pairable,
        minWidth: _narrow,
      ),
      BlockSpec(id: RaioXBlock.fund, title: 'Fundo imobiliário'),
      BlockSpec(
        id: RaioXBlock.ceiling,
        title: 'Preço-teto',
        spans: _pairable,
        minWidth: _narrow,
      ),
      BlockSpec(
        id: RaioXBlock.dividends,
        title: 'Dividendos',
        spans: _pairable,
        minWidth: _narrow,
      ),
      BlockSpec(
        id: RaioXBlock.magic,
        title: 'Magic Number',
        spans: _pairable,
        minWidth: _narrow,
      ),
      BlockSpec(id: RaioXBlock.results, title: 'Resultados'),
      BlockSpec(
        id: RaioXBlock.quality,
        title: 'Qualidade',
        spans: _pairable,
        minWidth: _narrow,
      ),
      BlockSpec(
        id: RaioXBlock.earnings,
        title: 'Último balanço',
        spans: _pairable,
        minWidth: _narrow,
      ),
      BlockSpec(
        id: RaioXBlock.checklist,
        title: 'Checklist fundamentalista',
        spans: _pairable,
        minWidth: _narrow,
      ),
      BlockSpec(
        id: RaioXBlock.analysis,
        title: 'Análise fundamentalista com IA',
      ),
      BlockSpec(
        id: RaioXBlock.documents,
        title: 'Documentos',
        spans: _pairable,
        minWidth: _narrow,
      ),
      BlockSpec(id: RaioXBlock.ownership, title: 'Controle'),
    ],
    RaioXTabId.income: [
      BlockSpec(
        id: RaioXBlock.dividends,
        title: 'Dividendos',
        spans: _pairable,
        minWidth: _narrow,
      ),
      BlockSpec(
        id: RaioXBlock.received,
        title: 'Proventos recebidos',
        spans: _pairable,
        minWidth: _narrow,
      ),
    ],
    RaioXTabId.moves: [
      BlockSpec(
        id: RaioXBlock.movements,
        title: 'Movimentações',
        hideable: false,
      ),
    ],
  };
}

/// O Raio-X não é rota: abre em painel, e por isso não entra aqui.
final assetsScreens = <ArrangedScreen>[
  ArrangedScreen(
    surface: assetsSurface(bench: false),
    path: AppDestination.ativos.path,
  ),
];
