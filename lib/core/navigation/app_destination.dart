import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum AppNavGroup {
  carteira('Carteira'),
  mercadoENoticias('Mercado e Notícias'),
  planejamento('Planejamento'),
  administracao('Administração');

  const AppNavGroup(this.label);

  final String label;
}

/// Stable addresses keep the original news and calendar links working.
enum PanoramaSection {
  noticias('Notícias'),
  focus('Boletim Focus BCB'),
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
    label: 'Visão Geral',
    mobileLabel: 'Início',
    subtitle: 'Patrimônio, rentabilidade e principais posições',
    group: AppNavGroup.carteira,
    icon: LucideIcons.layoutDashboard,
    isMobilePrimary: true,
  ),
  ativos(
    id: 'ativos',
    path: '/ativos',
    label: 'Meus Ativos',
    mobileLabel: 'Ativos',
    subtitle: 'Cotações, variação do pregão, posições e Raio-X',
    group: AppNavGroup.carteira,
    icon: LucideIcons.layers,
    isMobilePrimary: true,
  ),
  proventos(
    id: 'proventos',
    path: '/proventos',
    label: 'Proventos',
    mobileLabel: 'Proventos',
    subtitle: 'Renda por ativo, mapa anual, pagadores e previsões',
    group: AppNavGroup.carteira,
    icon: LucideIcons.coins,
    isMobilePrimary: true,
  ),
  extrato(
    id: 'extrato',
    path: '/extrato',
    label: 'Extrato',
    mobileLabel: 'Extrato',
    subtitle: 'Operações, aportes e proventos da carteira',
    group: AppNavGroup.carteira,
    icon: LucideIcons.listOrdered,
    isMobilePrimary: false,
  ),
  risco(
    id: 'risco',
    path: '/risco',
    label: 'Risco e Metas',
    mobileLabel: 'Risco',
    subtitle: 'Concentração, desvios de alocação e impacto de cenários',
    group: AppNavGroup.carteira,
    icon: LucideIcons.shieldCheck,
    isMobilePrimary: false,
  ),
  mercado(
    id: 'mercado',
    path: '/mercado',
    label: 'Mercado ao Vivo',
    mobileLabel: 'Mercado',
    subtitle: 'Índices globais, gráficos candlestick e indicadores técnicos',
    group: AppNavGroup.mercadoENoticias,
    icon: LucideIcons.chartCandlestick,
    isMobilePrimary: true,
  ),
  noticias(
    id: 'noticias',
    path: '/noticias',
    label: 'Panorama de Mercado',
    mobileLabel: 'Panorama',
    subtitle: 'Notícias, economia e agenda do investidor',
    group: AppNavGroup.mercadoENoticias,
    icon: LucideIcons.newspaper,
    isMobilePrimary: false,
  ),
  explorar(
    id: 'explorar',
    path: '/explorar',
    label: 'Explorar Ativos',
    mobileLabel: 'Explorar',
    subtitle: 'Buscador fundamentalista, FIIs, comparador e alertas de preço',
    group: AppNavGroup.mercadoENoticias,
    icon: LucideIcons.compass,
    isMobilePrimary: false,
  ),
  fire(
    id: 'fire',
    path: '/fire',
    label: 'Simulador FIRE',
    mobileLabel: 'FIRE',
    subtitle: 'Independência financeira, cenários comparativos e Bola de Neve',
    group: AppNavGroup.planejamento,
    icon: LucideIcons.flame,
    isMobilePrimary: false,
  ),
  ir(
    id: 'ir',
    path: '/ir',
    label: 'Imposto de Renda',
    mobileLabel: 'IR',
    subtitle: 'Conferência de operações, bens e rendimentos',
    group: AppNavGroup.planejamento,
    icon: LucideIcons.receiptText,
    isMobilePrimary: false,
  ),
  pendencias(
    id: 'pendencias',
    path: '/pendencias',
    label: 'Pendências',
    mobileLabel: 'Pendências',
    subtitle: 'O que conferir na carteira e o que depende de atualização',
    group: AppNavGroup.carteira,
    icon: LucideIcons.listChecks,
    isMobilePrimary: false,
  ),
  administracao(
    id: 'admin',
    path: '/admin',
    label: 'Administração',
    mobileLabel: 'Admin',
    subtitle: 'Fontes de dados, cópias de segurança e status dos serviços',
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
    AppDestination.extrato,
    AppDestination.pendencias,
    AppDestination.risco,
    AppDestination.noticias,
    AppDestination.explorar,
    AppDestination.fire,
    AppDestination.ir,
  ];

  static List<AppDestination> mobileOverflowFor({required bool isAdmin}) => [
    ...mobileOverflow,
    if (isAdmin) AppDestination.administracao,
  ];

  static List<AppDestination> byGroup(
    AppNavGroup group, {
    bool includeAdmin = false,
  }) => values
      .where((d) => d.group == group && (includeAdmin || !d.adminOnly))
      .toList(growable: false);
}
