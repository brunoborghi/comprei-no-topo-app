import 'package:comprei_no_topo_app/core/config/remote_defaults/platform_defaults.dart';
import 'package:intl/intl.dart';

/// International benchmarks are quoted in points. Exchange-traded funds
/// retain the trading unit of their listing, including London pence.
final class BrazilReference {
  const BrazilReference(this.symbol, this.name, [this.unit = 'pts']);
  final String symbol;
  final String name;
  final String unit;

  static final _price = NumberFormat('#,##0.00', 'pt_BR');
  String format(double value) => unit == 'pts'
      ? '${_price.format(value)} pts'
      : '$unit ${_price.format(value)}';

  static const groups = <String, List<BrazilReference>>{
    'Mercado amplo': [
      BrazilReference('^907600-USD-STRD', 'MSCI Brazil'),
      BrazilReference('^NQBR', 'Nasdaq Brazil'),
      BrazilReference('WIBRA.FGI', 'FTSE Brazil'),
      BrazilReference('^702752-USD-STRD', 'MSCI Brazil 25/50'),
      BrazilReference('WIBRAFC.FGI', 'FTSE Brazil 30/18'),
      BrazilReference('^664213-USD-STRD', 'MSCI Brazil IMI'),
      BrazilReference('^NBSX', 'VettaFi NEOS Brazil'),
    ],
    'ADRs': [
      BrazilReference('^BR20', 'Dow Jones Titans 20'),
      BrazilReference('^BKBR', 'S&P Brazil ADR'),
      BrazilReference('^700403-USD-STRD', 'MSCI Brazil ADR'),
      BrazilReference('^BKBRT', 'S&P Brazil ADR NTR'),
    ],
    'Porte': [
      BrazilReference('^650066-USD-STRD', 'MSCI Large Cap'),
      BrazilReference('^652583-USD-STRD', 'MSCI Mid Cap'),
      BrazilReference('^655054-USD-STRD', 'MSCI Small Cap'),
      BrazilReference('^NQBRLC', 'Nasdaq Large Cap'),
      BrazilReference('^NQBRMC', 'Nasdaq Mid Cap'),
      BrazilReference('^NQBRSC', 'Nasdaq Small Cap'),
      BrazilReference('^NQBRLM', 'Nasdaq Large Mid'),
    ],
    'Setores': [
      BrazilReference('^NQBR15', 'Telecomunicações'),
      BrazilReference('^NQBR20', 'Saúde'),
      BrazilReference('^NQBR30', 'Financeiro'),
      BrazilReference('^NQBR35', 'Imobiliário'),
      BrazilReference('^NQBR40', 'Consumo cíclico'),
      BrazilReference('^NQBR45', 'Consumo básico'),
      BrazilReference('^NQBR50', 'Indústria'),
      BrazilReference('^NQBR55', 'Materiais básicos'),
      BrazilReference('^NQBR60', 'Energia'),
      BrazilReference('^NQBR65', 'Utilidade pública'),
    ],
    'Estilos': [
      BrazilReference('^664318-USD-STRD', 'MSCI IMI Value'),
      BrazilReference('^664423-USD-STRD', 'MSCI IMI Growth'),
      BrazilReference('^732639-USD-STRD', 'MSCI ESG 20/35'),
    ],
    'ETFs': [
      BrazilReference('EWZ', 'EWZ · MSCI Brazil', 'US\$'),
      BrazilReference('FLBR', 'FLBR · FTSE Brazil', 'US\$'),
      BrazilReference('EWZS', 'EWZS · Small Cap', 'US\$'),
      BrazilReference('BRF', 'BRF · Small Cap', 'US\$'),
      BrazilReference('1325.T', '1325 · Ibovespa', 'JP¥'),
      BrazilReference('IBZL.L', 'IBZL · MSCI Brazil', 'GBp'),
    ],
  };
  static final bySymbol = {
    for (final group in groups.values)
      for (final item in group) item.symbol: item,
  };
  static final sections = sectionsOf(PlatformDefaults.highlights);

  /// Os grupos, com os "Destaques" da configuração na frente. Um símbolo que o
  /// app não conhece não aparece; sem nenhum conhecido, a seção some.
  static Map<String, List<BrazilReference>> sectionsOf(
    List<String> highlights,
  ) {
    final known = [for (final symbol in highlights) ?bySymbol[symbol]];
    return {if (known.isNotEmpty) 'Destaques': known, ...groups};
  }
}
