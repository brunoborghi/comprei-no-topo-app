import 'package:comprei_no_topo_app/features/insights/domain/entities/mirror_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:equatable/equatable.dart';

/// Um mês `AAAA-MM`. Nulos quando a origem não informa o aporte ou o retorno.
typedef MirrorMonth = ({String month, double? contribution, double? returnPct});

/// Uma posição em carteira. [weightPct] é nulo sem preço.
typedef MirrorPosition = ({String ticker, double? weightPct});

/// O que o Espelho lê da carteira já carregada.
final class MirrorInput extends Equatable {
  MirrorInput({
    required this.transactions,
    required this.months,
    required this.positions,
    required DateTime now,
  }) : now = DateTime.utc(now.year, now.month, now.day);

  /// As que já aconteceram, sem as canceladas.
  final List<PortfolioTransactionEntity> transactions;
  final List<MirrorMonth> months;
  final List<MirrorPosition> positions;

  /// O dia de hoje em Brasília, sem hora.
  final DateTime now;

  late final int purchases = transactions.where(_isPurchase).length;

  @override
  List<Object?> get props => [transactions, months, positions, now];
}

/// As compras contra a faixa de 52 semanas, já avaliadas por `readPurchases`.
final class MirrorPrices extends Equatable {
  const MirrorPrices({
    required this.assessed,
    required this.nearHigh,
    this.failed = 0,
  }) : assert(nearHigh >= 0 && nearHigh <= assessed);

  /// Compras com a faixa de preço da época.
  final int assessed;

  /// Entre [assessed], as do terço superior.
  final int nearHigh;

  /// Ativos cujos preços não vieram.
  final int failed;

  @override
  List<Object?> get props => [assessed, nearHigh, failed];
}

bool _isPurchase(PortfolioTransactionEntity tx) =>
    tx.type == TransactionType.compra;

/// As leituras do histórico de compras. Função pura: conta e não qualifica. Sem
/// amostra, a leitura não existe, e nada vira zero.
abstract final class BehaviorMirror {
  /// A partir de quantas compras há o que ler.
  static const minPurchases = 12;
  static const _topAssets = 3;

  static List<MirrorReading> read(MirrorInput input, MirrorPrices prices) {
    if (input.purchases < minPurchases) return const [];
    return List.unmodifiable([
      if (prices.assessed > 0)
        MirrorReading(
          id: MirrorReadingId.nearHigh,
          count: prices.nearHigh,
          sample: prices.assessed,
        ),
      ?_afterRise(input),
      _fewAssets(input),
      ?_untouched(input),
    ]);
  }

  /// Compras sem a faixa de preço da época, por qualquer motivo.
  static int skipped(MirrorInput input, MirrorPrices prices) =>
      input.purchases - prices.assessed;

  static MirrorReading? _afterRise(MirrorInput input) {
    final returns = <int, double>{
      for (final point in input.months)
        if ((ManagementReport.monthIndex(point.month), point.returnPct)
            case (final month?, final pct?) when pct.isFinite)
          month: pct,
    };
    var count = 0, sample = 0;
    for (final point in input.months) {
      final month = ManagementReport.monthIndex(point.month);
      if (month == null || (point.contribution ?? 0) <= 0) continue;
      final before = returns[month - 1];
      if (before == null) continue;
      sample++;
      if (before > 0) count++;
    }
    return sample == 0
        ? null
        : MirrorReading(
            id: MirrorReadingId.afterRise,
            count: count,
            sample: sample,
          );
  }

  static MirrorReading _fewAssets(MirrorInput input) {
    final counts = <String, int>{};
    for (final tx in input.transactions.where(_isPurchase)) {
      final ticker = _key(tx.ticker);
      if (ticker.isNotEmpty) counts[ticker] = (counts[ticker] ?? 0) + 1;
    }
    final most = counts.values.toList()..sort((a, b) => b.compareTo(a));
    return MirrorReading(
      id: MirrorReadingId.fewAssets,
      count: most.take(_topAssets).fold(0, (sum, count) => sum + count),
      sample: input.purchases,
    );
  }

  static MirrorReading? _untouched(MirrorInput input) {
    final last = <String, DateTime>{};
    for (final tx in input.transactions.where(_isPurchase)) {
      final date = tx.parsedDate, ticker = _key(tx.ticker);
      if (date == null || ticker.isEmpty) continue;
      final day = DateTime.utc(date.year, date.month, date.day);
      if (last[ticker]?.isAfter(day) != true) last[ticker] = day;
    }
    final now = input.now;
    final limit = DateTime.utc(now.year - 1, now.month, now.day);
    final sample = <String>{}, quiet = <String>{};
    double? weight = 0;
    for (final position in input.positions) {
      final ticker = _key(position.ticker);
      // Sem compra registrada, não há data de onde contar.
      final bought = last[ticker];
      if (bought == null) continue;
      sample.add(ticker);
      if (bought.isAfter(limit)) continue;
      quiet.add(ticker);
      final part = position.weightPct;
      weight = weight == null || part == null || !part.isFinite
          ? null
          : weight + part;
    }
    return sample.isEmpty
        ? null
        : MirrorReading(
            id: MirrorReadingId.untouched,
            count: quiet.length,
            sample: sample.length,
            weightPct: quiet.isEmpty ? null : weight,
          );
  }

  /// `VALE3.SA` e `vale3` são o mesmo ativo.
  static String _key(String? ticker) =>
      (ticker ?? '').trim().toUpperCase().replaceFirst(RegExp(r'\.SA$'), '');
}
