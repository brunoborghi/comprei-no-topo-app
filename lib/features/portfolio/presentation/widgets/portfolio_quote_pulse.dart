import 'dart:async';

import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Requests [PortfolioLiveQuotesRequested] every 15s while the host is visible.
///
/// Pauses when the app/tab is in background or when [TickerMode] is off
/// (Overview kept alive by the indexed shell). Resume fetches immediately.
class PortfolioQuotePulse extends StatefulWidget {
  const PortfolioQuotePulse({
    super.key,
    required this.child,
    this.interval = const Duration(seconds: 15),
  });

  final Widget child;
  final Duration interval;

  @override
  State<PortfolioQuotePulse> createState() => _PortfolioQuotePulseState();
}

class _PortfolioQuotePulseState extends State<PortfolioQuotePulse>
    with WidgetsBindingObserver {
  Timer? _timer;
  bool _foreground = true;
  bool _tickerEnabled = true;

  bool get _active => _foreground && _tickerEnabled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = TickerMode.valuesOf(context).enabled;
    if (enabled == _tickerEnabled) return;
    final wasActive = _active;
    _tickerEnabled = enabled;
    if (!wasActive && _active) {
      _requestQuotes();
    }
    _syncTimer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final foreground = state == AppLifecycleState.resumed;
    if (foreground == _foreground) return;
    final wasActive = _active;
    _foreground = foreground;
    if (!wasActive && _active) {
      _requestQuotes();
    }
    _syncTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;
    if (!_active) return;
    _timer = Timer.periodic(widget.interval, (_) => _requestQuotes());
  }

  void _requestQuotes() {
    if (!mounted || !_active) return;
    context.read<PortfolioBloc>().add(const PortfolioLiveQuotesRequested());
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
