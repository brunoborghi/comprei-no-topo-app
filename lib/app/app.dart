import 'dart:async';

import 'package:comprei_no_topo_app/app/analytics/analytics_gate.dart';
import 'package:comprei_no_topo_app/app/analytics/measurement_notice.dart';
import 'package:comprei_no_topo_app/core/analytics/analytics.dart';
import 'package:comprei_no_topo_app/core/analytics/noop_analytics.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/app/home_widget_sync.dart';
import 'package:comprei_no_topo_app/app/insights/findings.dart';
import 'package:comprei_no_topo_app/app/landing.dart';
import 'package:comprei_no_topo_app/app/notices.dart';
import 'package:comprei_no_topo_app/app/open_session.dart';
import 'package:comprei_no_topo_app/core/network/cnt_auth_client.dart';
import 'package:comprei_no_topo_app/core/notifications/push_service.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/findings_cubit.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/notices_bloc.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/bloc/push_cubit.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/app/market_actions.dart';
import 'package:comprei_no_topo_app/core/contracts/asset_logos.dart';
import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/app/path_opener.dart';
import 'package:comprei_no_topo_app/app/portfolio_entry.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/app/auth_profile_sync.dart';
import 'package:comprei_no_topo_app/app/router/app_router.dart';
import 'package:comprei_no_topo_app/app/settings_sync.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/reload_page.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_tip_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/page_size_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_moment.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/domain/entities/user_profile_entity.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/analytics/landing_action.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/analytics/landing_measures.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_login_gate.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/street_device.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_state_view.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/widgets/street_gate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

class CompreiNoTopoApp extends StatefulWidget {
  const CompreiNoTopoApp({super.key});

  @override
  State<CompreiNoTopoApp> createState() => _CompreiNoTopoAppState();
}

class _CompreiNoTopoAppState extends State<CompreiNoTopoApp> {
  late final GoRouter _router;
  late final ConnectionSignal _connection;
  late final AnalyticsGate _analytics;
  late final AppLifecycleListener _streetLifecycle;
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _router = AppRouter.createRouter();
    // Antes da primeira consulta, para que a falha dela já conte.
    _connection = getIt<ConnectionSignal>();
    // Antes da sessão, para a medição saber de quem ela é.
    _analytics = AnalyticsGate(getIt<Analytics>(), getIt<AuthBloc>());
    final street = getIt<StreetCubit>();
    _streetLifecycle = AppLifecycleListener(
      onHide: street.leftScreen,
      onShow: () => unawaited(street.returnedToScreen()),
    );
    getIt<AuthBloc>().add(const AuthStarted());
    getIt<ApiHealthCubit>().checkHealth();
  }

  void _openPath(CntPathTarget target) => openPath(_router, target);

  /// A entrada conta o que a pessoa fez; a medição decide se sai.
  void _landingAction(LandingAction action) {
    final event = landingEvent(action);
    if (event != null) getIt<Analytics>().log(event);
  }

  /// Só onde há medição: sem ela, não há do que avisar.
  void _entered() {
    final screen = _router.routerDelegate.navigatorKey.currentContext;
    final preferences = ScreenFactory.devicePreferences();
    if (screen == null ||
        preferences == null ||
        getIt<Analytics>() is NoopAnalytics) {
      return;
    }
    showMeasurementNotice(screen, preferences: preferences);
  }

  @override
  void dispose() {
    unawaited(_analytics.close());
    _streetLifecycle.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: getIt<ThemeCubit>()),
        BlocProvider<PrivacyCubit>.value(value: getIt<PrivacyCubit>()),
        BlocProvider<A11yCubit>.value(value: getIt<A11yCubit>()),
        BlocProvider<LensCubit>.value(value: getIt<LensCubit>()),
        BlocProvider<BenchCubit>.value(value: getIt<BenchCubit>()),
        BlocProvider<LayoutCubit>.value(value: getIt<LayoutCubit>()),
        BlocProvider<ArrangeHub>.value(value: getIt<ArrangeHub>()),
        BlocProvider<ArrangeTipCubit>.value(value: getIt<ArrangeTipCubit>()),
        BlocProvider<PageSizeCubit>(create: (_) => getIt<PageSizeCubit>()),
        BlocProvider<AuthBloc>.value(value: getIt<AuthBloc>()),
        BlocProvider<StreetCubit>.value(value: getIt<StreetCubit>()),
        AppPortfolioScope.value(value: getIt<PortfolioBloc>()),
        BlocProvider<ApiHealthCubit>.value(value: getIt<ApiHealthCubit>()),
        BlocProvider<SettingsCubit>.value(value: getIt<SettingsCubit>()),
        BlocProvider<PriceAlertsBloc>.value(value: getIt<PriceAlertsBloc>()),
        BlocProvider<NoticesBloc>.value(value: getIt<NoticesBloc>()),
        BlocProvider<PushCubit>.value(value: getIt<PushCubit>()),
        AppFindingsScope(cubit: getIt<FindingsCubit>()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listenWhen: shouldHydrateAuthenticatedProfile,
            listener: (context, state) {
              _scaffoldMessengerKey.currentState?.clearSnackBars();
              final profile = state.session.profile;
              context.read<ThemeCubit>().syncFromProfile(profile.theme.value);
              // A pull reload must never reveal a previously masked balance.
              context.read<PrivacyCubit>().setMasked(
                consumeMaskedReload() || profile.startMasked,
              );
              context.read<A11yCubit>().syncFromProfile(
                textScale: profile.textScale,
                highContrast: profile.highContrast,
                reduceMotion: profile.reduceMotion,
                density: profile.density,
              );
              unawaited(
                context.read<StreetCubit>().sessionStarted(profile.ownerId),
              );
              unawaited(
                context.read<LayoutCubit>().adopt(
                  profile.ownerId,
                  profile.layout,
                ),
              );
            },
          ),
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, current) =>
                previous.isAuthenticated && !current.isAuthenticated,
            listener: (context, state) {
              _scaffoldMessengerKey.currentState?.clearSnackBars();
              getIt<AssetLogos>().clear();
              context.read<StreetCubit>().sessionEnded();
              context.read<ArrangeHub>().signedOut();
              context.read<LayoutCubit>().signedOut();
            },
          ),
          BlocListener<StreetCubit, StreetStateView>(
            listenWhen: (previous, current) =>
                (previous.status == StreetStatus.unlocked) !=
                (current.status == StreetStatus.unlocked),
            listener: (context, _) => _secureScreen(context),
          ),
          BlocListener<AuthBloc, AuthState>(
            listenWhen: shouldApplyAuthenticatedPreferences,
            listener: (context, state) {
              final profile = state.session.profile;
              context.read<ThemeCubit>().syncFromProfile(profile.theme.value);
              context.read<A11yCubit>().syncFromProfile(
                textScale: profile.textScale,
                highContrast: profile.highContrast,
                reduceMotion: profile.reduceMotion,
                density: profile.density,
              );
            },
          ),
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, current) =>
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              final error = state.errorMessage;
              if (error == null || error.isEmpty) return;
              _scaffoldMessengerKey.currentState
                ?..hideCurrentSnackBar()
                ..showSnackBar(cntSnackBar(error, type: CntNoticeType.error));
              context.read<AuthBloc>().add(const AuthErrorDismissed());
            },
          ),
          BlocListener<LayoutCubit, LayoutState>(
            listenWhen: (previous, current) =>
                previous.failures != current.failures,
            listener: (context, state) => _scaffoldMessengerKey.currentState
              ?..hideCurrentSnackBar()
              ..showSnackBar(
                cntSnackBar(state.failure!, type: CntNoticeType.error),
              ),
          ),
          BlocListener<PortfolioBloc, PortfolioState>(
            listenWhen: (previous, current) =>
                current.transactionStatus ==
                    PortfolioTransactionStatus.confirmed &&
                (previous.transactionStatus != current.transactionStatus ||
                    previous.transactionAttemptId !=
                        current.transactionAttemptId),
            listener: (context, state) {
              if (_closed(context)) return;
              // A correction announces itself through the feedback message.
              if (state.feedbackMessage != null) return;
              final txId = state.undoTransactionId;
              final ownerId = state.ownerId;
              final bloc = context.read<PortfolioBloc>();
              final messenger = _scaffoldMessengerKey.currentState;
              if (messenger == null) return;
              announceRecord(
                context,
                messenger,
                state,
                masked: context.read<PrivacyCubit>().state,
                preferences: ScreenFactory.devicePreferences(),
                onUndo: txId == null
                    ? null
                    : () {
                        if (bloc.state.ownerId == ownerId &&
                            bloc.state.undoTransactionId == txId) {
                          bloc.add(
                            PortfolioUndoLastTransactionRequested(
                              transactionId: txId,
                            ),
                          );
                        }
                      },
              );
            },
          ),
          BlocListener<PortfolioBloc, PortfolioState>(
            listenWhen: (previous, current) =>
                previous.feedbackMessage != current.feedbackMessage ||
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              final message = state.errorMessage ?? state.feedbackMessage;
              if (message == null || message.isEmpty) return;
              if (_closed(context)) return;

              _scaffoldMessengerKey.currentState
                ?..hideCurrentSnackBar()
                ..showSnackBar(
                  cntSnackBar(
                    message,
                    type: state.errorMessage == null
                        ? CntNoticeType.success
                        : CntNoticeType.error,
                  ),
                );
              context.read<PortfolioBloc>().add(
                const PortfolioFeedbackCleared(),
              );
            },
          ),
        ],
        child: AppOpenSession(
          access: getIt<CntApiAuthClient>().session,
          messenger: _scaffoldMessengerKey,
          child: AppNotices(
            router: _router,
            taps: getIt<PushService>().taps,
            child: AppSettingsSync(
              child: AppHomeWidgetSync(
                onOpenOverview: () =>
                    _router.go(AppDestination.visaoGeral.path),
                child: BlocBuilder<ThemeCubit, ThemeMode>(
                  builder: (context, themeMode) {
                    return BlocBuilder<A11yCubit, A11yState>(
                      builder: (context, a11y) {
                        return MaterialApp.router(
                          title: 'Comprei no Topo',
                          locale: const Locale('pt', 'BR'),
                          supportedLocales: const [Locale('pt', 'BR')],
                          localizationsDelegates:
                              GlobalMaterialLocalizations.delegates,
                          debugShowCheckedModeBanner: false,
                          scaffoldMessengerKey: _scaffoldMessengerKey,
                          theme: CntTheme.light(
                            highContrast: a11y.highContrast,
                          ),
                          darkTheme: CntTheme.dark(
                            highContrast: a11y.highContrast,
                          ),
                          themeMode: themeMode,
                          routerConfig: _router,
                          builder: (context, child) {
                            final media = MediaQuery.of(context);
                            final highContrast =
                                media.highContrast || a11y.highContrast;
                            final reduceMotion =
                                media.disableAnimations || a11y.reduceMotion;
                            final scale = effectiveTextScale(
                              systemScale: media.textScaler.scale(1),
                              userTextScale: a11y.textScale,
                            );
                            final baseTheme =
                                themeMode == ThemeMode.light ||
                                    (themeMode == ThemeMode.system &&
                                        media.platformBrightness ==
                                            Brightness.light)
                                ? CntTheme.light(highContrast: highContrast)
                                : CntTheme.dark(highContrast: highContrast);
                            final themed = Theme(
                              data: CntTheme.withDensity(
                                baseTheme,
                                viewportWidth: media.size.width,
                                compact:
                                    a11y.density ==
                                    AppDensityPreference.compacta,
                                motion: reduceMotion
                                    ? CntMotion.reduced
                                    : CntMotion.regular,
                              ),
                              child: child ?? const SizedBox.shrink(),
                            );
                            return MediaQuery(
                              data: media.copyWith(
                                textScaler: TextScaler.linear(scale),
                                disableAnimations: reduceMotion,
                                highContrast: highContrast,
                              ),
                              child: ConnectionScope(
                                signal: _connection,
                                child: AuthLoginGate(
                                  onEntered: _entered,
                                  onLandingAction: _landingAction,
                                  showcase: const AppLandingShowcase(),
                                  preferences: getIt<DevicePreferences>(),
                                  child: StreetGate(
                                    onAllowLocation: allowLocation,
                                    onCreatePasskey: context
                                        .read<StreetCubit>()
                                        .createPasskey,
                                    onSignOut: () => context
                                        .read<AuthBloc>()
                                        .add(const AuthSignOutRequested()),
                                    child:
                                        BlocSelector<
                                          AuthBloc,
                                          AuthState,
                                          String?
                                        >(
                                          selector: (state) =>
                                              state.isAuthenticated
                                              ? state.session.profile.ownerId
                                              : null,
                                          builder: (_, owner) => AssetLogoScope(
                                            logos: owner == null
                                                ? null
                                                : getIt<AssetLogos>(),
                                            sessionKey: owner,
                                            child: AppPortfolioEntry(
                                              child: AppMarketActions(
                                                child: CntPathOpener(
                                                  onOpen: _openPath,
                                                  child: CntVoice(
                                                    playful: a11y.playfulTone,
                                                    child: CntReadings(
                                                      shown: a11y.chartReadings,
                                                      child: themed,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Na rua e desbloqueado, o aparelho recusa captura de tela. A proteção entra
/// na hora e só sai depois do quadro seguinte, já sem a carteira na tela.
void _secureScreen(BuildContext context) {
  final street = context.read<StreetCubit>();
  final device = getIt<StreetDevice>();
  bool unlocked() => street.state.status == StreetStatus.unlocked;
  if (unlocked()) {
    unawaited(device.setSecure(true));
    return;
  }
  unawaited(
    WidgetsBinding.instance.endOfFrame.then((_) async {
      if (!unlocked()) await device.setSecure(false);
    }),
  );
}

/// Com o modo rua bloqueado, nenhum aviso cita a carteira.
bool _closed(BuildContext context) =>
    !context.read<StreetCubit>().state.status.isOpen;

/// O pedido do sistema ou, quando ele já não abre, a permissão nos ajustes.
Future<void> allowLocation() async {
  if (await Permission.locationWhenInUse.request().isPermanentlyDenied) {
    await openAppSettings();
  }
}

/// O aviso do registro e, na primeira movimentação da conta, o destaque quando
/// ele fecha. Um aviso novo toma o lugar do anterior, e aqui levaria junto o
/// "Desfazer".
void announceRecord(
  BuildContext context,
  ScaffoldMessengerState messenger,
  PortfolioState state, {
  required bool masked,
  DevicePreferences? preferences,
  VoidCallback? onUndo,
}) {
  // O aviso de sucesso já vibra. O de atenção também encerra um registro.
  if (state.readFailed) CntHaptics.medium();
  messenger.hideCurrentSnackBar();
  final notice = messenger.showSnackBar(
    cntSnackBar(
      state.readFailed
          ? 'Movimentação confirmada. Atualize a carteira para conferir os saldos.'
          : recordedMessage(state, masked: masked),
      type: state.readFailed ? CntNoticeType.warning : CntNoticeType.success,
      action: onUndo == null
          ? null
          : SnackBarAction(label: 'Desfazer', onPressed: onUndo),
    ),
  );
  final before = state.undoSnapshot;
  if (preferences == null ||
      state.readFailed ||
      before == null ||
      before.transactions.isNotEmpty ||
      before.assets.isNotEmpty) {
    return;
  }
  final event = 'primeiro-registro/${state.ownerId}';
  unawaited(
    notice.closed.then((reason) {
      if (reason == SnackBarClosedReason.action ||
          reason == SnackBarClosedReason.remove ||
          !context.mounted ||
          !messenger.mounted) {
        return;
      }
      showCntMoment(
        context,
        messenger: messenger,
        preferences: preferences,
        event: event,
        title: 'Seu primeiro registro',
        message: 'A partir daqui, o app acompanha a sua carteira.',
      );
    }),
  );
}

/// "Compra de 10 PETR4 registrada." Com valores ocultos, sem a quantidade.
String recordedMessage(PortfolioState state, {required bool masked}) {
  final tx = state.snapshot.transactions
      .where((tx) => tx.id == state.undoTransactionId)
      .firstOrNull;
  final ticker = tx?.ticker ?? '';
  if (tx == null || ticker.isEmpty) return 'Movimentação registrada.';
  final trade =
      tx.type == TransactionType.compra || tx.type == TransactionType.venda;
  if (!trade) return 'Movimentação em $ticker registrada.';
  final quantity = tx.quantity;
  final amount = masked || quantity == null
      ? ''
      : '${CntFormat.quantity(quantity)} ';
  return '${tx.type.label} de $amount$ticker registrada.';
}
