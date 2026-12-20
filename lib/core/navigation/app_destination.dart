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

/// All 9 primary destinations organized in 3 semantic groups matching `APP_NAV`
/// in `openspec/_web_ref/src/components/Shell.tsx` 1:1 with Lucide icons.
enum AppDestination {
  visaoGeral(
    id: 'visao-geral',
    path: '/visao-geral',
    label: 'Visão Geral',
    mobileLabel: 'Início',
    subtitle: 'Painel executivo, saúde da carteira, altas/baixas e alocação',
    group: AppNavGroup.carteira,
    icon: LucideIcons.layoutDashboard,
    isMobilePrimary: true,
  ),
  ativos(
    id: 'ativos',
    path: '/ativos',
    label: 'Meus Ativos',
    mobileLabel: 'Ativos',
    subtitle: 'Posições, Previdência/Outros, Raio-X fundamentalista e IA',
    group: AppNavGroup.carteira,
    icon: LucideIcons.layers,
    isMobilePrimary: true,
  ),
  proventos(
    id: 'proventos',
    path: '/proventos',
    label: 'Proventos e Extrato',
    mobileLabel: 'Proventos',
    subtitle: 'Comparativo anual, YoC vs DY, top pagadores e movimentações',
    group: AppNavGroup.carteira,
    icon: LucideIcons.coins,
    isMobilePrimary: false,
  ),
  risco(
    id: 'risco',
    path: '/risco',
    label: 'Risco e Metas',
    mobileLabel: 'Risco',
    subtitle: 'Sharpe, volatilidade, correlação e Diagrama do Cerrado',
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
    label: 'Notícias e Focus BCB',
    mobileLabel: 'Notícias',
    subtitle: 'Feed real de mercado, resumo diário IA, Focus BCB e calendário',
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
    isMobilePrimary: true,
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
    subtitle: 'Apuração mensal (DARF), isenção de R\$ 20 mil e compensações',
    group: AppNavGroup.planejamento,
    icon: LucideIcons.receiptText,
    isMobilePrimary: false,
  ),
  administracao(
    id: 'admin',
    path: '/admin',
    label: 'Administração',
    mobileLabel: 'Admin',
    subtitle: 'Central de Dumps (.jsonl.zip), snapshots globais e saúde da API',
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

  /// Exact 4 primary mobile bottom bar tabs matching `Shell.tsx` lines 505–510.
  static List<AppDestination> get mobilePrimary => const [
        AppDestination.visaoGeral,
        AppDestination.ativos,
        AppDestination.mercado,
        AppDestination.explorar,
      ];

  /// Overflow sections shown inside the mobile "Mais" BottomSheet.
  static List<AppDestination> get mobileOverflow => const [
        AppDestination.proventos,
        AppDestination.risco,
        AppDestination.noticias,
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
  }) =>
      values
          .where((d) => d.group == group && (includeAdmin || !d.adminOnly))
          .toList(growable: false);
}
