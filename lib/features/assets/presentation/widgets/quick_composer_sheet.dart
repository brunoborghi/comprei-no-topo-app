import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_combobox.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/position_reference.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_insights.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/prepare_asset_order.dart';
import '../../domain/services/order_amounts.dart';
import 'composer_summary.dart';
import 'open_portfolio_position.dart';

part 'quick_composer_sheet_layout.dart';
part 'quick_composer_sheet_standard.dart';
part 'quick_composer_sheet_custom.dart';

/// Acima disso o formulário rola dentro do diálogo.
const _dialogMaxHeight = 780.0;

/// Registro de compra, venda, provento ou aporte, em bolsa e cripto ou em
/// previdência e outros produtos sem código.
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
    bool useRootNavigator = true,
  }) async {
    final portfolio = context.read<PortfolioFeed>();
    final owner = portfolio.state.ownerId;
    final authenticated = portfolio.state.isAuthenticated;
    final content = BlocProvider<MarketSearchBloc>(
      create: (_) => ScreenFactory.marketSearchBloc(),
      child: QuickComposerSheet(
        initialTicker: initialTicker,
        initialAssetClass: initialAssetClass,
        initialTxType: initialTxType,
      ),
    );

    final position = MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min
        ? await showCntAdaptivePanel<PortfolioAssetEntity>(
            context: context,
            useRootNavigator: useRootNavigator,
            closeLabel: 'Cancelar',
            builder: (context) => DecoratedBox(
              decoration: CntElevation.floating.decoration(
                context.cnt,
                CntRadius.sheets,
              ),
              child: CntBottomSheetContainer(
                minBottomPadding: CntSpace.x1,
                child: content,
              ),
            ),
          )
        : await showCntDialog<PortfolioAssetEntity>(
            context: context,
            useRootNavigator: useRootNavigator,
            builder: (_) => Dialog(
              insetPadding: const EdgeInsets.all(CntSpace.x6),
              constraints: const BoxConstraints(maxHeight: _dialogMaxHeight),
              child: CntGround(CntGroundTone.surface, child: content),
            ),
          );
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
  /// Toda mudança também libera os campos que deixaram de ter erro.
  void _updateView(VoidCallback update) {
    if (!mounted) return;
    setState(() {
      update();
      _wrong.removeWhere((field) => _validate(field) == null);
    });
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

  /// Campos com o erro à vista. Entram ao sair do campo e ao enviar, e saem
  /// quando o valor passa a valer.
  final _wrong = <TextEditingController>{};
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

  /// Envolve o campo de data, que não recebe um nó de fora.
  final _dateFocus = FocusNode(canRequestFocus: false, skipTraversal: true);

  /// O teclado pode trocar a estrutura da folha. Com a chave, o painel da compra
  /// muda de lugar sem perder o que já leu.
  final _previewKey = GlobalKey();

  /// Ativo escolhido na busca, trazido de outra tela ou aceito como digitado.
  bool _chosen = false;
  MarketSearchItemEntity? _found;
  String _seenTicker = '';
  bool _dateMissing = false;
  bool _asking = false;
  late Object _initial;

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
    _dateCtrl = TextEditingController(text: _isoDay(DateTime.now()));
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
    _chosen = _symbol.isNotEmpty;
    _seenTicker = _tickerCtrl.text;
    _tickerCtrl.addListener(_onTicker);
    _initial = _entered;
  }

  @override
  void dispose() {
    for (final node in _fieldFocus.values) {
      node.dispose();
    }
    _dateFocus.dispose();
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
    cdiReferencePct: context.settingsNow.cdiFallbackPct,
    ipcaReferencePct: context.settingsNow.ipcaFallbackPct,
  );

  /// Tudo o que a pessoa pode ter mudado.
  Object get _entered => (
    [for (final field in _fields.keys) field.text].join('\u0000'),
    _nameCtrl.text,
    _notesCtrl.text,
    _dateCtrl.text,
    _txType,
    _assetClass,
    _isCustomMode,
    _selectedCustomProductId,
    _curveType,
    _customCategory,
  );

  /// Fechar por qualquer caminho pergunta antes de descartar o preenchido.
  Future<void> _leave({bool cancel = false}) async {
    if (_asking) return;
    final feed = context.read<PortfolioFeed>();
    final entries = context.read<PortfolioEntries>();
    var discard = cancel;
    if (_entered != _initial) {
      _asking = true;
      final answer = await showCntDialog<bool>(
        context: context,
        useRootNavigator: false,
        builder: (_) => const CntActionDialog(
          title: 'Descartar alterações?',
          icon: CntIcons.warning,
          destructive: true,
          content: Text('O que você preencheu não será salvo.'),
          action: 'Descartar',
          cancelLabel: 'Continuar editando',
        ),
      );
      _asking = false;
      if (answer != true ||
          !mounted ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      discard = true;
    }
    if (discard &&
        _attemptId != null &&
        feed.state.transactionStatus != PortfolioTransactionStatus.uncertain &&
        entries.recoverableDraft?.attemptId == _attemptId) {
      entries.discardDraft(_originOwner);
    }
    if (mounted) Navigator.of(context).pop();
  }

  /// Só a digitação chega aqui: quem preenche o código por outro caminho passa
  /// por [_setTicker].
  void _onTicker() {
    if (_tickerCtrl.text == _seenTicker) return;
    _seenTicker = _tickerCtrl.text;
    if (_isCustomMode) {
      _revalidate('');
      return;
    }
    _updateView(() {
      _found = null;
      _nameCtrl.clear();
      _clearAmounts();
      _classChosen = false;
      _recognizeHeld();
    });
  }

  void _setTicker(String ticker) {
    _seenTicker = ticker;
    _tickerCtrl.text = ticker;
  }

  void _choose(MarketSearchItemEntity item) {
    final (assetClass, currency) = _classOf(item);
    _updateView(() {
      _clearAmounts();
      _setTicker(item.displayTicker);
      _nameCtrl.text = item.name;
      _assetClass = assetClass;
      _currency = currency;
      _classChosen = false;
      _classFilled = true;
      _found = item;
      _chosen = true;
    });
    context.read<MarketSearchBloc>().add(const MarketSearchCleared());
    _fieldFocus[_qtyCtrl]!.requestFocus();
  }

  void _changeAsset() {
    _updateView(() {
      _clearAmounts();
      _setTicker('');
      _nameCtrl.clear();
      _found = null;
      _chosen = false;
      _classChosen = false;
      _recognizeHeld();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fieldFocus[_tickerCtrl]!.requestFocus();
    });
  }

  void _clearAmounts() {
    _wrong.clear();
    _qtyCtrl.clear();
    _unitPriceCtrl.clear();
    _totalCtrl.clear();
    _feesCtrl.text = '0';
    _notesCtrl.clear();
    _formError = null;
  }

  void _resetProduct() {
    _clearAmounts();
    _setTicker('');
    _found = null;
    _chosen = false;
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

  /// Com ponto de milhar e todas as casas que a pessoa informou.
  static String _localized(String raw) {
    final value = OrderAmounts.number(raw);
    if (value == null) return '';
    final parts = OrderAmounts.plain(value).split('.');
    final whole = parts.first.replaceAllMapped(
      RegExp(r'\d(?=(\d{3})+$)'),
      (match) => '${match[0]}.',
    );
    return parts.last == '0' || parts.length == 1
        ? whole
        : '$whole,${parts.last}';
  }

  Widget _summary() {
    final order = _review ?? _order();
    final usd = order.currency == CurrencyCode.usd;
    final fees = order.fees;
    final price = _localized(order.priceText);
    return ComposerSummary(
      rows: {
        order.custom ? 'Produto' : 'Ativo': order.symbol,
        'Data': order.date.isEmpty ? '' : CntFormat.dateBr(order.date),
        if (!order.custom) ...{
          'Quantidade': _localized(order.quantityText),
          'Preço por unidade': price.isEmpty
              ? ''
              : '${(usd ? CntCurrency.usd : CntCurrency.brl).symbol}\u00A0$price',
        },
        'Taxas': fees == null ? '' : CntFormat.brl(fees),
      },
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
