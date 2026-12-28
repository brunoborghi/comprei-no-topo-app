import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/trade_mark.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'position_summit.dart';
import 'purchase_reading_scope.dart';

/// Os movimentos do titular num ativo e o preço médio dele, para o gráfico do
/// Mercado. Com valores ocultos, o preço médio não sai daqui.
class PositionTrades extends StatelessWidget {
  const PositionTrades({
    super.key,
    required this.symbol,
    required this.builder,
  });

  final String symbol;
  final Widget Function(
    BuildContext context,
    List<TradeMark> trades,
    double? averagePrice,
    Widget Function(BuildContext context, TradeMark mark) label,
  )
  builder;

  static String _key(String? ticker) =>
      (ticker ?? '').trim().toUpperCase().replaceFirst(RegExp(r'\.SA$'), '');

  @override
  Widget build(BuildContext context) {
    final key = _key(symbol);
    final masked = context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    return BlocBuilder<PortfolioFeed, PortfolioView>(
      bloc: context.read<PortfolioFeed>(),
      buildWhen: (old, next) => old.snapshot != next.snapshot,
      builder: (context, view) {
        final asset = view.snapshot.assets
            .where((asset) => _key(asset.ticker) == key)
            .firstOrNull;
        final average =
            !masked &&
                asset != null &&
                asset.effectiveDisplayProfile.hasAvgPrice &&
                asset.avgPrice > 0
            ? asset.avgPrice
            : null;
        final currency = asset?.currency == CurrencyCode.usd
            ? CntCurrency.usd
            : CntCurrency.brl;
        final List<PortfolioTransactionEntity> transactions = [
          for (final tx in view.snapshot.transactions)
            if (_key(tx.ticker) == key) tx,
        ];
        return PurchaseReadingScope(
          ticker: key,
          transactions: transactions,
          builder: (context, state) => builder(
            context,
            state.reading.marks,
            average,
            (_, mark) => tradeLabel(mark, currency),
          ),
        );
      },
    );
  }
}
