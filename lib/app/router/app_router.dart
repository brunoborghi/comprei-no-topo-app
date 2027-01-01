import 'dart:async';

import 'package:comprei_no_topo_app/app/insights.dart';
import 'package:comprei_no_topo_app/app/insights/findings.dart';
import 'package:comprei_no_topo_app/app/notices.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/notices_bloc.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/widgets/push_card.dart';
import 'package:comprei_no_topo_app/app/router/arrange_exit.dart';
import 'package:comprei_no_topo_app/app/router/destination_gate.dart';
import 'package:comprei_no_topo_app/app/router/missing_page.dart';
import 'package:comprei_no_topo_app/app/account_tools.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:comprei_no_topo_app/app/admin_panel.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/pages/admin_panel_page.dart'
    show AdminAccess;
import 'package:comprei_no_topo_app/features/assets/presentation/pages/assets_page.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_account_button.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/explore_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_report_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/live_market_page.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/app/journey.dart';
import 'package:comprei_no_topo_app/app/journey_income.dart';
import 'package:comprei_no_topo_app/app/journey_signals.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/app/portfolio_overview.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_issues_page.dart';
import 'package:comprei_no_topo_app/app/risk_cerrado.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Application router using `StatefulShellRoute.indexedStack` across all
/// destinations in the order defined by AppDestination.
final class AppRouter {
  const AppRouter._();

  static GoRouter createRouter({GlobalKey<NavigatorState>? rootNavigatorKey}) {
    final navKey = rootNavigatorKey ?? GlobalKey<NavigatorState>();

    late final GoRouter router;
    return router = GoRouter(
      navigatorKey: navKey,
      redirect: arrangeExit(() => router),
      initialLocation: AppDestination.visaoGeral.path,
      errorBuilder: (_, _) => const MissingPage(),
      routes: [
        // English deep-link aliases preserving query params (Rule 08)
        GoRoute(
          path: '/assets',
          redirect: (_, state) {
            final q = state.uri.query;
            return q.isEmpty
                ? AppDestination.ativos.path
                : '${AppDestination.ativos.path}?$q';
          },
        ),
        GoRoute(
          path: '/market',
          redirect: (_, state) {
            final q = state.uri.query;
            return q.isEmpty
                ? AppDestination.mercado.path
                : '${AppDestination.mercado.path}?$q';
          },
        ),
        GoRoute(
          path: '/explore',
          redirect: (_, state) {
            final q = state.uri.query;
            return q.isEmpty
                ? AppDestination.explorar.path
                : '${AppDestination.explorar.path}?$q';
          },
        ),
        GoRoute(
          path: '/dividends',
          redirect: (_, state) {
            final q = state.uri.query;
            return q.isEmpty
                ? AppDestination.proventos.path
                : '${AppDestination.proventos.path}?$q';
          },
        ),
        GoRoute(path: noticesPath, redirect: (_, _) => noticesOverview),
        StatefulShellRoute(
          navigatorContainerBuilder: (context, navigationShell, children) {
            return _LazyBranchStack(
              currentIndex: navigationShell.currentIndex,
              children: children,
            );
          },
          builder: (context, state, navigationShell) {
            final authState = context.select(
              (AuthBloc b) => (
                profile: b.state.session.profile,
                allowed: adminAccess(b.state) == AdminAccess.allowed,
                authenticated: b.state.isAuthenticated && !b.state.isForbidden,
              ),
            );
            final portfolioState = context.select(
              (PortfolioBloc b) => (
                liveCount: b.state.liveQuotes.length,
                readInProgress: b.state.readInProgress,
                status: b.state.status,
              ),
            );
            final triggeredAlertsCount = context.select(
              (PriceAlertsBloc b) => b.state.firedCount,
            );

            // Fora do app completo não há avisos, e o sino não aparece.
            final unreadNotices = context.select<NoticesBloc?, int?>(
              (bloc) => bloc?.state.unread,
            );

            final canAdmin = authState.allowed;
            return AppShell(
              currentIndex: navigationShell.currentIndex,
              profileName: authState.profile.displayName,
              profileInitials: authState.profile.initials,
              profilePhotoUrl: authState.profile.photoUrl,
              isAccountConnected: authState.authenticated,
              isAdmin: canAdmin,
              liveQuotesCount: portfolioState.liveCount,
              loading:
                  portfolioState.readInProgress ||
                  portfolioState.status == PortfolioLoadStatus.loading,
              quotesLoading:
                  portfolioState.status == PortfolioLoadStatus.refreshing,
              triggeredAlertsCount: triggeredAlertsCount,
              hasNewFindings: hasNewFindings(context),
              unreadNotices: unreadNotices ?? 0,
              onOpenNotices: unreadNotices == null
                  ? null
                  : () => unawaited(openNotices(context)),
              onSelectDestination: (index) {
                navigationShell.goBranch(
                  index,
                  initialLocation: index == navigationShell.currentIndex,
                );
              },
              onRefreshQuotes: () => context.read<PortfolioBloc>().add(
                const PortfolioLiveQuotesRequested(),
              ),
              onOpenComposer: () => QuickComposerSheet.show(context),
              onToggleTheme: () => AuthControlSheet.toggleTheme(context),
              onOpenAccountSheet: () => showAccountTools(context),
              onOpenCommandSearch: () =>
                  CntCommandBar.show(context, isAdmin: canAdmin),
              sidebarCollapsed: getIt<DevicePreferences>().sidebarCollapsed,
              onSidebarCollapsedChanged: (collapsed) => unawaited(
                getIt<DevicePreferences>().setSidebarCollapsed(collapsed),
              ),
              body: navigationShell,
            );
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.visaoGeral.path,
                  name: AppDestination.visaoGeral.id,
                  builder: (context, state) => AppNoticesLink(
                    open: state.uri.queryParameters['painel'] == 'avisos',
                    child: const AppPortfolioOverview(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.bussola.path,
                  name: AppDestination.bussola.id,
                  builder: (context, state) => AppCompassPage(
                    tab: InsightTab.parse(state.uri.queryParameters['tab']),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.ativos.path,
                  name: AppDestination.ativos.id,
                  builder: (context, state) => AppCrossingsSignal(
                    child: AssetsPage(
                      initialTicker: state.uri.queryParameters['ticker'],
                    ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.proventos.path,
                  name: AppDestination.proventos.id,
                  redirect: (_, state) {
                    final params = state.uri.queryParameters;
                    if (params['tab'] != 'extrato' &&
                        !params.containsKey('month')) {
                      return null;
                    }
                    final filters = {...params}..remove('tab');
                    return Uri(
                      path: AppDestination.extrato.path,
                      queryParameters: filters.isEmpty ? null : filters,
                    ).toString();
                  },
                  builder: (context, state) => DividendsLedgerPage(
                    initialTicker: state.uri.queryParameters['ticker'],
                    showMap: state.uri.queryParameters['tab'] == 'mapa',
                    nextStep: AppJourneyNextStep(
                      onOpen: () => context.go(JourneyTab.income.path),
                      padding: EdgeInsets.only(
                        top: context.cntDensity.sectionGap,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.extrato.path,
                  name: AppDestination.extrato.id,
                  builder: (context, state) => DividendsLedgerPage(
                    initialMonth: state.uri.queryParameters['month'],
                    initialSearch: state.uri.queryParameters['q'],
                    initialTicker: state.uri.queryParameters['ticker'],
                    openLedger: true,
                    openReceivables:
                        state.uri.queryParameters['tab'] == 'a-receber',
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.risco.path,
                  name: AppDestination.risco.id,
                  builder: (context, state) => DestinationGate(
                    AppDestination.risco,
                    child: AppCrossingsSignal(
                      child: AppRiskCerradoPage(
                        openTargets:
                            state.uri.queryParameters['tab'] == 'metas',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.mercado.path,
                  name: AppDestination.mercado.id,
                  builder: (context, state) => LiveMarketPage(
                    initialSymbol: state.uri.queryParameters['symbol'],
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.noticias.path,
                  name: AppDestination.noticias.id,
                  builder: (context, state) => NewsFocusPage(
                    initialSection: PanoramaSection.parse(
                      state.uri.queryParameters['tab'],
                    ),
                    initialTicker: state.uri.queryParameters['ticker'],
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.explorar.path,
                  name: AppDestination.explorar.id,
                  builder: (context, state) => ExplorePage(
                    initialTab: state.uri.queryParameters['tab'],
                    initialTicker: state.uri.queryParameters['ticker'],
                    alertsNotice: const PushCard(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.fire.path,
                  name: AppDestination.fire.id,
                  builder: (context, state) => const DestinationGate(
                    AppDestination.fire,
                    child: AppIncomeStepSignal(child: FireSimulatorPage()),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.travessia.path,
                  name: AppDestination.travessia.id,
                  builder: (context, state) => AppJourneyPage(
                    tab: JourneyTab.parse(state.uri.queryParameters['tab']),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.ir.path,
                  name: AppDestination.ir.id,
                  builder: (context, state) => const TaxReportPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.pendencias.path,
                  name: AppDestination.pendencias.id,
                  builder: (context, state) => const PortfolioIssuesPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppDestination.administracao.path,
                  name: AppDestination.administracao.id,
                  builder: (context, state) => const AppAdminPanelPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// Lazy-mounted IndexedStack for `StatefulShellRoute` (Lei P6):
/// mounts each destination branch ONLY on its first visit and preserves state
/// afterward, preventing inactive screens from mounting on startup.
class _LazyBranchStack extends StatefulWidget {
  const _LazyBranchStack({required this.currentIndex, required this.children});

  final int currentIndex;
  final List<Widget> children;

  @override
  State<_LazyBranchStack> createState() => _LazyBranchStackState();
}

class _LazyBranchStackState extends State<_LazyBranchStack> {
  late final Set<int> _activatedBranches;

  @override
  void initState() {
    super.initState();
    _activatedBranches = {widget.currentIndex};
  }

  @override
  void didUpdateWidget(covariant _LazyBranchStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    _activatedBranches.add(widget.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: widget.currentIndex,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          _activatedBranches.contains(i)
              ? TickerMode(
                  enabled: i == widget.currentIndex,
                  child: widget.children[i],
                )
              : const SizedBox.shrink(),
      ],
    );
  }
}
