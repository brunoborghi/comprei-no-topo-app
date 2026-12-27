import 'quote_validity.dart';

enum LiveRefreshCondition {
  /// Nothing valid was ever received. No claim can be made.
  absent,
  loading,
  current,
  closed,

  /// The refresh works, but the trade time does not certify a live price.
  unconfirmed,
  stale,
  paused,
}

/// Derives the refresh badge from the last valid response, never from the
/// timer alone.
LiveRefreshCondition liveRefreshCondition({
  required bool paused,
  required bool failed,
  required bool hasSeries,
  required QuoteCondition quote,
}) {
  if (paused) return LiveRefreshCondition.paused;
  if (!hasSeries) {
    return failed ? LiveRefreshCondition.absent : LiveRefreshCondition.loading;
  }
  if (failed) return LiveRefreshCondition.stale;
  return switch (quote) {
    QuoteCondition.current => LiveRefreshCondition.current,
    QuoteCondition.closed => LiveRefreshCondition.closed,
    _ => LiveRefreshCondition.unconfirmed,
  };
}
