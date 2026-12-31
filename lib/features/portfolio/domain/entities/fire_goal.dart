import 'package:comprei_no_topo_app/core/config/remote_defaults/platform_defaults.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:equatable/equatable.dart';

/// Single source of truth for default FIRE target parameters shared across
/// `Visão geral`, `Proventos e extrato`, and `Simulador FIRE`.
final class FireTargetDefaults {
  const FireTargetDefaults._();

  static const double monthlyIncomeBrl = PlatformDefaults.fireMonthlyIncome;
  static const double swrPct = PlatformDefaults.fireWithdrawalPct;
  static const double targetPatrimonyBrl =
      (monthlyIncomeBrl * 12.0) / (swrPct / 100.0); // R$ 2.400.000,00

  static double progressPct(double balanceBrl) {
    if (targetPatrimonyBrl <= 0) return 0;
    return (balanceBrl / targetPatrimonyBrl * 100.0).clamp(0.0, 100.0);
  }
}

/// Investment goal with its own revision.
final class FireGoal extends Equatable {
  @override
  List<Object?> get props => [income, swr, revision];
  const FireGoal(this.income, this.swr, this.revision);
  final double income, swr;
  final int? revision;
  double get capital => income * 1200 / swr;
  double progress(double balance) =>
      (balance / capital * 100).clamp(0, 100).toDouble();

  /// A meta de quem ainda não gravou uma.
  FireGoal.initial(RemoteSettings settings)
    : this(settings.fireMonthlyIncome, settings.fireWithdrawalPct, null);

  static const defaults = FireGoal(
    FireTargetDefaults.monthlyIncomeBrl,
    FireTargetDefaults.swrPct,
    null,
  );
}
