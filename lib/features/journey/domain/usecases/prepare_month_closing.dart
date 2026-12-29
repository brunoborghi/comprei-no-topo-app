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

/// O que o roteiro mostra de um mês. O que é nulo não pôde ser apurado. O
/// imposto vem à parte, do relatório fiscal.
final class MonthClosingDraft extends Equatable {
  const MonthClosingDraft({
    required this.month,
    required this.incomeBrl,
    required this.payments,
    required this.contributed,
    required this.hasTargets,
    required this.balanced,
    required this.maxGapPp,
    required this.magic,
  });

  /// `AAAA-MM`.
  final String month;

  /// Só para mostrar: não é guardado.
  final double? incomeBrl;
  final int? payments;
  final bool? contributed;

  final bool hasTargets;
  final bool? balanced;
  final double? maxGapPp;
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
    payments,
    contributed,
    hasTargets,
    balanced,
    maxGapPp,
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
      payments: portfolio.incomeKnown ? _payments(input, month) : null,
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
  static int? _payments(JourneyInput input, String month) {
    final index = ClosingMonths.index(month)!;
    final since = input.incomeEntriesSince;
    if (since != null &&
        !since.isBefore(DateTime.utc(index ~/ 12, index % 12 + 1))) {
      return null;
    }
    return input.received
        .where(
          (entry) =>
              entry.totalBrl > 0 &&
              entry.day.year * 12 + entry.day.month - 1 == index,
        )
        .length;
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

  /// A situação do imposto de [month], de uma leitura do relatório do ano. Nula
  /// quando a leitura falha, é cancelada ou não é definitiva.
  static Future<ClosingTax?> readTax(QueryTaxReport query, String month) async {
    final index = ClosingMonths.index(month);
    if (index == null) return null;
    final result = await query.read(index ~/ 12, null);
    return switch (result) {
      Success(:final data) => switch (settledTaxGuide(data, index % 12 + 1)) {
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
