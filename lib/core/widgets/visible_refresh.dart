import 'dart:async';

import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart'
    show ShellOverlayScope;
import 'package:flutter/widgets.dart';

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

/// Only the countdown needs a local tick every second. Keeping a deadline
/// across visibility changes coalesces all missed intervals into one update.
abstract class VisibleRefreshState<T extends StatefulWidget>
    extends VisibleScreenState<T> {
  Duration get refreshInterval;
  bool get refreshPaused => false;
  bool get loadOnFirstAppearance => false;
  ValueNotifier<int>? get countdown => null;
  void requestRefresh();

  Timer? _timer;
  Duration? _interval;
  DateTime? _due;

  @override
  void didUpdateWidget(covariant T oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_interval != refreshInterval || refreshPaused || _timer == null) {
      _schedule();
    }
  }

  @override
  void visibilityChanged() => _schedule();

  void _schedule() {
    _timer?.cancel();
    _timer = null;
    if (refreshPaused) {
      _due = null;
      return;
    }
    if (!screenVisible) return;
    final now = clock.now();
    final interval = refreshInterval;
    assert(interval > Duration.zero);
    if (_interval != interval || _due == null) {
      final initial = _interval == null && loadOnFirstAppearance;
      _interval = interval;
      _due = initial ? now : now.add(interval);
    }
    if (!_due!.isAfter(now)) {
      _due = now.add(interval);
      requestRefresh();
    }
    final delay = _due!.difference(now);
    final seconds = (delay.inMicroseconds / Duration.microsecondsPerSecond)
        .ceil();
    countdown?.value = seconds;
    _timer = Timer(
      countdown == null ? delay : delay - Duration(seconds: seconds - 1),
      _schedule,
    );
  }

  @override
  void dispose() {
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
