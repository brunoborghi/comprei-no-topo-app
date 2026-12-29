import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_settings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/repositories/journey_settings_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

import 'journey_fixture.dart';

IncomeStep incomeStep(String id, String label, double value) =>
    IncomeStep(id: id, label: label, monthlyBrl: value);

/// Um fundo de R$ 10,00 por cota. Com [dy] de 12%, o Magic Number é 100.
PortfolioAssetEntity incomeAsset(
  String ticker, {
  double quantity = 40,
  double? dy = 12,
  double? balance,
  double? totalDividends,
}) => PortfolioAssetEntity(
  id: ticker,
  ownerId: 'uid',
  ticker: ticker,
  name: ticker,
  assetClass: AssetClass.fiis,
  sector: 'Papel',
  currency: CurrencyCode.brl,
  quantity: quantity,
  avgPrice: 10,
  currentPrice: 10,
  fxRate: 1,
  balanceBrl: balance ?? quantity * 10,
  investedBrl: quantity * 10,
  dy12m: dy,
  totalDividendsBrl: totalDividends,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

/// O que está gravado, sem rede. [failRead] e [failSave] valem até serem
/// desligados; [hold] segura as respostas.
class FakeJourneySettings implements JourneySettingsRepository {
  FakeJourneySettings([List<IncomeStep> steps = const [], this.owner = 'uid'])
    : saved = JourneySettings(ownerId: owner, incomeSteps: steps);

  String owner;
  JourneySettings saved;
  Failure? failRead, failSave;
  Completer<void>? hold;
  int reads = 0, writes = 0;
  final _changes = StreamController<JourneySettings>.broadcast();

  @override
  Stream<JourneySettings> get changes => _changes.stream;

  /// Outra tela gravou.
  void announce(JourneySettings settings) => _changes.add(settings);

  @override
  Future<Result<JourneySettings>> read({bool refresh = false}) async {
    reads++;
    final answer = saved, failure = failRead;
    await hold?.future;
    return failure == null ? Success(answer) : Err(failure);
  }

  @override
  Future<Result<JourneySettings>> saveSteps(
    List<IncomeStep> steps, {
    required JourneySettings base,
  }) async {
    writes++;
    await hold?.future;
    if (failSave case final failure?) return Err(failure);
    saved = JourneySettings(
      ownerId: base.ownerId,
      incomeSteps: steps,
      closings: saved.closings,
    );
    _changes.add(saved);
    return Success(saved);
  }

  @override
  Future<Result<JourneySettings>> closeMonth(
    String month,
    ClosingRecord record, {
    required JourneySettings base,
  }) async {
    writes++;
    await hold?.future;
    if (failSave case final failure?) return Err(failure);
    if (saved.closings.any((closing) => closing.month == month)) {
      return const Err(ConflictFailure(message: 'Este mês já foi fechado.'));
    }
    saved = JourneySettings(
      ownerId: base.ownerId,
      incomeSteps: saved.incomeSteps,
      closings: [
        ...saved.closings,
        MonthClosing(month: month, closedAt: journeyNow, record: record),
      ]..sort((a, b) => a.month.compareTo(b.month)),
    );
    _changes.add(saved);
    return Success(saved);
  }
}
