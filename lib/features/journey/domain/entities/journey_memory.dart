import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:equatable/equatable.dart';

/// Uma lembrança da Travessia. O [id] é guardado ao dispensar e não leva ticker,
/// valor nem data de compra.
sealed class JourneyMemory extends Equatable {
  const JourneyMemory(this.id);
  final String id;
}

/// Um marco dos últimos dias.
final class PinMemory extends JourneyMemory {
  PinMemory(this.pin) : super(pin.id);
  final JourneyPin pin;

  @override
  List<Object?> get props => [id, pin];
}

/// O mês que acabou pode ser fechado.
final class ClosingMemory extends JourneyMemory {
  const ClosingMemory(this.month) : super('closing-available/$month');

  /// `AAAA-MM`.
  final String month;

  @override
  List<Object?> get props => [id];
}

/// O aniversário de uma compra que hoje está acima do preço pago.
final class PurchaseMemory extends JourneyMemory {
  const PurchaseMemory(
    super.id, {
    required this.ticker,
    required this.years,
    required this.gainPct,
  });

  final String ticker;
  final int years;

  /// Do preço pago ao de hoje. Sempre positivo.
  final double gainPct;

  @override
  List<Object?> get props => [id, ticker, years, gainPct];
}
