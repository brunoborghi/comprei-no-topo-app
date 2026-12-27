/// Single source of truth for default FIRE target parameters shared across
/// `Visão Geral`, `Proventos e Extrato`, and `Simulador FIRE`.
final class FireTargetDefaults {
  const FireTargetDefaults._();

  static const double monthlyIncomeBrl = 8000.0;
  static const double swrPct = 4.0;
  static const double targetPatrimonyBrl =
      (monthlyIncomeBrl * 12.0) / (swrPct / 100.0); // R$ 2.400.000,00

  static double progressPct(double balanceBrl) {
    if (targetPatrimonyBrl <= 0) return 0;
    return (balanceBrl / targetPatrimonyBrl * 100.0).clamp(0.0, 100.0);
  }
}

/// Investment goal from the current portfolio revision.
final class FireGoal {
  const FireGoal(this.income, this.swr, this.revision);
  final double income, swr;
  final int? revision;
  double get capital => income * 1200 / swr;
  double progress(double balance) =>
      (balance / capital * 100).clamp(0, 100).toDouble();
  static FireGoal read(Map? reference) {
    final raw = reference?['goal'];
    if (raw is Map) {
      final amount = raw['monthlyIncomeBrl'],
          rate = raw['swrPct'],
          version = raw['revision'];
      if (amount is num &&
          amount > 0 &&
          amount <= 1e9 &&
          rate is num &&
          rate >= 3 &&
          rate <= 7 &&
          version is int &&
          version > 0) {
        return FireGoal(amount.toDouble(), rate.toDouble(), version);
      }
    }
    return const FireGoal(
      FireTargetDefaults.monthlyIncomeBrl,
      FireTargetDefaults.swrPct,
      null,
    );
  }
}
