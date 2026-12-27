import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';

import '../../application/prepare_asset_order.dart';
import '../../domain/services/order_amounts.dart';

import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_calendar.dart';

import 'composer_summary.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';

import 'open_portfolio_position.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/position_reference.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'quick_composer_sheet_layout.dart';
part 'quick_composer_sheet_standard.dart';
part 'quick_composer_sheet_custom.dart';

/// Quick Composer modal supporting both Exchange Assets (`Bolsa e cripto`) and
/// `Previdência e outros` with mandatory annualized `YieldCurveConfig`.
/// Built with editorial [CntFieldWell] inputs, real [CntAssetLogo] preview card,
/// and tactile quick-quantity / quick-amount chips.
class QuickComposerSheet extends StatefulWidget {
  const QuickComposerSheet({
    super.key,
    this.initialTicker,
    this.initialAssetClass,
    this.initialTxType,
  });

  final String? initialTicker;
  final AssetClass? initialAssetClass;
  final TransactionType? initialTxType;

  static Future<void> show(
    BuildContext context, {
    String? initialTicker,
    AssetClass? initialAssetClass,
    TransactionType? initialTxType,
  }) async {
    final portfolio = context.read<PortfolioFeed>();
    final owner = portfolio.state.ownerId;
    final authenticated = portfolio.state.isAuthenticated;
    final isMobile =
        MediaQuery.sizeOf(context).width < AppLayoutTokens.tabletMinWidth;

    final content = CntModalEscape(
      child: BlocProvider<MarketSearchBloc>(
        create: (_) => ScreenFactory.marketSearchBloc(),
        child: QuickComposerSheet(
          initialTicker: initialTicker,
          initialAssetClass: initialAssetClass,
          initialTxType: initialTxType,
        ),
      ),
    );

    final PortfolioAssetEntity? position;
    if (isMobile) {
      position = await showModalBottomSheet<PortfolioAssetEntity>(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        useSafeArea: true,
        useRootNavigator: true,
        backgroundColor: context.cnt.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) =>
            CntBottomSheetContainer(minBottomPadding: 12, child: content),
      );
    } else {
      position = await showDialog<PortfolioAssetEntity>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => Dialog(
          backgroundColor: dialogContext.cnt.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: dialogContext.cnt.borderSubtle),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900, maxHeight: 780),
            child: content,
          ),
        ),
      );
    }
    if (position == null ||
        !context.mounted ||
        portfolio.isClosed ||
        portfolio.state.ownerId != owner ||
        portfolio.state.isAuthenticated != authenticated) {
      return;
    }
    await openPortfolioPosition(context, position);
  }

  @override
  State<QuickComposerSheet> createState() => _QuickComposerSheetState();
}

class _QuickComposerSheetState extends VisibleScreenState<QuickComposerSheet> {
  void _updateView(VoidCallback update) {
    if (mounted) setState(update);
  }

  @override
  void visibilityChanged() {
    context.read<MarketSearchBloc?>()?.add(
      MarketSearchVisibilityChanged(screenVisible),
    );
  }

  bool _isCustomMode = false;
  String? _newPositionTicker;
  AssetClass? _newPositionClass;
  late final String _originOwner;
  late final bool _originAuthenticated;
  String? _attemptId;
  bool _pending = false;
  PrepareAssetOrder? _review;
  bool get _reviewing => _review != null;
  bool _lostContext = false;
  String? _formError;
  bool _showErrors = false;
  late final _fields = {
    _tickerCtrl: OrderField.ticker,
    _qtyCtrl: OrderField.quantity,
    _unitPriceCtrl: OrderField.price,
    _institutionCtrl: OrderField.institution,
    _rateCtrl: OrderField.rate,
    _totalCtrl: OrderField.total,
    _feesCtrl: OrderField.fees,
  };
  late final _fieldFocus = {
    for (final field in _fields.keys) field: FocusNode(),
  };

  late final TextEditingController _tickerCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _unitPriceCtrl;
  late final TextEditingController _totalCtrl;
  late final TextEditingController _feesCtrl;
  late final TextEditingController _dateCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _rateCtrl;
  late final TextEditingController _institutionCtrl;

  TransactionType _txType = TransactionType.compra;
  AssetClass _assetClass = AssetClass.acoesBr;

  /// The person picked the class. Recognizing the ticker must not undo it.
  bool _classChosen = false;

  /// Came from the ticker, so another ticker clears it.
  bool _classFilled = false;
  CurrencyCode _currency = CurrencyCode.brl;
  YieldCurveType _curveType = YieldCurveType.ipcaPlus;
  String _customCategory = 'VGBL';
  String? _selectedCustomProductId;
  String? _newProductId;

  @override
  void initState() {
    super.initState();
    final portfolio = context.read<PortfolioFeed>();
    _originOwner = portfolio.state.ownerId;
    _originAuthenticated = portfolio.state.isAuthenticated;
    final today = DateTime.now();
    final isoDate =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    _isCustomMode = widget.initialAssetClass == AssetClass.previdenciaOutros;
    _assetClass = widget.initialAssetClass ?? AssetClass.acoesBr;
    _currency = _assetClass == AssetClass.stocksEua
        ? CurrencyCode.usd
        : CurrencyCode.brl;
    if (_isCustomMode) {
      _txType = TransactionType.aporte;
    } else if (widget.initialTxType != null) {
      _txType = widget.initialTxType!;
    }

    _tickerCtrl = TextEditingController(text: widget.initialTicker ?? '');
    _nameCtrl = TextEditingController();
    _qtyCtrl = TextEditingController();
    _unitPriceCtrl = TextEditingController();
    _totalCtrl = TextEditingController();
    _feesCtrl = TextEditingController(text: '0');
    if (widget.initialAssetClass == null) _recognizeHeld();
    _dateCtrl = TextEditingController(text: isoDate);
    _notesCtrl = TextEditingController();
    _rateCtrl = TextEditingController();
    _institutionCtrl = TextEditingController();
    final draft = context.read<PortfolioEntries>().recoverableDraft;
    if (draft != null &&
        draft.originOwnerId == _originOwner &&
        draft.originAuthenticated == _originAuthenticated &&
        widget.initialAssetClass == null &&
        widget.initialTicker == null &&
        widget.initialTxType == null) {
      _isCustomMode = draft.assetClass == AssetClass.previdenciaOutros;
      _txType = draft.type;
      _assetClass = draft.assetClass;
      _currency = draft.currency;
      _tickerCtrl.text = draft.ticker;
      _nameCtrl.text = draft.assetName;
      _qtyCtrl.text = OrderAmounts.plain(draft.quantity);
      _unitPriceCtrl.text = OrderAmounts.plain(draft.unitPrice);
      _totalCtrl.text = OrderAmounts.plain(draft.totalBrl);
      _feesCtrl.text = OrderAmounts.plain(draft.feesBrl);
      _dateCtrl.text = draft.date;
      _notesCtrl.text = draft.notes;
      _attemptId = draft.attemptId;
      _selectedCustomProductId = draft.newCustomProduct == null
          ? draft.customProductId
          : null;
      _newProductId = draft.newCustomProduct?.id;
      final product =
          draft.newCustomProduct ??
          portfolio.state.snapshot.customProducts
              .where((p) => p.id == draft.customProductId)
              .firstOrNull;
      if (product != null) {
        _customCategory = product.category;
        _institutionCtrl.text = product.institution;
      }
      if (draft.yieldCurve != null) {
        _curveType = draft.yieldCurve!.curveType;
        _rateCtrl.text = OrderAmounts.plain(draft.yieldCurve!.rateValue);
      }
    }
  }

  @override
  void dispose() {
    for (final node in _fieldFocus.values) {
      node.dispose();
    }
    _tickerCtrl.dispose();
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _unitPriceCtrl.dispose();
    _totalCtrl.dispose();
    _feesCtrl.dispose();
    _dateCtrl.dispose();
    _notesCtrl.dispose();
    _rateCtrl.dispose();
    _institutionCtrl.dispose();
    super.dispose();
  }

  PrepareAssetOrder _order({int? revision}) => PrepareAssetOrder(
    owner: _originOwner,
    authenticated: _originAuthenticated,
    revision: revision,
    date: _dateCtrl.text,
    ticker: _tickerCtrl.text,
    name: _nameCtrl.text,
    type: _txType,
    assetClass: _assetClass,
    currency: _currency,
    quantityText: _qtyCtrl.text,
    priceText: _unitPriceCtrl.text,
    totalText: _totalCtrl.text,
    feesText: _feesCtrl.text,
    notes: _notesCtrl.text,
    productId: _selectedCustomProductId,
    category: _customCategory,
    institution: _institutionCtrl.text,
    curveType: _curveType,
    rateText: _rateCtrl.text,
  );

  void _cancel() {
    final feed = context.read<PortfolioFeed>();
    final entries = context.read<PortfolioEntries>();
    if (_attemptId != null &&
        feed.state.transactionStatus != PortfolioTransactionStatus.uncertain &&
        entries.recoverableDraft?.attemptId == _attemptId) {
      entries.discardDraft(_originOwner);
    }
    Navigator.of(context).pop();
  }

  void _clearAmounts() {
    _showErrors = false;
    _qtyCtrl.clear();
    _unitPriceCtrl.clear();
    _totalCtrl.clear();
    _feesCtrl.text = '0';
    _notesCtrl.clear();
    _formError = null;
  }

  void _resetProduct() {
    _clearAmounts();
    _tickerCtrl.clear();
    _nameCtrl.clear();
    _institutionCtrl.clear();
    _rateCtrl.clear();
    _selectedCustomProductId = null;
    _newProductId = null;
    _customCategory = 'VGBL';
    _curveType = YieldCurveType.ipcaPlus;
    _currency = CurrencyCode.brl;
  }

  String get _totalLabel {
    final total = (_review ?? _order()).total;
    return total == null ? 'A informar' : CntFormat.brl(total);
  }

  Widget _summary() {
    final order = _review ?? _order();
    final usd = order.currency == CurrencyCode.usd;
    final fees = order.fees;
    String localized(String raw) {
      final value = raw.trim();
      if (OrderAmounts.number(value) == null) return '';
      return value.contains(',') ? value : value.replaceAll('.', ',');
    }

    final price = localized(order.priceText);
    return ComposerSummary(
      ticker: order.symbol,
      quantity: localized(order.quantityText),
      unitPrice: price.isEmpty ? '' : '${usd ? 'US\$' : 'R\$'} $price',
      fees: fees == null ? '' : CntFormat.brl(fees),
      date: CntFormat.dateBr(order.date),
      total: _totalLabel,
      sale: order.sale,
      usd: usd,
    );
  }

  String get _action => switch (_txType) {
    TransactionType.jcp => 'Registrar JCP',
    TransactionType.taxaCorretagem => 'Registrar taxa',
    _ => 'Registrar ${_txType.label.toLowerCase()}',
  };

  String get _symbol => _tickerCtrl.text.trim().toUpperCase();

  (AssetClass, CurrencyCode) _classOf(MarketSearchItemEntity item) {
    final assetClass = item.assetClass.trim().isNotEmpty
        ? AssetClass.fromContract(item.assetClass)
        : item.currency == 'USD'
        ? AssetClass.stocksEua
        : AssetClass.acoesBr;
    return (
      assetClass,
      item.currency == 'USD' || assetClass == AssetClass.stocksEua
          ? CurrencyCode.usd
          : CurrencyCode.brl,
    );
  }

  /// Fills class and currency from a recognized ticker. Typed amounts stay
  /// valid, so another currency only comes in while they are empty.
  void _recognize(AssetClass assetClass, CurrencyCode currency) {
    if (_classChosen || assetClass == AssetClass.previdenciaOutros) return;
    if (currency != _currency &&
        [_qtyCtrl, _unitPriceCtrl, _totalCtrl].any((c) => c.text.isNotEmpty)) {
      return;
    }
    _assetClass = assetClass;
    _currency = currency;
    _classFilled = true;
  }

  void _recognizeHeld() {
    if (_classFilled) {
      _assetClass = AssetClass.acoesBr;
      _currency = CurrencyCode.brl;
      _classFilled = false;
    }
    final held = _findMatchingAsset(
      context.read<PortfolioFeed>().state.snapshot.assets,
    );
    if (held != null) _recognize(held.assetClass, held.currency);
  }

  /// On wide dialogs the header spans the form and its summary, which keeps
  /// the close button in the corner.
  Widget _layout(
    BuildContext context, {
    required Widget header,
    required Widget Function(Widget? header) form,
  }) {
    if (_reviewing) return form(header);
    return LayoutBuilder(
      builder: (context, box) {
        if (!_isCustomMode &&
            box.maxWidth >= 760 &&
            MediaQuery.textScalerOf(context).scale(1) <= 1.3) {
          final fields = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: form(null)),
              const SizedBox(width: 20),
              SizedBox(
                width: 260,
                child: SingleChildScrollView(
                  child: ListenableBuilder(
                    listenable: Listenable.merge([
                      _qtyCtrl,
                      _tickerCtrl,
                      _dateCtrl,
                      _totalCtrl,
                      _feesCtrl,
                      _unitPriceCtrl,
                    ]),
                    builder: (_, _) => _summary(),
                  ),
                ),
              ),
            ],
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              Flexible(child: fields),
            ],
          );
        }
        final showTotal =
            MediaQuery.viewInsetsOf(context).bottom > 0 && box.maxHeight >= 150;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: form(header)),
            if (showTotal) ...[
              const Divider(),
              ValueListenableBuilder(
                valueListenable: _totalCtrl,
                builder: (_, _, _) => Text(
                  'Total bruto · $_totalLabel',
                  style: context.cntText.tableValue,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  void _recalcTotal() {
    if (_isCustomMode) return;
    _totalCtrl.text = _order().automaticTotal;
  }

  PortfolioAssetEntity? _findMatchingAsset(List<PortfolioAssetEntity> assets) {
    final typed = _tickerCtrl.text.trim().toUpperCase();
    if (typed.isEmpty) return null;
    for (final a in assets) {
      if (a.ticker.toUpperCase() == typed) return a;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => _content(context);
}
