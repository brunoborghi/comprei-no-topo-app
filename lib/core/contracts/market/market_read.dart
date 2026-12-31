import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';

typedef MarketRead = CancellationSignal;

/// Only the most recent read for this particular consumer can publish.
final class LatestMarketRead {
  MarketRead? _active;
  MarketRead start({bool fresh = false}) {
    cancel();
    return _active = MarketRead(fresh: fresh);
  }

  void cancel() {
    _active?.cancel();
    _active = null;
  }
}
