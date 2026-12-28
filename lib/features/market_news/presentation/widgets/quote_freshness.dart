import 'dart:async';

import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/quote_validity.dart';
import 'package:flutter/widgets.dart';

/// De quando é a cotação. Um só prazo local: sem consulta periódica, rede nem
/// temporizador numa aba escondida.
///
/// Sem [at], a cotação do momento não mostra nada, para a faixa não repetir
/// "Agora" em cada item.
class QuoteFreshness extends StatefulWidget {
  const QuoteFreshness(this.validity, {super.key, this.at, this.traded = true});

  final QuoteValidity validity;

  /// Hora do preço, à vista no cabeçalho do ativo.
  final DateTime? at;

  /// [at] é a hora do negócio, e não a da consulta.
  final bool traded;

  @override
  State<QuoteFreshness> createState() => _QuoteFreshnessState();
}

class _QuoteFreshnessState extends VisibleScreenState<QuoteFreshness> {
  Timer? _deadline;

  @override
  void visibilityChanged() {
    _schedule();
    if (screenVisible) setState(() {});
  }

  @override
  void didUpdateWidget(QuoteFreshness oldWidget) {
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
    final validity = widget.validity;
    final at = widget.at;
    final time = at == null ? null : CntFormat.dateTimeBr(at.toIso8601String());
    String join(String state, String about) =>
        time == null ? state : '$state · $about $time';
    switch (validity.at(clock.now())) {
      case QuoteCondition.current:
        return time == null
            ? const SizedBox.shrink()
            : CntFreshness.live(label: 'Preço de $time', revision: at);
      case QuoteCondition.closed:
        return CntFreshness.closed(label: join('Mercado fechado', 'preço de'));
      case QuoteCondition.expired:
        // O prazo é a hora do preço mais a validade.
        final since = validity.deadline!.subtract(QuoteValidity.lifetime);
        final full = CntFormat.dateTimeBr(since.toIso8601String());
        return CntFreshness.stale(
          time == null ? CntFormat.dateBr(since.toLocal()) : full,
          detail: 'Último preço conhecido: $full',
        );
      case QuoteCondition.unconfirmed:
        return CntFreshness.delayed(
          join(
            'Cotação sem confirmação',
            widget.traded ? 'preço de' : 'consulta de',
          ),
          detail: 'A fonte não informou se o preço é do momento.',
        );
    }
  }
}
