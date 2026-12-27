import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Read-only access to the original stream. Consumers cannot add events or
/// dispose the portfolio. The application owns its lifetime.
final class PortfolioFeed implements StateStreamable<PortfolioView> {
  const PortfolioFeed(this._source);
  final StateStreamableSource<PortfolioView> _source;

  @override
  PortfolioView get state => _source.state;

  @override
  Stream<PortfolioView> get stream => _source.stream;

  bool get isClosed => _source.isClosed;
}
