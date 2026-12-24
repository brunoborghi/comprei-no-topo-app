import 'composer_summary.dart';
import 'open_portfolio_position.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/position_reference.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Quick Composer modal supporting both Exchange Assets (`Bolsa / Padrão`) and
/// `Outros / Previdência` with mandatory annualized `YieldCurveConfig`.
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
    final portfolio = context.read<PortfolioBloc>();
    final owner = portfolio.state.ownerId;
    final authenticated = portfolio.state.isAuthenticated;
    final isMobile =
        MediaQuery.sizeOf(context).width < AppLayoutTokens.tabletMinWidth;

    final content = CntModalEscape(
      child: BlocProvider<MarketSearchBloc>(
        create: (_) => getIt<MarketSearchBloc>(),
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

class _QuickComposerSheetState extends State<QuickComposerSheet> {
  bool _isCustomMode = false;
  String? _newPositionTicker;
  AssetClass? _newPositionClass;
  late final String _originOwner;
  late final bool _originAuthenticated;
  String? _attemptId;
  bool _pending = false;
  bool _reviewing = false;
  bool _lostContext = false;
  String? _formError;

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
  CurrencyCode _currency = CurrencyCode.brl;
  YieldCurveType _curveType = YieldCurveType.ipcaPlus;
  String _customCategory = 'VGBL';
  String? _selectedCustomProductId;
  String? _newProductId;

  @override
  void initState() {
    super.initState();
    final portfolio = context.read<PortfolioBloc>();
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
    _dateCtrl = TextEditingController(text: isoDate);
    _notesCtrl = TextEditingController();
    _rateCtrl = TextEditingController();
    _institutionCtrl = TextEditingController();
    final draft = portfolio.recoverableDraft;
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
      _qtyCtrl.text = draft.quantity.toString();
      _unitPriceCtrl.text = draft.unitPrice.toString();
      _totalCtrl.text = draft.totalBrl.toString();
      _feesCtrl.text = draft.feesBrl.toString();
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
        _rateCtrl.text = draft.yieldCurve!.rateValue.toString();
      }
    }
  }

  @override
  void dispose() {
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

  static double? _number(String raw, {bool money = false}) {
    var text = raw.trim();
    if (RegExp(r'^\d{1,3}(\.\d{3})+,\d+$').hasMatch(text) ||
        (money && RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(text))) {
      text = text.replaceAll('.', '');
    }
    if (!RegExp(r'^\d+([.,]\d+)?$').hasMatch(text)) return null;
    final result = double.tryParse(text.replaceAll(',', '.'));
    return result != null && result.isFinite ? result : null;
  }

  void _cancel() {
    final bloc = context.read<PortfolioBloc>();
    if (_attemptId != null &&
        bloc.state.transactionStatus != PortfolioTransactionStatus.uncertain &&
        bloc.recoverableDraft?.attemptId == _attemptId) {
      bloc.discardDraft(_originOwner);
    }
    Navigator.of(context).pop();
  }

  void _clearAmounts() {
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
    final total = _number(_totalCtrl.text, money: true);
    return total == null ? 'A informar' : CntFormat.brl(total);
  }

  Widget _summary() {
    final usd = _currency == CurrencyCode.usd;
    final fees = _feesCtrl.text.trim().isEmpty
        ? 0.0
        : _number(_feesCtrl.text, money: true);
    String localized(String raw) {
      final value = raw.trim();
      if (_number(value) == null) return '';
      return value.contains(',') ? value : value.replaceAll('.', ',');
    }

    final price = localized(_unitPriceCtrl.text);
    return ComposerSummary(
      ticker: _tickerCtrl.text.trim().toUpperCase(),
      quantity: localized(_qtyCtrl.text),
      unitPrice: price.isEmpty ? '' : '${usd ? 'US\$' : 'R\$'} $price',
      fees: fees == null ? '' : CntFormat.brl(fees),
      date: CntFormat.dateBr(_dateCtrl.text),
      total: _totalLabel,
      sale: _txType == TransactionType.venda,
      usd: usd,
    );
  }

  Widget _layout(BuildContext context, Widget form) {
    if (_reviewing) return form;
    return LayoutBuilder(
      builder: (context, box) {
        if (!_isCustomMode &&
            box.maxWidth >= 760 &&
            MediaQuery.textScalerOf(context).scale(1) <= 1.3) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: form),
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
        }
        final showTotal =
            MediaQuery.viewInsetsOf(context).bottom > 0 && box.maxHeight >= 150;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: form),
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
    final qty = _number(_qtyCtrl.text) ?? 0;
    final price = _number(_unitPriceCtrl.text) ?? 0;
    if (_currency == CurrencyCode.usd) {
      _totalCtrl.clear();
      return;
    }
    final total = qty * price;
    _totalCtrl.text = total > 0 && total.isFinite
        ? total.toStringAsFixed(2).replaceAll('.', ',')
        : '';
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
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final portfolioState = context.watch<PortfolioBloc>().state;
    final sameAccount =
        portfolioState.ownerId == _originOwner &&
        portfolioState.isAuthenticated == _originAuthenticated;
    if (!sameAccount) _lostContext = true;
    if (_lostContext) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Conta alterada. O rascunho pertence à conta de origem.',
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fechar'),
            ),
          ],
        ),
      );
    }
    final blocked =
        portfolioState.transactionStatus ==
            PortfolioTransactionStatus.uncertain ||
        portfolioState.readFailed ||
        portfolioState.readInProgress;
    final busy =
        _pending ||
        portfolioState.transactionStatus == PortfolioTransactionStatus.pending;
    final snapshot = portfolioState.snapshot;
    final customProducts = snapshot.customProducts;
    final matchedAsset = _findMatchingAsset(snapshot.assets);

    return BlocListener<PortfolioBloc, PortfolioState>(
      listenWhen: (previous, current) =>
          _attemptId != null &&
          current.transactionAttemptId == _attemptId &&
          current.ownerId == _originOwner &&
          current.isAuthenticated == _originAuthenticated &&
          (previous.transactionStatus != current.transactionStatus ||
              previous.transactionAttemptId != current.transactionAttemptId),
      listener: (context, state) {
        if (state.transactionStatus == PortfolioTransactionStatus.confirmed) {
          setState(() => _pending = false);
          final position = state.readFailed || _newPositionTicker == null
              ? null
              : state.snapshot.assets
                    .where(
                      (asset) =>
                          asset.ticker.toUpperCase() == _newPositionTicker &&
                          asset.assetClass == _newPositionClass &&
                          asset.quantity > 0,
                    )
                    .firstOrNull;
          Navigator.of(context).pop(position);
        } else if (state.transactionStatus ==
                PortfolioTransactionStatus.rejected ||
            state.transactionStatus == PortfolioTransactionStatus.uncertain) {
          setState(() {
            _pending = false;
            _reviewing = false;
            _formError = state.transactionError;
          });
        }
      },
      child: PopScope(
        canPop: !busy,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: _layout(
            context,
            SingleChildScrollView(
              key: ValueKey(_reviewing),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _txType == TransactionType.venda
                                  ? 'Registrar venda'
                                  : 'Lançamento Rápido',
                              style: t.pageTitle,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _txType == TransactionType.venda
                                  ? 'O registro reduz a quantidade do ativo na sua carteira.'
                                  : 'Registre compras, vendas, proventos ou aportes customizados',
                              style: t.label,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        autofocus: true,
                        tooltip: 'Cancelar',
                        onPressed: busy ? null : _cancel,
                        icon: Icon(
                          LucideIcons.x,
                          size: 18,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (_reviewing)
                    _summary()
                  else
                    AbsorbPointer(
                      absorbing: busy,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CntSegmentedTabs<bool>(
                            selected: _isCustomMode,
                            items: const [
                              (id: false, label: 'Bolsa / Padrão'),
                              (id: true, label: 'Outros / Previdência'),
                            ],
                            onChanged: (isCustom) {
                              if (isCustom == _isCustomMode) return;
                              setState(() {
                                _resetProduct();
                                _isCustomMode = isCustom;
                                if (_isCustomMode) {
                                  _assetClass = AssetClass.previdenciaOutros;
                                  _txType = TransactionType.aporte;
                                } else {
                                  _assetClass = AssetClass.acoesBr;
                                  _txType =
                                      widget.initialTxType ??
                                      TransactionType.compra;
                                }
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          if (!_isCustomMode) ...[
                            _buildStandardFields(context, matchedAsset),
                          ] else ...[
                            _buildCustomProductFields(context, customProducts),
                          ],
                          const SizedBox(height: 12),
                          _ComposerFieldPair(
                            children: [
                              Expanded(
                                child: CntFieldWell(
                                  label: 'Data',
                                  child: InkWell(
                                    onTap: () async {
                                      final current =
                                          DateTime.tryParse(_dateCtrl.text) ??
                                          DateTime.now();
                                      final picked = await showDatePicker(
                                        context: context,
                                        helpText:
                                            'Selecione a data do lançamento',
                                        cancelText: 'Cancelar',
                                        confirmText: 'Confirmar',
                                        fieldLabelText: 'Data',
                                        initialDate: current,
                                        firstDate: DateTime(2000),
                                        lastDate: DateTime(2100),
                                      );
                                      if (picked != null && mounted) {
                                        final iso =
                                            '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                                        setState(() => _dateCtrl.text = iso);
                                      }
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              CntFormat.dateBr(_dateCtrl.text),
                                              style: t.tableValue,
                                            ),
                                          ),
                                          Icon(
                                            LucideIcons.calendar,
                                            size: 15,
                                            color: c.textSecondary,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: CntFieldWell(
                                  label: 'Taxas / Emolumentos',
                                  prefixText: 'R\$',
                                  child: TextField(
                                    controller: _feesCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    style: t.tableValue,
                                    decoration: CntFieldWell.innerDecoration(
                                      context,
                                      hintText: '0,00',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          CntFieldWell(
                            label: 'Observações',
                            hint: 'Opcional',
                            child: TextField(
                              controller: _notesCtrl,
                              maxLength: 280,
                              style: t.body,
                              decoration: CntFieldWell.innerDecoration(
                                context,
                                hintText: 'Corretora, tese do aporte, número da nota...',
                              ).copyWith(counterText: ''),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_formError != null || blocked) ...[
                    const SizedBox(height: 8),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        portfolioState.transactionError ??
                            _formError ??
                            'Atualize a carteira antes de registrar.',
                        style: t.body.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ],
                  if (blocked)
                    OutlinedButton(
                      onPressed: busy || portfolioState.readInProgress
                          ? null
                          : () {
                              context.read<PortfolioBloc>().add(
                                PortfolioSubscriptionRequested(
                                  ownerId: _originOwner,
                                  isAuthenticated: _originAuthenticated,
                                ),
                              );
                            },
                      child: const Text('Atualizar extrato para conferência'),
                    ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: busy || blocked
                        ? null
                        : (_txType == TransactionType.venda && !_reviewing
                              ? _reviewSale
                              : _submit),
                    icon: const Icon(LucideIcons.check, size: 16),
                    label: Text(
                      busy
                          ? 'Registrando…'
                          : _txType == TransactionType.venda
                          ? (_reviewing
                                ? 'Registrar venda no extrato'
                                : 'Revisar venda')
                          : 'Registrar Lançamento',
                    ),
                  ),
                  if (_reviewing)
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => setState(() => _reviewing = false),
                      child: const Text('Editar venda'),
                    ),
                  TextButton(
                    onPressed: busy ? null : _cancel,
                    child: const Text('Cancelar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStandardFields(
    BuildContext context,
    PortfolioAssetEntity? matchedAsset,
  ) {
    final c = context.cnt;
    final t = context.cntText;
    final typedTicker = _tickerCtrl.text.trim().toUpperCase();
    final classColor =
        CntColors.assetClassColors[_assetClass.label] ?? c.primary;
    final currencyPrefix = _currency == CurrencyCode.usd ? 'US\$' : 'R\$';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Preview Card with Real Company Logo + Reference Quote
        if (typedTicker.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.elevated.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.borderSubtle),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final identity = Row(
                  children: [
                    CntAssetLogo(
                      ticker: typedTicker,
                      accentColor: classColor,
                      size: 38,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(typedTicker, style: t.bodySemiBold),
                          Text(
                            matchedAsset?.name ??
                                (_nameCtrl.text.trim().isNotEmpty
                                    ? _nameCtrl.text.trim()
                                    : _assetClass.label),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.micro,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
                if (matchedAsset != null && !matchedAsset.canSuggestQuote) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      identity,
                      Text('Informe o preço da operação.', style: t.micro),
                    ],
                  );
                }
                if (matchedAsset == null) {
                  return identity;
                }
                final quote = Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(matchedAsset.showPricingContext ? matchedAsset.pricingLabel : 'Cotação ref.', style: t.micro),
                        Text(
                          matchedAsset.currency == CurrencyCode.usd
                              ? AppFormatters.usd(matchedAsset.currentPrice)
                              : AppFormatters.brl(matchedAsset.currentPrice),
                          style: t.tableValue.copyWith(color: c.primary),
                        ),
                      ],
                    ),

                    CntPressable(
                      borderRadius: BorderRadius.circular(8),
                      haptic: CntHapticLevel.selection,
                      onTap: () {
                        setState(() {
                          _unitPriceCtrl.text = matchedAsset.currentPrice
                              .toStringAsFixed(2);
                          _assetClass = matchedAsset.assetClass;
                          _currency = matchedAsset.currency;
                          _recalcTotal();
                        });
                      },
                      child: Container(
                        alignment: Alignment.center,
                        width: 88,
                        constraints: const BoxConstraints(minHeight: 44),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: c.primarySoft,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: c.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          'Usar',
                          semanticsLabel: 'Usar cotação de referência',
                          style: t.micro.copyWith(
                            color: c.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
                if (constraints.maxWidth < 420 ||
                    MediaQuery.textScalerOf(context).scale(14) > 18) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [identity, const SizedBox(height: 12), quote],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: identity),
                    const SizedBox(width: 8),
                    Flexible(child: quote),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],

        CntFieldWell(
          label: 'Ticker do ativo',
          hint: 'B3, EUA ou Cripto',
          child: TextField(
            controller: _tickerCtrl,
            textCapitalization: TextCapitalization.characters,
            style: t.bodySemiBold,
            decoration: CntFieldWell.innerDecoration(
              context,
              hintText: 'Ex.: ITUB4, HGLG11, NVDA',
            ),
            onChanged: (value) {
              setState(() {
                _nameCtrl.clear();
                _clearAmounts();
              });
              context.read<MarketSearchBloc>().add(
                MarketSearchQueryChanged(value),
              );
            },
          ),
        ),
        BlocBuilder<MarketSearchBloc, MarketSearchState>(
          builder: (context, searchState) {
            if (searchState.results.isEmpty) return const SizedBox.shrink();
            return Container(
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                color: c.elevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.borderSubtle),
              ),
              child: Column(
                children: [
                  for (final item in searchState.results.take(4))
                    CntPressable(
                      borderRadius: BorderRadius.circular(8),
                      haptic: CntHapticLevel.selection,
                      onTap: () {
                        setState(() {
                          final assetClass = item.assetClass.trim().isNotEmpty
                              ? AssetClass.fromContract(item.assetClass)
                              : item.currency == 'USD'
                              ? AssetClass.stocksEua
                              : AssetClass.acoesBr;
                          final currency =
                              item.currency == 'USD' ||
                                  assetClass == AssetClass.stocksEua
                              ? CurrencyCode.usd
                              : CurrencyCode.brl;
                          if (typedTicker != item.displayTicker.toUpperCase() ||
                              _currency != currency ||
                              _assetClass != assetClass) {
                            _clearAmounts();
                          }
                          _assetClass = assetClass;
                          _currency = currency;
                          _tickerCtrl.text = item.displayTicker;
                          _nameCtrl.text = item.name;
                        });
                        context.read<MarketSearchBloc>().add(
                          const MarketSearchCleared(),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            CntAssetLogo(ticker: item.displayTicker, size: 28),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.displayTicker,
                                    style: t.bodySemiBold,
                                  ),
                                  Text(
                                    '${item.name} • ${item.exchange}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.micro,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        _ComposerFieldPair(
          children: [
            Expanded(
              child: CntFieldWell(
                label: 'Tipo',
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<TransactionType>(
                    value: _txType,
                    isExpanded: true,
                    dropdownColor: c.elevated,
                    style: t.body,
                    items: TransactionType.values
                        .map(
                          (item) => DropdownMenuItem(
                            value: item,
                            child: Text(item.label),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        CntHaptics.selection();
                        setState(() {
                          if (_txType != v) _clearAmounts();
                          _txType = v;
                        });
                      }
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CntFieldWell(
                label: 'Classe',
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<AssetClass>(
                    value: _assetClass,
                    isExpanded: true,
                    dropdownColor: c.elevated,
                    style: t.body,
                    items: AssetClass.values
                        .where((cls) => cls != AssetClass.previdenciaOutros)
                        .map(
                          (cls) => DropdownMenuItem(
                            value: cls,
                            child: Text(cls.label),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        CntHaptics.selection();
                        setState(() {
                          if (_assetClass != v) _clearAmounts();
                          _assetClass = v;
                          _currency = v == AssetClass.stocksEua
                              ? CurrencyCode.usd
                              : CurrencyCode.brl;
                        });
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ComposerFieldPair(
          children: [
            Expanded(
              child: CntFieldWell(
                label: 'Quantidade',
                suffixText: 'un',
                child: TextField(
                  key: const Key('composer_quantity'),
                  controller: _qtyCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: t.tableValue,
                  decoration: CntFieldWell.innerDecoration(context),
                  onChanged: (_) => setState(_recalcTotal),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CntFieldWell(
                label: 'Preço unitário',
                prefixText: currencyPrefix,
                child: TextField(
                  key: const Key('composer_unit_price'),
                  controller: _unitPriceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: t.tableValue,
                  decoration: CntFieldWell.innerDecoration(
                    context,
                    hintText: '0,00',
                  ),
                  onChanged: (_) => _recalcTotal(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Tactile quick-quantity chips
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final qty in const [10, 25, 50, 100])
              CntPressable(
                borderRadius: BorderRadius.circular(8),
                haptic: CntHapticLevel.selection,
                onTap: () {
                  setState(() {
                    _qtyCtrl.text = '$qty';
                    _recalcTotal();
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _number(_qtyCtrl.text) == qty
                        ? c.primarySoft
                        : c.elevated.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _number(_qtyCtrl.text) == qty
                          ? c.primary.withValues(alpha: 0.45)
                          : c.borderSubtle,
                    ),
                  ),
                  child: Text(
                    '$qty un',
                    style: t.micro.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _number(_qtyCtrl.text) == qty
                          ? c.primary
                          : c.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        CntFieldWell(
          label: 'Total da operação (BRL)',
          prefixText: 'R\$',
          child: TextField(
            controller: _totalCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: t.bodySemiBold,
            decoration: CntFieldWell.innerDecoration(
              context,
              hintText: 'Ex.: 1.250,50',
            ),
          ),
        ),
        if (_currency == CurrencyCode.usd)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Informe o total em reais da nota da corretora.',
              style: t.label,
            ),
          ),
      ],
    );
  }

  Widget _buildCustomProductFields(
    BuildContext context,
    List<CustomProductEntity> products,
  ) {
    final c = context.cnt;
    final t = context.cntText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (products.isNotEmpty) ...[
          CntFieldWell(
            label: 'Produto cadastrado',
            hint: 'Ou crie um novo abaixo',
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                value: products.any((p) => p.id == _selectedCustomProductId)
                    ? _selectedCustomProductId
                    : null,
                isExpanded: true,
                dropdownColor: c.elevated,
                style: t.body,
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('+ Novo produto customizado'),
                  ),
                  for (final p in products)
                    DropdownMenuItem<String?>(
                      value: p.id,
                      child: Text(
                        '${p.code} — ${p.name}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (id) {
                  CntHaptics.selection();
                  setState(() {
                    if (_selectedCustomProductId == id) return;
                    _resetProduct();
                    _selectedCustomProductId = id;
                    if (id != null) {
                      final match = products.firstWhere((p) => p.id == id);
                      _tickerCtrl.text = match.code;
                      _nameCtrl.text = match.name;
                      _customCategory = match.category;
                      _institutionCtrl.text = match.institution;
                      _curveType = match.curveType;
                      _rateCtrl.text = match.rateValue.toString();
                    }
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        _ComposerFieldPair(
          children: [
            Expanded(
              child: CntFieldWell(
                label: 'Código',
                child: TextField(
                  readOnly: _selectedCustomProductId != null,
                  controller: _tickerCtrl,
                  textCapitalization: TextCapitalization.characters,
                  style: t.bodySemiBold,
                  decoration: CntFieldWell.innerDecoration(
                    context,
                    hintText: 'VGBL-IPCA',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CntFieldWell(
                label: 'Categoria',
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _customCategory,
                    isExpanded: true,
                    dropdownColor: c.elevated,
                    style: t.body,
                    items: const [
                      DropdownMenuItem(value: 'VGBL', child: Text('VGBL')),
                      DropdownMenuItem(value: 'PGBL', child: Text('PGBL')),
                      DropdownMenuItem(
                        value: 'Renda Fixa Customizada',
                        child: Text('Renda Fixa Custom.'),
                      ),
                      DropdownMenuItem(value: 'Fundo', child: Text('Fundo')),
                      DropdownMenuItem(value: 'Outro', child: Text('Outro')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        CntHaptics.selection();
                        setState(() => _customCategory = v);
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        CntFieldWell(
          label: 'Instituição',
          child: TextField(
            key: const Key('composer_institution'),
            controller: _institutionCtrl,
            readOnly: _selectedCustomProductId != null,
            decoration: CntFieldWell.innerDecoration(
              context,
              hintText: 'Nome da instituição',
            ),
          ),
        ),
        const SizedBox(height: 12),
        CntFieldWell(
          label: 'Nome do produto',
          child: TextField(
            readOnly: _selectedCustomProductId != null,
            controller: _nameCtrl,
            style: t.body,
            decoration: CntFieldWell.innerDecoration(
              context,
              hintText: 'Ex.: BTG Pactual Prev IPCA',
            ),
          ),
        ),
        const SizedBox(height: 12),
        _ComposerFieldPair(
          children: [
            Expanded(
              child: CntFieldWell(
                label: 'Curva anualizada *',
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<YieldCurveType>(
                    value: _curveType,
                    isExpanded: true,
                    dropdownColor: c.elevated,
                    style: t.body,
                    items: YieldCurveType.values
                        .map(
                          (ct) => DropdownMenuItem(
                            value: ct,
                            child: Text(ct.label),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        CntHaptics.selection();
                        if (_curveType != v) {
                          setState(() {
                            _curveType = v;
                            _rateCtrl.clear();
                          });
                        }
                      }
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CntFieldWell(
                label: 'Taxa *',
                suffixText: _curveType == YieldCurveType.pctCdi
                    ? '% CDI'
                    : '% a.a.',
                child: TextField(
                  controller: _rateCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: t.tableValue,
                  decoration: CntFieldWell.innerDecoration(context),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        CntFieldWell(
          label: 'Valor do aporte *',
          prefixText: 'R\$',
          child: TextField(
            controller: _totalCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: t.bodySemiBold,
            decoration: CntFieldWell.innerDecoration(
              context,
              hintText: '1.000,00',
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Tactile quick-amount chips
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final amt in const [500, 1000, 2500, 5000])
              CntPressable(
                borderRadius: BorderRadius.circular(8),
                haptic: CntHapticLevel.selection,
                onTap: () {
                  setState(() => _totalCtrl.text = amt.toStringAsFixed(2));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _totalCtrl.text.trim() == amt.toStringAsFixed(2)
                        ? c.primarySoft
                        : c.elevated.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _totalCtrl.text.trim() == amt.toStringAsFixed(2)
                          ? c.primary.withValues(alpha: 0.45)
                          : c.borderSubtle,
                    ),
                  ),
                  child: Text(
                    'R\$ ${amt >= 1000 ? '${(amt ~/ 1000)}.${(amt % 1000).toString().padLeft(3, '0')}' : '$amt'}',
                    style: t.micro.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _totalCtrl.text.trim() == amt.toStringAsFixed(2)
                          ? c.primary
                          : c.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  void _reviewSale() {
    if (!_reviewing) _submit(reviewOnly: true);
  }

  void _submit({bool reviewOnly = false}) {
    final bloc = context.read<PortfolioBloc>();
    if (_pending ||
        bloc.state.ownerId != _originOwner ||
        bloc.state.transactionStatus == PortfolioTransactionStatus.pending ||
        bloc.state.transactionStatus == PortfolioTransactionStatus.uncertain ||
        bloc.state.readFailed ||
        bloc.state.readInProgress ||
        bloc.state.isAuthenticated != _originAuthenticated) {
      return;
    }
    final ticker = _tickerCtrl.text.trim().toUpperCase();
    final qty = _number(_qtyCtrl.text) ?? 0;
    final unitPrice = _number(_unitPriceCtrl.text) ?? 0;
    final total = _number(_totalCtrl.text, money: true) ?? 0;
    final fees = _feesCtrl.text.trim().isEmpty
        ? 0.0
        : _number(_feesCtrl.text, money: true);
    final rate = _number(_rateCtrl.text) ?? double.nan;
    final trading =
        !_isCustomMode &&
        (_txType == TransactionType.venda || _txType == TransactionType.compra);
    String? error;
    if (ticker.isEmpty) {
      error = _isCustomMode
          ? 'Informe o código do produto.'
          : 'Informe o ticker do ativo.';
    } else if (trading && qty <= 0) {
      error = 'Informe uma quantidade maior que zero.';
    } else if (trading && unitPrice <= 0) {
      error = 'Informe um preço unitário maior que zero.';
    } else if (!_isCustomMode &&
        ((_qtyCtrl.text.isNotEmpty && _number(_qtyCtrl.text) == null) ||
            (_unitPriceCtrl.text.isNotEmpty &&
                _number(_unitPriceCtrl.text) == null))) {
      error = 'Confira a quantidade e o preço unitário.';
    } else if (total <= 0) {
      error = 'Informe um total maior que zero. Exemplo: 1.250,50.';
    } else if (fees == null) {
      error = 'Confira as taxas. Use zero se não houver cobrança.';
    } else if (_isCustomMode &&
        _selectedCustomProductId == null &&
        _institutionCtrl.text.trim().isEmpty) {
      error = 'Informe a instituição do produto.';
    } else if (_isCustomMode && !rate.isFinite) {
      error = 'Informe uma taxa válida para o produto.';
    }
    if (error != null) {
      CntHaptics.heavy();
      setState(() => _formError = error);
      return;
    }

    if (reviewOnly) {
      FocusScope.of(context).unfocus();
      setState(() {
        _formError = null;
        _reviewing = true;
      });
      return;
    }
    CntHaptics.medium();

    YieldCurveConfig? yieldCurve;
    String? customProductId = _selectedCustomProductId;
    CustomProductEntity? newProduct;

    if (_isCustomMode) {
      yieldCurve = YieldCurveConfig(curveType: _curveType, rateValue: rate);
      if (customProductId == null) {
        final now = DateTime.now().toUtc();
        customProductId = _newProductId ??=
            'prod_${now.microsecondsSinceEpoch}';
        newProduct = CustomProductEntity(
          id: customProductId,
          ownerId: bloc.state.ownerId,
          code: ticker,
          name: _nameCtrl.text.trim().isEmpty ? ticker : _nameCtrl.text.trim(),
          category: _customCategory,
          institution: _institutionCtrl.text.trim(),
          curveType: _curveType,
          rateValue: rate,
          notes: _notesCtrl.text.trim(),
          createdAt: now,
          updatedAt: now,
        );
      }
    }

    FocusScope.of(context).unfocus();
    final targetClass = _isCustomMode
        ? AssetClass.previdenciaOutros
        : _assetClass;
    final opensPosition =
        _isCustomMode ||
        _txType == TransactionType.compra ||
        _txType == TransactionType.aporte;
    final existed = bloc.state.snapshot.assets.any(
      (asset) =>
          asset.ticker.toUpperCase() == ticker.toUpperCase() &&
          asset.assetClass == targetClass &&
          asset.quantity > 0,
    );
    _newPositionTicker = opensPosition && !existed
        ? ticker.toUpperCase()
        : null;
    _newPositionClass = targetClass;
    final attemptId = bloc.newAttemptId();
    setState(() {
      _attemptId = attemptId;
      _pending = true;
      _formError = null;
    });
    bloc.add(
      PortfolioTransactionRecorded(
        attemptId: attemptId,
        originOwnerId: _originOwner,
        originAuthenticated: _originAuthenticated,
        newCustomProduct: newProduct,
        date: _dateCtrl.text.trim(),
        type: _isCustomMode ? TransactionType.aporte : _txType,
        ticker: ticker,
        assetName: _nameCtrl.text.trim().isEmpty
            ? ticker
            : _nameCtrl.text.trim(),
        assetClass: _isCustomMode ? AssetClass.previdenciaOutros : _assetClass,
        sector: _isCustomMode ? 'Previdência Privada' : 'Geral',
        currency: _isCustomMode ? CurrencyCode.brl : _currency,
        quantity: _isCustomMode ? 1.0 : qty,
        unitPrice: _isCustomMode ? total : unitPrice,
        totalBrl: total,
        feesBrl: fees!,
        notes: _notesCtrl.text.trim(),
        customProductId: customProductId,
        yieldCurve: yieldCurve,
      ),
    );
  }
}

/// Stack the two editorial field wells when a row would compress inputs or
/// truncate dates. Preserve the same field instances and tab order.
class _ComposerFieldPair extends StatelessWidget {
  const _ComposerFieldPair({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= 420 &&
          MediaQuery.textScalerOf(context).scale(1) <= 1.3) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final child in children)
            if (child is Expanded) child.child else const SizedBox(height: 12),
        ],
      );
    },
  );
}
