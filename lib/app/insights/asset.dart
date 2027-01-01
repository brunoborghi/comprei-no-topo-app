import 'package:comprei_no_topo_app/app/insights/asset_thesis.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/purchase_preview.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/purchase_preview_service.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/purchase_preview_panel.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_insights.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// As peças da Bússola no Raio-X e no registro.
const assetInsights = AssetInsightBuilders(
  thesis: _thesis,
  earningsNote: _earningsNote,
  purchasePreview: _purchasePreview,
);

Widget? _thesis(BuildContext context, {required PortfolioAssetEntity asset}) =>
    assetThesis(context, asset);

Widget? _earningsNote(
  BuildContext context, {
  required PortfolioAssetEntity asset,
}) => assetEarningsNote(context, asset);

/// Com quantidade ou preço zero, o campo ainda não foi preenchido: a peça segue
/// montada, sem mostrar nada, para guardar a máxima já lida do ativo.
Widget? _purchasePreview(
  BuildContext _, {
  required String ticker,
  required AssetClass assetClass,
  required double quantity,
  required double priceBrl,
  required double price,
  required CurrencyCode currency,
}) => PurchasePreviewService.covers(assetClass)
    ? _PurchasePreviewHost((
        ticker: ticker,
        assetClass: assetClass,
        quantity: quantity,
        priceBrl: priceBrl,
        price: price,
        currency: currency,
      ))
    : null;

/// Recalcula a cada mudança da compra ou da carteira, sem rede. A máxima de 52
/// semanas é lida uma vez por ativo, na primeira compra completa, e a leitura cai
/// ao trocar de ativo ou sair.
class _PurchasePreviewHost extends StatefulWidget {
  const _PurchasePreviewHost(this.draft);
  final PurchaseDraft draft;

  @override
  State<_PurchasePreviewHost> createState() => _PurchasePreviewHostState();
}

class _PurchasePreviewHostState extends State<_PurchasePreviewHost> {
  static const _service = PurchasePreviewService();
  final _reads = LatestMarketRead();
  PortfolioView? _view;
  PurchasePreview? _preview;
  YearHigh? _high;
  bool _asked = false, _reading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _view = context.watch<PortfolioFeed>().state;
    _update();
  }

  @override
  void didUpdateWidget(_PurchasePreviewHost old) {
    super.didUpdateWidget(old);
    if (old.draft == widget.draft) return;
    if (old.draft.ticker != widget.draft.ticker) {
      _reads.cancel();
      _high = null;
      _asked = _reading = false;
    }
    _update();
  }

  /// Sem carteira lida, o peso de antes não é conhecido.
  void _update() {
    final view = _view, summary = view?.summary;
    _preview =
        view == null ||
            summary == null ||
            view.readFailed ||
            view.status == PortfolioLoadStatus.loading
        ? null
        : _service.preview(
            view.snapshot,
            summary,
            widget.draft,
            high52w: _high,
          );
    if (_preview != null && !_asked) _readHigh(widget.draft.ticker);
  }

  Future<void> _readHigh(String ticker) async {
    _asked = true;
    if (!getIt.isRegistered<MarketQuotesRepository>()) return;
    _reading = true;
    final read = _reads.start();
    final result = await getIt<MarketQuotesRepository>().fetchAssetProfile(
      ticker,
      read: read,
    );
    if (!mounted || read.cancelled) return;
    final profile = result.dataOrNull;
    final high = profile?.fiftyTwoWeekHigh;
    setState(() {
      _reading = false;
      if (profile != null && high != null && _same(profile.ticker, ticker)) {
        _high = (price: high, currency: profile.currency);
      }
      _update();
    });
  }

  static bool _same(String a, String b) {
    String key(String ticker) =>
        ticker.trim().toUpperCase().replaceFirst(RegExp(r'\.SA$'), '');
    return key(a) == key(b);
  }

  @override
  void dispose() {
    _reads.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => switch (_preview) {
    null => const SizedBox.shrink(),
    final preview => Padding(
      padding: const EdgeInsets.only(top: CntSpace.x4),
      child: PurchasePreviewPanel(preview, loadingHigh: _reading),
    ),
  };
}
