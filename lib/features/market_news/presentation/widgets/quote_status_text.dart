import 'dart:async';

import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/quote_validity.dart';
import 'package:flutter/widgets.dart';

/// One local deadline. No polling, network access or hidden-tab timer.
class QuoteStatusText extends StatefulWidget {
  const QuoteStatusText(this.validity, {super.key});
  final QuoteValidity validity;
  @override
  State<QuoteStatusText> createState() => _QuoteStatusTextState();
}

class _QuoteStatusTextState extends VisibleScreenState<QuoteStatusText> {
  Timer? _deadline;
  @override
  void visibilityChanged() {
    _schedule();
    if (screenVisible) setState(() {});
  }

  @override
  void didUpdateWidget(QuoteStatusText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.validity.deadline != oldWidget.validity.deadline) _schedule();
  }

  void _schedule() {
    _deadline?.cancel();
    final expiry = widget.validity.deadline;
    if (!screenVisible || expiry == null) return;
    final remaining = expiry.difference(clock.now());
    if (remaining.isNegative) return;
    _deadline = Timer(remaining + const Duration(milliseconds: 1), () {
      if (mounted && screenVisible) setState(() {});
    });
  }

  @override
  void dispose() {
    _deadline?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final condition = widget.validity.at(clock.now());
    if (condition == QuoteCondition.current) return const SizedBox.shrink();
    return Text(
      switch (condition) {
        QuoteCondition.closed => 'Mercado fechado',
        QuoteCondition.expired => 'Cotação vencida',
        _ => 'Cotação sem confirmação',
      },
      style: context.cntText.labelSemiBold.copyWith(
        color: condition == QuoteCondition.closed
            ? context.cnt.textSecondary
            : context.cnt.warning,
      ),
    );
  }
}
