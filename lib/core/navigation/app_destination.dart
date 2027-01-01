import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum AppNavGroup {
  carteira('Carteira'),
  mercadoENoticias('Mercado e notícias'),
  planejamento('Planejamento'),
  administracao('Administração');

  const AppNavGroup(this.label);

  final String label;
}

/// Stable addresses keep the original news and calendar links working.
enum PanoramaSection {
  noticias('Notícias'),
  focus('Boletim Focus'),
  indicadores('Indicadores e juros'),
  tesouro('Tesouro'),
  fluxo('Fluxo B3'),
  calendario('Calendário');

  const PanoramaSection(this.label);
  final String label;

  String get path => this == noticias
      ? AppDestination.noticias.path
      : '${AppDestination.noticias.path}?tab=$name';

  static PanoramaSection parse(String? tab) =>
      values.where((section) => section.name == tab).firstOrNull ?? noticias;
}

/// Keep the same order as the branches in AppRouter.
enum AppDestination {
  visaoGeral(
    id: 'visao-geral',
    path: '/visao-geral',
    label: 'Visão geral',
    mobileLabel: 'Início',
    subtitle: 'Patrimônio, resultado e alocação',
    searchTerms: ['patrimonio'],
    terms: [
      CntTerm.resultadoSobreCusto,
      CntTerm.rentabilidade,
      CntTerm.metodoMensal,
      CntTerm.patrimonio,
      CntTerm.maiorPatrimonio,
      CntTerm.distanciaDoPico,
      CntTerm.valorInvestido,
    ],
    group: AppNavGroup.carteira,
    icon: LucideIcons.layoutDashboard,
    isMobilePrimary: true,
  ),
  bussola(
    id: 'bussola',
    path: '/bussola',
    label: 'Bússola',
    mobileLabel: 'Bússola',
    subtitle: 'O que mudou e merece atenção',
    searchTerms: ['achados', 'carta', 'ia', 'insights'],
    group: AppNavGroup.carteira,
    icon: LucideIcons.compass,
    isMobilePrimary: false,
  ),
  ativos(
    id: 'ativos',
    path: '/ativos',
    label: 'Meus ativos',
    mobileLabel: 'Ativos',
    subtitle: 'Posições, cotações e resultado',
    searchTerms: ['Raio-X', 'Drawdown', 'Pior queda'],
    terms: [
      CntTerm.lucroPorAcao,
      CntTerm.patrimonioPorAcao,
      CntTerm.patrimonioPorCota,
      CntTerm.inadimplencia,
      CntTerm.pesoNaReceita,
      CntTerm.freeFloat,
      CntTerm.volatilidadeImplicita,
      CntTerm.ivRank,
      CntTerm.strike,
      CntTerm.delta,
      CntTerm.contratosEmAberto,
    ],
    group: AppNavGroup.carteira,
    icon: LucideIcons.layers,
    isMobilePrimary: true,
  ),
  proventos(
    id: 'proventos',
    path: '/proventos',
    label: 'Proventos',
    mobileLabel: 'Proventos',
    subtitle: 'Recebidos, a receber e projetados',
    searchTerms: [
      'Dividendos',
      'JCP',
      'Dividend yield',
      'DY',
      'Yield on cost',
      'YoC',
    ],
    terms: [
      CntTerm.rendimento12m,
      CntTerm.rendimentoSobreCusto,
      CntTerm.proventosEstimados,
      CntTerm.proventosAnunciados,
    ],
    group: AppNavGroup.carteira,
    icon: LucideIcons.coins,
    isMobilePrimary: true,
  ),
  extrato(
    id: 'extrato',
    path: '/extrato',
    label: 'Extrato',
    mobileLabel: 'Extrato',
    subtitle: 'Compras, vendas, aportes e proventos',
    searchTerms: ['Lançamentos', 'Operações'],
    group: AppNavGroup.carteira,
    icon: LucideIcons.listOrdered,
    isMobilePrimary: false,
  ),
  risco(
    id: 'risco',
    path: '/risco',
    label: 'Risco e metas',
    mobileLabel: 'Risco',
    subtitle: 'Volatilidade, concentração e metas de alocação',
    searchTerms: [
      'HHI',
      'Sharpe',
      'Beta',
      'Volatilidade',
      'VaR',
      'Concentração',
      'Alocação',
      'Correlação',
      'Cerrado',
    ],
    terms: [
      CntTerm.diversificacao,
      CntTerm.pesoTresMaiores,
      CntTerm.oscilacao,
      CntTerm.quedaMaxima,
      CntTerm.reacaoBolsa,
      CntTerm.retornoPeloRisco,
      CntTerm.perdaMesRuim,
      CntTerm.exposicao,
      CntTerm.cobertura,
    ],
    group: AppNavGroup.carteira,
    icon: LucideIcons.shieldCheck,
    isMobilePrimary: false,
  ),
  mercado(
    id: 'mercado',
    path: '/mercado',
    label: 'Mercado',
    mobileLabel: 'Mercado',
    subtitle: 'Cotações e gráficos',
    searchTerms: [
      'Mercado ao Vivo',
      'Candlestick',
      'TradingView',
      'RSI',
      'Índices',
    ],
    group: AppNavGroup.mercadoENoticias,
    icon: LucideIcons.chartCandlestick,
    isMobilePrimary: true,
  ),
  noticias(
    id: 'noticias',
    path: '/noticias',
    label: 'Panorama de mercado',
    mobileLabel: 'Panorama',
    subtitle: 'Manchetes, juros, inflação e agenda',
    searchTerms: ['Notícias', 'Economia', 'Pulso de Mercado'],
    group: AppNavGroup.mercadoENoticias,
    icon: LucideIcons.newspaper,
    isMobilePrimary: false,
  ),
  explorar(
    id: 'explorar',
    path: '/explorar',
    label: 'Explorar ativos',
    mobileLabel: 'Explorar',
    subtitle: 'Busca, comparação e alertas de preço',
    searchTerms: ['Buscador', 'FIIs', 'Comparador', 'Fundamentos', 'Valuation'],
    terms: [
      CntTerm.precoLucro,
      CntTerm.precoPatrimonio,
      CntTerm.valorSobreEbitda,
      CntTerm.valorMercado,
      CntTerm.rendimentoFfo,
      CntTerm.retornoPatrimonio,
      CntTerm.vacancia,
      CntTerm.rendaImoveis,
      CntTerm.margemEbitda,
      CntTerm.crescimentoReceita,
      CntTerm.cotistas,
      CntTerm.patrimonioFundo,
      CntTerm.ultimoRendimento,
      CntTerm.liquidezDiaria,
    ],
    group: AppNavGroup.mercadoENoticias,
    icon: LucideIcons.telescope,
    isMobilePrimary: false,
  ),
  fire(
    id: 'fire',
    path: '/fire',
    label: 'Independência financeira',
    mobileLabel: 'Independência',
    subtitle: 'Patrimônio alvo, prazo e renda passiva',
    searchTerms: [
      'Simulador FIRE',
      'FIRE',
      'Número mágico',
      'Bola de Neve',
      'SWR',
    ],
    terms: [
      CntTerm.valorNecessario,
      CntTerm.prazoIndependencia,
      CntTerm.cenarios,
      CntTerm.rendaPossivel,
      CntTerm.retornoReal,
      CntTerm.retiradaAnual,
      CntTerm.cotasMaisUma,
    ],
    group: AppNavGroup.planejamento,
    icon: LucideIcons.flame,
    isMobilePrimary: false,
  ),
  travessia(
    id: 'travessia',
    path: '/travessia',
    label: 'Travessia',
    mobileLabel: 'Travessia',
    subtitle: 'Marcos e retrospectiva',
    searchTerms: ['Retrospectiva', 'Marcos', 'Conquistas', 'Jornada'],
    group: AppNavGroup.planejamento,
    icon: LucideIcons.milestone,
    isMobilePrimary: false,
    titleInPage: true,
  ),
  ir(
    id: 'ir',
    path: '/ir',
    label: 'Imposto de Renda',
    mobileLabel: 'IR',
    subtitle: 'Vendas, bens e rendimentos para a declaração',
    searchTerms: ['DARF', 'IRRF', 'IRPF', 'Declaração'],
    group: AppNavGroup.planejamento,
    icon: LucideIcons.receiptText,
    isMobilePrimary: false,
  ),
  pendencias(
    id: 'pendencias',
    path: '/pendencias',
    label: 'Pendências',
    mobileLabel: 'Pendências',
    subtitle: 'Dados a conferir e em atualização',
    group: AppNavGroup.carteira,
    icon: LucideIcons.listChecks,
    isMobilePrimary: false,
  ),
  administracao(
    id: 'admin',
    path: '/admin',
    label: 'Administração',
    mobileLabel: 'Admin',
    subtitle: 'Situação do serviço e perfil de acesso',
    group: AppNavGroup.administracao,
    icon: LucideIcons.shield,
    isMobilePrimary: false,
    adminOnly: true,
  );

  const AppDestination({
    required this.id,
    required this.path,
    required this.label,
    required this.mobileLabel,
    required this.subtitle,
    required this.group,
    required this.icon,
    required this.isMobilePrimary,
    this.adminOnly = false,
    this.titleInPage = false,
    this.searchTerms = const [],
    this.terms = const [],
  });

  final String id;
  final String path;
  final String label;
  final String mobileLabel;
  final String subtitle;
  final AppNavGroup group;
  final IconData icon;
  final bool isMobilePrimary;
  final bool adminOnly;

  /// A página já traz o nome em cartaz: o cabeçalho do app não o repete.
  final bool titleInPage;

  /// Former names and technical terms that must still find this screen.
  final List<String> searchTerms;

  /// Falso quando o administrador desligou a tela: ela sai do menu, da folha
  /// Mais, da busca e dos caminhos.
  bool enabledIn(RemoteSettings settings) => switch (this) {
    risco => settings.riskEnabled,
    fire => settings.fireEnabled,
    _ => true,
  };

  /// Os indicadores que a tela mostra.
  final List<CntTerm> terms;

  /// Tudo que a busca global aceita: os nomes acima e, de cada indicador, o
  /// termo de mercado, a sigla e o nome leigo.
  Iterable<String> get searchNames => [
    ...searchTerms,
    for (final term in terms) ...[term.label, term.shortLabel, term.technical],
  ];

  /// Long names would wrap in the phone header.
  String titleFor({required bool compact}) =>
      compact && label.length > 17 ? mobileLabel : label;

  /// Alias kept for any screen referencing `selectedIcon`.
  IconData get selectedIcon => icon;

  /// Alias kept for any screen referencing `shortLabel`.
  String get shortLabel => mobileLabel;

  /// Four primary mobile bottom bar tabs: Início, Ativos, Proventos, Mercado.
  static List<AppDestination> get mobilePrimary => const [
    AppDestination.visaoGeral,
    AppDestination.ativos,
    AppDestination.proventos,
    AppDestination.mercado,
  ];

  /// Overflow sections shown inside the mobile "Mais" BottomSheet.
  static List<AppDestination> get mobileOverflow => const [
    AppDestination.bussola,
    AppDestination.extrato,
    AppDestination.pendencias,
    AppDestination.risco,
    AppDestination.noticias,
    AppDestination.explorar,
    AppDestination.fire,
    AppDestination.travessia,
    AppDestination.ir,
  ];

  static List<AppDestination> mobileOverflowFor({
    required bool isAdmin,
    RemoteSettings settings = RemoteSettings.defaults,
  }) => [
    ...mobileOverflow.where((d) => d.enabledIn(settings)),
    if (isAdmin) AppDestination.administracao,
  ];

  static List<AppDestination> byGroup(
    AppNavGroup group, {
    bool includeAdmin = false,
    RemoteSettings settings = RemoteSettings.defaults,
  }) => values
      .where(
        (d) =>
            d.group == group &&
            (includeAdmin || !d.adminOnly) &&
            d.enabledIn(settings),
      )
      .toList(growable: false);
}
