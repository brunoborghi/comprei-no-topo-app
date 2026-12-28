import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_dividend_years.dart';

/// O provento anual vem numa lista sem os anos. Os eventos do mesmo perfil têm
/// data: quando a soma deles por ano da data ex repete a lista inteira, os anos
/// ficam provados. Sem essa prova, a lista sai vazia: o ano não se supõe.
///
/// O que tem pagamento marcado para depois de [today] é previsto.
List<CntDividendYear> provenDividendYears(
  DynamicAssetProfileEntity profile, {
  required DateTime today,
}) {
  final annual = profile.annualDps5y;
  final paid = <int, double>{}, expected = <int, double>{};
  for (final (:date, :amount, :payment) in _income(profile)) {
    final into = (payment ?? date).isAfter(today) ? expected : paid;
    into[date.year] = (into[date.year] ?? 0) + amount;
  }
  double total(int year) => (paid[year] ?? 0) + (expected[year] ?? 0);
  if (!annual.any((value) => value > 0)) return const [];
  bool endsAt(int last) => annual.indexed.every(
    // A fonte arredonda a soma em quatro casas.
    (e) => (total(last - annual.length + 1 + e.$1) - e.$2).abs() < 1.01e-4,
  );
  final matches = [
    for (final last in [today.year, today.year - 1])
      if (endsAt(last)) last,
  ];
  if (matches.length != 1) return const [];
  return [
    for (var i = 0; i < annual.length; i++)
      () {
        final year = matches.single - annual.length + 1 + i;
        return CntDividendYear(
          year,
          paid[year] ?? 0,
          expected: expected[year],
          open: year == today.year,
        );
      }(),
  ];
}

/// Quantos meses faltam para um ano de proventos, pelo primeiro evento do
/// perfil. Zero quando ele já tem um ano. Nulo sem evento: não dá para saber.
int? dividendMonthsMissing(
  DynamicAssetProfileEntity profile, {
  required DateTime today,
}) {
  int? first;
  for (final (:date, amount: _, payment: _) in _income(profile)) {
    final month = date.year * 12 + date.month;
    if (!date.isAfter(today) && (first == null || month < first)) first = month;
  }
  if (first == null) return null;
  final months = today.year * 12 + today.month - first + 1;
  return months >= 12 ? 0 : 12 - months;
}

Iterable<({DateTime date, double amount, DateTime? payment})> _income(
  DynamicAssetProfileEntity profile,
) sync* {
  for (final event in profile.events) {
    final date = DateTime.tryParse(event.exDate);
    final amount = event.amountPerShare;
    if (date == null || amount == null || !amount.isFinite || amount <= 0) {
      continue;
    }
    if (event.kind case CorporateEventKind.dividend || CorporateEventKind.jcp) {
      yield (
        date: date,
        amount: amount,
        payment: DateTime.tryParse(event.paymentDate ?? ''),
      );
    }
  }
}
