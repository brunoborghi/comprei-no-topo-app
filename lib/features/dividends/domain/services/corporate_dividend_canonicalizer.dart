import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

/// Client-side fallback matching the BFF cash-event identity:
/// FIIs collapse to one rendimento per competence month (`paymentDate` or
/// `exDate`), and so do the listed funds, that follow their rule.
/// Source rank: `b3` > `brapi` > `yahoo` > `cvm`.
final class CorporateDividendCanonicalizer {
  const CorporateDividendCanonicalizer();

  List<CorporateEventEntity> canonicalize({
    required List<CorporateEventEntity> events,
    required AssetClass assetClass,
  }) {
    if (assetClass != AssetClass.fiis &&
        assetClass != AssetClass.fundosListados) {
      return events;
    }

    final kept = <CorporateEventEntity>[];
    final fiiCash = <String, CorporateEventEntity>{};

    for (final ev in events) {
      if (ev.kind != CorporateEventKind.dividend &&
          ev.kind != CorporateEventKind.jcp) {
        kept.add(ev);
        continue;
      }
      final amount = ev.amountPerShare ?? 0.0;
      if (amount <= 0) continue;

      final key = _competenceKey(ev);
      final existing = fiiCash[key];
      if (existing == null || _isPreferred(ev, existing)) {
        fiiCash[key] = ev;
      }
    }

    kept.addAll(fiiCash.values);
    kept.sort((a, b) => a.exDate.compareTo(b.exDate));
    return kept;
  }

  static String paymentStatus({
    required String paymentDate,
    required DateTime asOf,
  }) {
    final today =
        '${asOf.year.toString().padLeft(4, '0')}-${asOf.month.toString().padLeft(2, '0')}-${asOf.day.toString().padLeft(2, '0')}';
    return paymentDate.compareTo(today) > 0 ? 'A Receber' : 'Pago';
  }

  static String _competenceKey(CorporateEventEntity ev) {
    final competence = (ev.paymentDate != null && ev.paymentDate!.isNotEmpty)
        ? ev.paymentDate!
        : ev.exDate;
    final ym = competence.length >= 7 ? competence.substring(0, 7) : competence;
    final kind = ev.kind == CorporateEventKind.jcp ? 'jcp' : 'dividend';
    return '$ym|$kind';
  }

  static bool _isPreferred(
    CorporateEventEntity candidate,
    CorporateEventEntity incumbent,
  ) {
    final rankCmp = _sourceRank(candidate.source).compareTo(
      _sourceRank(incumbent.source),
    );
    if (rankCmp != 0) return rankCmp > 0;
    final candidateHasPay =
        candidate.paymentDate != null && candidate.paymentDate!.isNotEmpty;
    final incumbentHasPay =
        incumbent.paymentDate != null && incumbent.paymentDate!.isNotEmpty;
    if (candidateHasPay != incumbentHasPay) return candidateHasPay;
    return false;
  }

  static int _sourceRank(String source) {
    return switch (source.trim().toLowerCase()) {
      'b3' => 4,
      'brapi' => 3,
      'yahoo' => 2,
      'cvm' => 1,
      _ => 0,
    };
  }
}
