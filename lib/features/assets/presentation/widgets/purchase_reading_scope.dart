import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/purchase_reading_cubit.dart';

/// Uma leitura só para os blocos de uma tela que mostram o mesmo ativo: as velas
/// vêm uma vez. Os [PurchaseReadingScope] de baixo usam a dela.
class PurchaseReadingHost extends StatefulWidget {
  const PurchaseReadingHost({
    super.key,
    required this.ticker,
    required this.transactions,
    required this.child,
    this.listed = true,
    this.load = ScreenFactory.loadMarketCandles,
  });

  final String ticker;

  /// Só as do ativo.
  final List<PortfolioTransactionEntity> transactions;

  /// O ativo tem velas a pedir.
  final bool listed;
  final LoadMarketCandles? Function() load;
  final Widget child;

  @override
  State<PurchaseReadingHost> createState() => _PurchaseReadingHostState();
}

class _PurchaseReadingHostState extends State<PurchaseReadingHost> {
  late final _cubit = PurchaseReadingCubit(widget.load());

  void _show() =>
      _cubit.show(widget.ticker, widget.transactions, listed: widget.listed);

  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void didUpdateWidget(PurchaseReadingHost oldWidget) {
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
      BlocProvider.value(value: _cubit, child: widget.child);
}

/// A leitura das compras de um ativo: a de um [PurchaseReadingHost] acima ou,
/// sem ele, uma própria.
class PurchaseReadingScope extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final reading = BlocBuilder<PurchaseReadingCubit, PurchaseReadingState>(
      builder: builder,
    );
    return context.read<PurchaseReadingCubit?>() != null
        ? reading
        : PurchaseReadingHost(
            ticker: ticker,
            transactions: transactions,
            listed: listed,
            load: load,
            child: reading,
          );
  }
}
