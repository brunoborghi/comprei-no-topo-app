/// Quantas cotas pagam, por mês, o preço de mais uma. [dividendYield12m] é o
/// rendimento em 12 meses, em porcento. O preço sai da conta: o rendimento já o
/// divide. Nulo sem rendimento.
int? magicNumber(double? dividendYield12m) {
  if (!_positive(dividendYield12m)) return null;
  final units = 1200 / dividendYield12m!;
  return units.isFinite ? units.ceil() : null;
}

/// Provento médio por mês de uma cota de [price]. Nulo sem preço ou rendimento.
double? monthlyIncomePerUnit(double? price, double? dividendYield12m) =>
    _positive(price) && _positive(dividendYield12m)
    ? price! * dividendYield12m! / 1200
    : null;

bool _positive(double? value) => value != null && value.isFinite && value > 0;
