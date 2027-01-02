import 'dart:ui' show lerpDouble;

import 'package:comprei_no_topo_app/core/widgets/cnt_stage.dart';
import 'package:comprei_no_topo_app/core/widgets/shell_overlay_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_web_refresh.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_nav_arrange.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_sliding_mark.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/platform_copy.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/nav_arrangement.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_tip_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

export 'package:comprei_no_topo_app/core/widgets/shell_overlay_scope.dart';

part 'app_shell_sidebar.dart';
part 'app_shell_header.dart';
part 'app_shell_navigation.dart';
part 'app_shell_actions.dart';

/// Moldura do aplicativo, a mesma no celular e na Web.
/// - Computador (a partir de 1200): barra lateral de 252 px, que recolhe para 76,
///   e cabeçalho de 64.
/// - Tablet (768 a 1199): barra lateral recolhida e cabeçalho de 64.
/// - Celular: cabeçalho de 56, barra inferior de 64 com cinco destinos e a folha
///   "Mais", com as demais seções, a conta e as ações rápidas.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.currentIndex,
    required this.onSelectDestination,
    required this.body,
    this.profileName = 'Conta',
    this.profileInitials = 'MV',
    this.profilePhotoUrl,
    this.isAccountConnected = false,
    this.isAdmin = false,
    this.liveQuotesCount = 0,
    this.quotesLoading = false,
    this.loading = false,
    this.triggeredAlertsCount = 0,
    this.hasNewFindings = false,
    this.unreadNotices = 0,
    this.onOpenNotices,
    this.onRefreshQuotes,
    this.onOpenComposer,
    this.onOpenAccountSheet,
    this.onToggleTheme,
    this.onOpenCommandSearch,
    this.sidebarCollapsed = false,
    this.onSidebarCollapsedChanged,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectDestination;
  final Widget body;
  final String profileName;
  final String profileInitials;
  final String? profilePhotoUrl;
  final bool isAccountConnected;
  final bool isAdmin;
  final int liveQuotesCount;
  final bool quotesLoading;
  final bool loading;
  final int triggeredAlertsCount;

  /// Há achado da Bússola que a conta ainda não viu: o item dela leva um ponto.
  final bool hasNewFindings;
  final int unreadNotices;

  /// Nulo, o sino não aparece.
  final VoidCallback? onOpenNotices;
  final VoidCallback? onRefreshQuotes;
  final VoidCallback? onOpenComposer;
  final VoidCallback? onOpenAccountSheet;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onOpenCommandSearch;

  /// Como a barra lateral abre. Depois disso, quem manda é a pessoa, e cada
  /// troca sai em [onSidebarCollapsedChanged] para ser lembrada.
  final bool sidebarCollapsed;
  final ValueChanged<bool>? onSidebarCollapsedChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

/// O aviso de manutenção, acima da tela. Nada fecha: só o que a API recusar.
class _MaintenanceNotice extends StatelessWidget {
  const _MaintenanceNotice();

  @override
  Widget build(BuildContext context) {
    if (!context.settings.maintenance) return const SizedBox.shrink();
    final margin = CntPageScaffold.marginFor(MediaQuery.sizeOf(context).width);
    return Padding(
      padding: EdgeInsets.fromLTRB(margin, CntSpace.x3, margin, 0),
      child: const CntNotice(
        type: CntNoticeType.warning,
        title: PlatformCopy.maintenanceTitle,
        message: PlatformCopy.maintenance,
      ),
    );
  }
}

class _AppShellState extends State<AppShell> {
  late bool _sidebarCollapsed = widget.sidebarCollapsed;
  final _focus = FocusNode(debugLabel: 'Moldura', skipTraversal: true);

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_keepFocus);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_keepFocus);
    _focus.dispose();
    super.dispose();
  }

  /// A tela que sai leva o foco, que sobe para a rota, acima do atalho da
  /// busca. A moldura o recolhe, para o atalho continuar valendo.
  void _keepFocus() {
    final scope = _focus.enclosingScope;
    if (scope != null && FocusManager.instance.primaryFocus == scope) {
      _focus.requestFocus();
    }
  }

  void _toggleSidebar() {
    setState(() => _sidebarCollapsed = !_sidebarCollapsed);
    widget.onSidebarCollapsedChanged?.call(_sidebarCollapsed);
  }

  /// Com uma organização não concluída, pergunta antes de sair da tela.
  Future<void> _select(int index) async {
    final hub = context.read<ArrangeHub?>();
    if (hub != null && hub.state.active && !await hub.leave()) return;
    if (mounted) widget.onSelectDestination(index);
  }

  AppDestination get _activeDestination =>
      AppDestination.values[widget.currentIndex.clamp(
        0,
        AppDestination.values.length - 1,
      )];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < AppLayoutTokens.tabletMinWidth;
    final isTablet =
        width >= AppLayoutTokens.tabletMinWidth &&
        width < AppLayoutTokens.desktopMinWidth;
    final showRailOnly = isTablet || _sidebarCollapsed;
    final c = context.cnt;
    // A Travessia tem cores próprias, e o cabeçalho acompanha a página.
    final inJourney = _activeDestination == AppDestination.travessia;
    final ground = inJourney ? c.journey.canvas : c.canvas;

    final arrange = context.select<ArrangeHub?, ArrangeHubState>(
      (hub) => hub?.state ?? const ArrangeHubState(),
    );

    final branch = ShellOverlayScope(
      covered: ModalRoute.isCurrentOf(context) == false,
      child: CntWebRefresh(child: widget.body),
    );
    final openSearch = widget.onOpenCommandSearch;

    Widget withSearch(Widget child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (c.isDarkPalette
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark)
              .copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: isMobile ? c.chrome : ground,
                systemNavigationBarIconBrightness: c.isDarkPalette
                    ? Brightness.light
                    : Brightness.dark,
              ),
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.keyK, control: true):
              ?openSearch,
          const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
              ?openSearch,
        },
        child: Focus(focusNode: _focus, autofocus: true, child: child),
      ),
    );
    final protectAccount =
        !isMobile && context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    final surface = CntLoadingHost(
      loading: widget.loading || widget.quotesLoading,
      sidebar: isMobile
          ? null
          : CntDesktopSidebar(
              activeDestination: _activeDestination,
              showRailOnly: showRailOnly,
              isTablet: isTablet,
              profileName: protectAccount
                  ? 'Conta protegida'
                  : widget.profileName,
              profileInitials: protectAccount ? '' : widget.profileInitials,
              profilePhotoUrl: protectAccount ? null : widget.profilePhotoUrl,
              isAccountConnected: widget.isAccountConnected,
              isAdmin: widget.isAdmin,
              triggeredAlertsCount: widget.triggeredAlertsCount,
              hasNewFindings: widget.hasNewFindings,
              onToggleCollapsed: _toggleSidebar,
              onSelectDestination: _select,
              onOpenAccountSheet: widget.onOpenAccountSheet,
            ),
      child: Column(
        children: [
          CntJourneyScope(
            active: inJourney,
            child: CntTopHeader(
              destination: _activeDestination,
              isMobile: isMobile,
              liveQuotesCount: widget.liveQuotesCount,
              quotesLoading: widget.quotesLoading,
              onRefreshQuotes: widget.onRefreshQuotes,
              onArrange: arrange.active ? null : arrange.host?.start,
              unreadNotices: widget.unreadNotices,
              onOpenNotices: widget.onOpenNotices,
              onOpenComposer: widget.onOpenComposer,
              onOpenCommandSearch: openSearch,
              onToggleTheme: isMobile
                  ? null
                  : widget.onToggleTheme ??
                        () => context.read<ThemeCubit>().toggleTheme(),
            ),
          ),
          const _MaintenanceNotice(),
          Expanded(child: branch),
        ],
      ),
    );
    return withSearch(
      SnackBarTheme(
        data: SnackBarTheme.of(context).copyWith(
          insetPadding: CntTheme.toastInsets(
            width,
            contentLeft: isMobile
                ? 0
                : showRailOnly
                ? CntSize.sidebarRail
                : CntSize.sidebar,
          ),
        ),
        child: Scaffold(
          backgroundColor: ground,
          body: isMobile ? SafeArea(bottom: false, child: surface) : surface,
          // No modo Organizar, "Cancelar" e "Concluir" ocupam este lugar.
          bottomNavigationBar: isMobile && !arrange.active
              ? CntMobileBottomBar(
                  activeDestination: _activeDestination,
                  triggeredAlertsCount: widget.triggeredAlertsCount,
                  hasNewFindings: widget.hasNewFindings,
                  onSelectDestination: _select,
                  onOpenMoreSheet: () => _showMoreSheet(context),
                )
              : null,
        ),
      ),
    );
  }

  Future<void> _showMoreSheet(BuildContext context) => showCntSheet<void>(
    context: context,
    title: 'Mais seções',
    body: _MoreSections(
      shell: widget,
      active: _activeDestination,
      onArrange: switch (context.read<ArrangeHub?>()?.state) {
        ArrangeHubState(host: final host?, active: false) => host.start,
        _ => null,
      },
      onArrangeMenu: _arrangeMenuIn(context),
    ),
  );
}

/// A navegação na ordem da pessoa. Sem [LayoutCubit] acima, a de sempre.
NavArrangement _navOf(BuildContext context) => NavArrangement(
  context.select<LayoutCubit?, NavLayout?>(
        (cubit) => cubit?.state.document.nav,
      ) ??
      const NavLayout(),
);

/// Abre "Organizar menu". Nulo onde não há onde guardar.
VoidCallback? _arrangeMenuIn(BuildContext context) =>
    context.read<LayoutCubit?>() == null
    ? null
    : () {
        if (context.mounted) CntNavArrange.show(context);
      };

const _arrangeMenuLabel = 'Organizar menu';
