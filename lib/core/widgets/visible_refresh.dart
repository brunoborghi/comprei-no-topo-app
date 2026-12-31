import 'dart:async';

import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_refresh.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart'
    show ShellOverlayScope;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The shell retains offstage branches. A mounted widget can also be covered
/// by a route or belong to a background browser tab.
abstract class VisibleScreenState<T extends StatefulWidget> extends State<T>
    with WidgetsBindingObserver {
  bool _routeVisible = false;
  bool _foreground = false;
  bool get screenVisible => _routeVisible && _foreground;

  @override
  void initState() {
    super.initState();
    final binding = WidgetsBinding.instance;
    _foreground =
        (binding.lifecycleState ?? AppLifecycleState.resumed) ==
        AppLifecycleState.resumed;
    binding.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final wasVisible = screenVisible;
    _routeVisible =
        TickerMode.valuesOf(context).enabled &&
        !ShellOverlayScope.coveredOf(context) &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (wasVisible != screenVisible) visibilityChanged();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final wasVisible = screenVisible;
    _foreground = state == AppLifecycleState.resumed;
    if (wasVisible != screenVisible) visibilityChanged();
  }

  @protected
  void visibilityChanged();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

/// O pedido de atualizar a tela à vista, como puxar a página na Web. As telas
/// visíveis relêem o que mostram, sem guarda.
final class ScreenRefresh extends ChangeNotifier {
  ScreenRefresh._();
  static final instance = ScreenRefresh._();

  void request() => notifyListeners();
}

/// Only the countdown needs a local tick every second. Keeping the last read
/// across visibility changes coalesces all missed intervals into one update.
abstract class VisibleRefreshState<T extends StatefulWidget>
    extends VisibleScreenState<T> {
  /// O mercado do dado à vista. Nulo é um dado que não depende de pregão.
  MarketKind? get market => null;

  /// Com o mercado aberto.
  Duration get refreshInterval;

  /// Os mercados à vista. Só uma tela com vários deles precisa trocar.
  Map<MarketKind, Duration> get refreshIntervals => {
    // Cripto não fecha.
    market ?? MarketKind.crypto: refreshInterval,
  };
  bool get refreshPaused => false;
  bool get loadOnFirstAppearance => false;
  void requestRefresh();

  @protected
  void refreshMarkets(Set<MarketKind> due) => requestRefresh();

  @protected
  void screenRefreshRequested() => requestRefresh();

  /// Sem o cubit, os padrões com todos os mercados abertos: nada informou que
  /// algum fechou.
  @protected
  SettingsState get platform => _platform ?? _alwaysOpen;
  SettingsState? _platform;
  static const _open = MarketSession(open: true);
  static const _alwaysOpen = SettingsState(
    settings: RemoteSettings.defaults,
    sessions: MarketSessions(b3: _open, us: _open, fx: _open, crypto: _open),
  );

  /// Os pregões agora. Uma virada que já passou não espera a próxima leitura
  /// da configuração.
  @protected
  MarketSessions get sessions => platform.sessions.renewed(
    clock.now(),
    b3: platform.settings.b3Hours,
    us: platform.settings.usHours,
  );

  final _reads = MarketRefreshClock();
  Timer? _timer;
  bool _appeared = false;

  @override
  void initState() {
    super.initState();
    ScreenRefresh.instance.addListener(_refreshScreen);
  }

  @override
  void didChangeDependencies() {
    final known = _platform;
    _platform = context.watch<SettingsCubit?>()?.state;
    super.didChangeDependencies();
    if (known != null && known != _platform) _schedule();
  }

  @override
  void didUpdateWidget(covariant T oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  @override
  void visibilityChanged() => _schedule();

  void _refreshScreen() {
    if (!screenVisible) return;
    // A contagem recomeça desta leitura.
    _reads.clear();
    screenRefreshRequested();
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = null;
    if (refreshPaused) {
      _reads.clear();
      return;
    }
    if (!screenVisible) return;
    final now = clock.now();
    final (:due, :next) = _reads.plan(
      intervals: refreshIntervals,
      closed: platform.settings.closedRefresh,
      sessions: sessions,
      now: now,
    );
    // A primeira leitura acontece com o mercado aberto ou fechado.
    if (!_appeared && loadOnFirstAppearance) {
      requestRefresh();
    } else if (due.isNotEmpty) {
      refreshMarkets(due);
    }
    _appeared = true;
    if (next != null) _timer = Timer(next.difference(now), _schedule);
  }

  @override
  void dispose() {
    ScreenRefresh.instance.removeListener(_refreshScreen);
    _timer?.cancel();
    super.dispose();
  }
}

/// A user may switch screens while a filter is waiting for the last keystroke.
/// Retain the latest intent and submit it only once the screen is visible.
abstract class VisibleFilterState<T extends StatefulWidget>
    extends VisibleScreenState<T> {
  Timer? _timer;
  VoidCallback? _deferred;

  bool get filterVisible => screenVisible;
  bool get filterPending => _timer?.isActive == true || _deferred != null;

  void cancelFilter() {
    _timer?.cancel();
    _deferred = null;
  }

  void debounceFilter(Duration delay, VoidCallback submit) {
    cancelFilter();
    _timer = Timer(delay, () {
      if (filterVisible) {
        submit();
      } else {
        _deferred = submit;
      }
    });
  }

  @override
  void visibilityChanged() {
    final submit = _deferred;
    if (filterVisible && submit != null) debounceFilter(Duration.zero, submit);
  }

  @override
  void dispose() {
    cancelFilter();
    super.dispose();
  }
}
