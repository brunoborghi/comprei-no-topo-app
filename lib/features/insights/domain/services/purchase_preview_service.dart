import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart'
    show topPositionMinPct;
import 'package:comprei_no_topo_app/core/utils/magic_number.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/purchase_preview.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

/// A compra digitada. [price] está em [currency]; [priceBrl], em reais.
typedef PurchaseDraft = ({
  String ticker,
  AssetClass assetClass,
  double quantity,
  double priceBrl,
  double price,
  CurrencyCode currency,
});

/// A máxima de 52 semanas e a moeda dela.
typedef YearHigh = ({double price, String currency});

/// A quantos porcento da máxima de 52 semanas, ou menos, o preço ganha a marca.
const nearHighMaxPct = 5.0;

/// O que a compra digitada muda na carteira. Não lê nada nem recomenda.
final class PurchasePreviewService {
  const PurchasePreviewService();

  /// Folga do ponto flutuante nos dois limiares.
  static const _slack = 1e-9;

  /// Classes com código e cotação. As outras não têm máxima nem preço por cota
  /// que se compare.
  static bool covers(AssetClass assetClass) => switch (assetClass) {
    AssetClass.tesouro ||
    AssetClass.rendaFixa ||
    AssetClass.previdenciaOutros => false,
    _ => true,
  };

  static bool complete(PurchaseDraft draft) =>
      draft.ticker.trim().isNotEmpty &&
      _positive(draft.quantity) &&
      _positive(draft.priceBrl) &&
      _positive(draft.price);

  /// Nulo sem compra completa de ativo listado, e quando a carteira não sabe o
  /// saldo atual do próprio ativo: o peso de antes seria um falso 0%.
  PurchasePreview? preview(
    PortfolioSnapshot snapshot,
    PortfolioSummaryEntity summary,
    PurchaseDraft draft, {
    YearHigh? high52w,
  }) {
    if (!covers(draft.assetClass) || !complete(draft)) return null;
    final ticker = draft.ticker.trim().toUpperCase();
    final held = snapshot.assets
        .where(
          (asset) =>
              asset.ticker.toUpperCase() == ticker &&
              asset.assetClass == draft.assetClass &&
              asset.quantity > 0,
        )
        .firstOrNull;
    if (held != null && (held.lacksValuation || held.isCustomCurveAsset)) {
      return null;
    }
    final cost = draft.quantity * draft.priceBrl;
    final total = summary.totalBalanceBrl;
    ({double before, double after}) weight(double balance) => (
      before: total > 0 ? balance / total * 100 : 0,
      after: (balance + cost) / (total + cost) * 100,
    );
    final asset = weight(held?.balanceBrl ?? 0);
    final allocation = summary.allocations
        .where((entry) => entry.assetClass == draft.assetClass)
        .firstOrNull;
    final target = snapshot.hasOwnTargets ? allocation?.targetPct : null;
    final below = _belowHigh(draft, high52w);
    return PurchasePreview(
      ticker: ticker,
      assetWeightPct: asset,
      className: draft.assetClass.label,
      classWeightPct: allocation == null ? null : weight(allocation.balanceBrl),
      classTargetPct: _positive(target) ? target : null,
      averagePriceBrl: _average(held, draft),
      belowHighPct: below,
      magicNumberPct: _magic(held, draft.quantity),
      crossesWeightLimit:
          asset.before < topPositionMinPct - _slack &&
          asset.after >= topPositionMinPct - _slack,
      nearHigh: below != null && below <= nearHighMaxPct + _slack,
    );
  }

  static double? _belowHigh(PurchaseDraft draft, YearHigh? high) =>
      high == null ||
          !_positive(high.price) ||
          high.currency.toUpperCase() != draft.currency.code
      ? null
      : (1 - draft.price / high.price) * 100;

  /// O médio da carteira está na moeda do ativo. Fora do real, o custo em reais
  /// dividido pela quantidade é o que se compara.
  static PurchaseChange? _average(
    PortfolioAssetEntity? held,
    PurchaseDraft draft,
  ) {
    if (held == null) return (before: null, after: draft.priceBrl);
    if (held.hasPricingGap) return null;
    final before = held.currency == CurrencyCode.brl
        ? held.avgPrice
        : held.investedBrl / held.quantity;
    if (!_positive(before)) return null;
    final units = held.quantity + draft.quantity;
    return (
      before: before,
      after: (before * held.quantity + draft.priceBrl * draft.quantity) / units,
    );
  }

  /// Arredonda para baixo, como o Raio-X: 100% só quando chegou.
  static PurchaseChange? _magic(PortfolioAssetEntity? held, double bought) {
    final needed = magicNumber(held?.dy12m);
    if (held == null || needed == null) return null;
    double progress(double units) =>
        (units / needed * 100).clamp(0, 100).floorToDouble();
    return (
      before: progress(held.quantity),
      after: progress(held.quantity + bought),
    );
  }

  static bool _positive(double? value) =>
      value != null && value.isFinite && value > 0;
}
