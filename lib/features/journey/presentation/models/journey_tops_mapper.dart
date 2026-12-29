import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart'
    show CntCrossingStatus;
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart'
    show WealthPoint;
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart'
    show CntJourneyGroup;
import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_crossing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_memory.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_tops.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';

/// A aba Linha: os saldos mensais da carteira e todos os marcos.
JourneyLineView journeyLineView(
  List<MonthBalance> balances,
  List<JourneyPin> pins,
) => JourneyLineView(
  points: List.unmodifiable([
    for (final month in balances)
      WealthPoint(
        label: CntFormat.monthKey(month.month),
        date: month.date,
        wealth: month.wealth,
      ),
  ]),
  marks: List.unmodifiable([
    for (final pin in pins.reversed) JourneyMarkView.of(pin),
  ]),
);

/// A aba Topos: em travessia, da mais funda para a mais rasa, e superados, do
/// mais recente para o mais antigo.
JourneyTopsView journeyTopsView(
  Iterable<TickerTops> tops, {
  required int notEvaluated,
  bool settled = true,
}) {
  List<JourneyCrossingView> section(
    CrossingStatus status,
    int Function(PurchaseCrossing a, PurchaseCrossing b) order,
  ) {
    final found =
        [
          for (final asset in tops)
            for (final item in asset.crossings)
              if (item.crossing.status == status) (asset, item),
        ]..sort((a, b) {
          final (first, second) = (a.$2.crossing, b.$2.crossing);
          for (final result in [
            order(first, second),
            second.boughtOn.compareTo(first.boughtOn),
            a.$1.ticker.compareTo(b.$1.ticker),
          ]) {
            if (result != 0) return result;
          }
          return first.order.compareTo(second.order);
        });
    return List.unmodifiable([
      for (final (asset, (:crossing, :prices)) in found)
        JourneyCrossingView(
          ticker: asset.ticker,
          status: status == CrossingStatus.overcome
              ? CntCrossingStatus.overcome
              : CntCrossingStatus.crossing,
          days: crossing.days,
          changePct: crossing.changePct,
          boughtOn: crossing.boughtOn,
          paid: crossing.paid,
          // O que foi pago de fato, antes de um desdobramento.
          paidLabel: asset.currency == 'USD'
              ? CntFormat.usd(crossing.price)
              : CntFormat.brl(crossing.price),
          prices: prices,
        ),
    ]);
  }

  return JourneyTopsView(
    crossing: section(
      CrossingStatus.crossing,
      (a, b) => a.changePct.compareTo(b.changePct),
    ),
    overcome: section(
      CrossingStatus.overcome,
      (a, b) => b.overcomeOn!.compareTo(a.overcomeOn!),
    ),
    notEvaluated: notEvaluated,
    settled: settled,
  );
}

JourneyRecallView journeyRecallView(JourneyMemory memory) => switch (memory) {
  ClosingMemory(:final id, :final month) => JourneyRecallView(
    id: id,
    group: CntJourneyGroup.habits,
    text: (voice) => voice.closingAvailable(closingMonthName(month)),
  ),
  PinMemory(:final id, :final pin) => () {
    final mark = JourneyMarkView.of(pin);
    return JourneyRecallView(id: id, group: mark.group, text: mark.title);
  }(),
  PurchaseMemory(:final id, :final ticker, :final years, :final gainPct) =>
    JourneyRecallView(
      id: id,
      group: CntJourneyGroup.tops,
      text: (voice) => voice.purchaseAnniversary(
        years,
        ticker,
        CntFormat.percent(gainPct, decimals: 1),
      ),
    ),
};
