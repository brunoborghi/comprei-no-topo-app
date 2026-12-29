import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/fire_goal.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:equatable/equatable.dart';

/// O que a trilha da renda lê da carteira aberta. Sem [input], ela ainda não
/// chegou.
final class JourneyIncomeReading extends Equatable {
  const JourneyIncomeReading({
    required this.ownerId,
    required this.authenticated,
    required this.input,
    this.pending = false,
    this.unavailable = false,
    this.goal,
    this.assets = const [],
    this.incomeByTicker = const {},
  });

  factory JourneyIncomeReading.of(PortfolioView view, {DateTime? now}) {
    final base = journeyReading(view, now: now), snapshot = view.snapshot;
    // Sem a lista de proventos, uma carteira com história não tem renda zero.
    final known =
        snapshot.dividendsSummary != null || snapshot.transactions.isEmpty;
    return JourneyIncomeReading(
      ownerId: base.ownerId,
      authenticated: base.authenticated,
      input: known ? base.input : null,
      pending: base.pending,
      unavailable: base.unavailable || !known && base.input != null,
      goal: snapshot.fire?.goal,
      assets: snapshot.assets,
      incomeByTicker: {
        for (final ConsolidatedDividendsByTickerEntity row
            in snapshot.dividendsSummary?.byTicker ?? const [])
          row.ticker: row.totalAllTimeBrl,
      },
    );
  }

  final String ownerId;
  final bool authenticated;
  final JourneyInput? input;

  /// Há uma leitura em andamento, e a última falhou.
  final bool pending, unavailable;

  /// A meta gravada na conta. Nula, não há escada padrão.
  final FireGoal? goal;
  final List<PortfolioAssetEntity> assets;

  /// Total recebido por ativo em toda a história.
  final Map<String, double> incomeByTicker;

  @override
  List<Object?> get props => [
    ownerId,
    authenticated,
    input,
    pending,
    unavailable,
    goal,
    assets,
    incomeByTicker,
  ];
}

/// Os campos que alimentam a trilha.
Object journeyIncomeFields(PortfolioView view) =>
    (journeyFields(view), view.snapshot.assets);
