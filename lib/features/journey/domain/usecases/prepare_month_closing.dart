import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_guide.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_tax_report.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/income_snowball.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:equatable/equatable.dart';

/// O que o fechamento lê da carteira, além da história.
final class ClosingPortfolio extends Equatable {
  const ClosingPortfolio({
    this.assets = const [],
    this.allocations,
    this.hasTargets = false,
    this.incomeKnown = true,
  });

  final List<PortfolioAssetEntity> assets;

  /// O peso e a meta de cada classe. Nulo quando os pesos não são certos.
  final List<ClassAllocationEntry>? allocations;

  /// A pessoa definiu metas por classe.
  final bool hasTargets;

  /// A lista de proventos chegou.
  final bool incomeKnown;

  @override
  List<Object?> get props => [assets, allocations, hasTargets, incomeKnown];
}

/// Um provento recebido no mês.
typedef ClosingPayment = ({DateTime day, String ticker, double totalBrl});

/// O que o roteiro mostra de um mês. O que é nulo não pôde ser apurado. O
/// imposto vem à parte, do relatório fiscal.
final class MonthClosingDraft extends Equatable {
  const MonthClosingDraft({
    required this.month,
    required this.incomeBrl,
    required this.received,
    required this.incomeYear,
    required this.contributed,
    required this.hasTargets,
    required this.balanced,
    required this.maxGapPp,
    required this.classes,
    required this.magic,
  });

  /// `AAAA-MM`.
  final String month;

  /// Só para mostrar: não é guardado.
  final double? incomeBrl;

  /// Os pagamentos do mês, do mais recente ao mais antigo. Nulo quando a lista
  /// de proventos não cobre o mês.
  final List<ClosingPayment>? received;

  /// O recebido em doze meses, até [month]. Nulo é mês sem dado.
  final List<double?>? incomeYear;
  final bool? contributed;

  final bool hasTargets;
  final bool? balanced;
  final double? maxGapPp;

  /// As classes com meta ou saldo, só para mostrar. Vazio sem [maxGapPp].
  final List<ClassAllocationEntry> classes;
  final List<String> magic;

  ClosingRecord record(ClosingTax? tax) => ClosingRecord(
    balanced: balanced,
    maxGapPp: maxGapPp,
    tax: tax,
    magic: magic,
  );

  @override
  List<Object?> get props => [
    month,
    incomeBrl,
    received,
    incomeYear,
    contributed,
    hasTargets,
    balanced,
    maxGapPp,
    classes,
    magic,
  ];
}

/// Monta os passos do fechamento a partir da carteira já carregada. Só o passo
/// do imposto lê a rede.
final class PrepareMonthClosing {
  PrepareMonthClosing(MagicNumberService magic)
    : _snowball = IncomeSnowball(magic);
  final IncomeSnowball _snowball;

  /// O maior desvio que ainda está dentro da meta, em pontos percentuais.
  static const balancedGapPp = 5.0;

  /// Nulo quando [month] não pode ser fechado: fora da janela, antes do começo
  /// da carteira ou já fechado.
  MonthClosingDraft? call(
    JourneyInput input,
    ClosingPortfolio portfolio,
    String month,
  ) {
    if (!input.complete ||
        !ClosingMonths.allows(month, input.now) ||
        !startedBy(input, month) ||
        input.closings.any((closing) => closing.month == month)) {
      return null;
    }
    final gap = _gap(portfolio);
    return MonthClosingDraft(
      month: month,
      incomeBrl: portfolio.incomeKnown ? _income(input, month) : null,
      received: portfolio.incomeKnown ? _received(input, month) : null,
      incomeYear: portfolio.incomeKnown ? _incomeYear(input, month) : null,
      contributed: switch (input.balances
          .where((point) => point.month == month)
          .firstOrNull
          ?.contribution) {
        final value? when value.isFinite => value > 0,
        _ => null,
      },
      hasTargets: portfolio.hasTargets,
      balanced: gap == null ? null : gap <= balancedGapPp,
      maxGapPp: gap,
      classes: [
        if (gap != null)
          for (final entry in portfolio.allocations!)
            if (entry.actualPct != 0 || entry.targetPct != 0) entry,
      ],
      magic: _magic(input, portfolio.assets),
    );
  }

  /// A carteira já existia em [month].
  static bool startedBy(JourneyInput input, String month) {
    final index = ClosingMonths.index(month);
    if (index == null) return false;
    return input.settled.any(
          (row) => row.$1.year * 12 + row.$1.month - 1 <= index,
        ) ||
        input.balances.any((point) {
          final at = ClosingMonths.index(point.month);
          return at != null && at <= index;
        });
  }

  static double _income(JourneyInput input, String month) => input.incomeMonths
      .where((point) => point.month == month && point.total.isFinite)
      .fold(0, (sum, point) => sum + point.total);

  /// Nulo quando a lista de proventos veio cortada antes do fim do mês.
  static List<double?> _incomeYear(JourneyInput input, String month) {
    final last = ClosingMonths.index(month)!;
    final totals = <int, double>{};
    for (final point in input.incomeMonths) {
      final index = ClosingMonths.index(point.month);
      if (index == null || !point.total.isFinite) continue;
      totals[index] = (totals[index] ?? 0) + point.total;
    }
    return [for (var i = last - 11; i <= last; i++) totals[i]];
  }

  static List<ClosingPayment>? _received(JourneyInput input, String month) {
    final index = ClosingMonths.index(month)!;
    final since = input.incomeEntriesSince;
    if (since != null &&
        !since.isBefore(DateTime.utc(index ~/ 12, index % 12 + 1))) {
      return null;
    }
    return [
      for (final entry in input.received)
        if (entry.totalBrl > 0 &&
            entry.day.year * 12 + entry.day.month - 1 == index)
          entry,
    ]..sort((a, b) {
      final day = b.day.compareTo(a.day);
      return day != 0 ? day : a.ticker.compareTo(b.ticker);
    });
  }

  /// Com a precisão de um centésimo de ponto, para a soma não mudar a situação.
  static double? _gap(ClosingPortfolio portfolio) {
    final classes = portfolio.allocations;
    if (!portfolio.hasTargets || classes == null || classes.isEmpty) {
      return null;
    }
    var gap = 0.0;
    for (final entry in classes) {
      final distance = (entry.actualPct - entry.targetPct).abs();
      if (!distance.isFinite) return null;
      gap = math.max(gap, distance);
    }
    return ((gap * 100).round() / 100).clamp(0, 100).toDouble();
  }

  List<String> _magic(JourneyInput input, List<PortfolioAssetEntity> assets) =>
      List.unmodifiable(
        {
          for (final asset in _snowball.read(input, assets: assets))
            if (asset.reached && ClosingRecord.isTicker(asset.ticker))
              asset.ticker,
        }.take(ClosingRecord.maxMagic),
      );

  /// A situação do imposto de [month], a mesma que Imposto de Renda mostra. Nula
  /// quando a leitura falha, é cancelada ou o próprio mês está a conferir.
  static Future<ClosingTax?> readTax(QueryTaxReport query, String month) async {
    final index = ClosingMonths.index(month);
    if (index == null) return null;
    final result = await query.read(index ~/ 12, null);
    return switch (result) {
      Success(:final data) => switch (taxGuideOfMonth(data, index % 12 + 1)) {
        TaxGuide.paid => ClosingTax.paid,
        TaxGuide.due => ClosingTax.due,
        TaxGuide.below => ClosingTax.below,
        TaxGuide.none => ClosingTax.none,
        TaxGuide.toCheck => null,
      },
      Err() => null,
    };
  }
}
