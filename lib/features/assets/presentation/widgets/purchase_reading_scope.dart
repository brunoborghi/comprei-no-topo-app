import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/purchase_reading_cubit.dart';

/// Dona da leitura das compras de um ativo enquanto ele está na tela.
class PurchaseReadingScope extends StatefulWidget {
  const PurchaseReadingScope({
    super.key,
    required this.ticker,
    required this.transactions,
    required this.builder,
    this.listed = true,
    this.load = ScreenFactory.loadMarketCandles,
  });

  final String ticker;

  /// Só as do ativo.
  final List<PortfolioTransactionEntity> transactions;

  /// O ativo tem velas a pedir.
  final bool listed;
  final LoadMarketCandles? Function() load;
  final Widget Function(BuildContext context, PurchaseReadingState state)
  builder;

  @override
  State<PurchaseReadingScope> createState() => _PurchaseReadingScopeState();
}

class _PurchaseReadingScopeState extends State<PurchaseReadingScope> {
  late final _cubit = PurchaseReadingCubit(widget.load());

  void _show() =>
      _cubit.show(widget.ticker, widget.transactions, listed: widget.listed);

  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void didUpdateWidget(PurchaseReadingScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    _show();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PurchaseReadingCubit, PurchaseReadingState>(
        bloc: _cubit,
        builder: widget.builder,
      );
}
