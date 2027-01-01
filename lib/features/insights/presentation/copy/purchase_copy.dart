import 'package:comprei_no_topo_app/features/insights/domain/entities/purchase_preview.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_number.dart';

abstract final class PurchaseCopy {
  static const title = 'Antes de comprar';
  static const subtitle = 'O que muda na carteira com esta compra';
  static const assetWeight = 'Peso do ativo';
  static const averagePrice = 'Preço médio';
  static const belowHigh = 'Distância da máxima de 52 semanas';

  static String classWeight(String? name) =>
      name == null ? 'Peso da classe' : 'Peso de $name';

  /// "8% → 11%" para o leitor de tela: "de 8% para 11%".
  static String spoken(String change) =>
      'de ${change.replaceFirst(' → ', ' para ')}';

  /// [below] é quanto o preço está abaixo da máxima. Negativo, acima dela.
  static String distance(double below) => insightPct(below) == insightPct(0)
      ? 'na máxima'
      : '${insightPct(below.abs())} ${below > 0 ? 'abaixo' : 'acima'}';

  static String target(double pct) => 'Meta de ${insightPct(pct)}';

  /// [limit] é o limite que o app acompanha.
  static String crossing(String ticker, double limit) =>
      '$ticker passa a ${insightPct(limit)} ou mais da carteira';

  /// "A 3% da máxima de 52 semanas".
  static String nearHigh(PurchasePreview preview) {
    final gap = preview.belowHighPct ?? 0;
    return gap <= 0 || insightPct(gap) == insightPct(0)
        ? 'Na máxima de 52 semanas'
        : 'A ${insightPct(gap)} da máxima de 52 semanas';
  }
}
