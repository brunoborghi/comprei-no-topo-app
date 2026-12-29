import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:equatable/equatable.dart';

/// Um ativo a caminho do Magic Number. Sem data: o app não guarda o histórico
/// de preço e de rendimento que diria quando ele foi atingido.
final class SnowballReading extends Equatable {
  const SnowballReading({
    required this.ticker,
    required this.quantity,
    required this.magicUnits,
    required this.incomePct,
  });

  final String ticker;
  final double quantity;
  final int magicUnits;

  /// Proventos recebidos em toda a história sobre o saldo de hoje.
  final double incomePct;

  bool get reached => quantity >= magicUnits;

  /// Pode passar de 100. Revela a quantidade de cotas.
  double get magicPct => quantity / magicUnits * 100;

  @override
  List<Object?> get props => [ticker, quantity, magicUnits, incomePct];
}

/// A bola de neve de cada ativo elegível, com o Magic Number do serviço que
/// Independência usa.
final class IncomeSnowball {
  const IncomeSnowball(this._magic);
  final MagicNumberService _magic;

  /// Do maior percentual do Magic Number ao menor. [incomeByTicker] é o total
  /// recebido que a API informa, usado quando a lista de proventos vem cortada.
  List<SnowballReading> read(
    JourneyInput input, {
    required List<PortfolioAssetEntity> assets,
    Map<String, double> incomeByTicker = const {},
  }) {
    final received = <String, double>{};
    if (input.incomeEntriesSince == null) {
      for (final entry in input.received) {
        received[entry.ticker] = (received[entry.ticker] ?? 0) + entry.totalBrl;
      }
    } else {
      incomeByTicker.forEach((ticker, total) {
        received[_key(ticker)] = total;
      });
    }
    return List.unmodifiable(
      <SnowballReading>[
        for (final asset in assets)
          if (_magic.isEligible(asset, input.transactions) &&
              asset.balanceBrl.isFinite &&
              asset.balanceBrl > 0)
            // Sem rendimento ou preço conhecido, não há Magic Number.
            if (_magic.magicUnits(asset, input.transactions) case final units
                when units > 0)
              SnowballReading(
                ticker: _key(asset.ticker),
                quantity: asset.quantity,
                magicUnits: units,
                incomePct:
                    (received[_key(asset.ticker)] ?? 0) /
                    asset.balanceBrl *
                    100,
              ),
      ]..sort((a, b) {
        final byPct = b.magicPct.compareTo(a.magicPct);
        return byPct != 0 ? byPct : a.ticker.compareTo(b.ticker);
      }),
    );
  }

  static String _key(String ticker) => ticker.trim().toUpperCase();
}
