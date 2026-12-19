import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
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
  }) {
    final isMobile =
        MediaQuery.sizeOf(context).width < AppLayoutTokens.tabletMinWidth;

    final content = BlocProvider<MarketSearchBloc>(
      create: (_) => getIt<MarketSearchBloc>(),
      child: QuickComposerSheet(
        initialTicker: initialTicker,
        initialAssetClass: initialAssetClass,
        initialTxType: initialTxType,
      ),
    );

    if (isMobile) {
      return showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        useRootNavigator: true,
        backgroundColor: context.cnt.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => CntBottomSheetContainer(
          minBottomPadding: 12,
          child: content,
        ),
      );
    }

    return showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: context.cnt.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: context.cnt.borderSubtle),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 780),
          child: content,
        ),
      ),
    );
  }

  @override
  State<QuickComposerSheet> createState() => _QuickComposerSheetState();
}

class _QuickComposerSheetState extends State<QuickComposerSheet> {
  bool _isCustomMode = false;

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

  @override
  void initState() {
    super.initState();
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
    _qtyCtrl = TextEditingController(text: '10');
    _unitPriceCtrl = TextEditingController();
    _totalCtrl = TextEditingController();
    _feesCtrl = TextEditingController(text: '0');
    _dateCtrl = TextEditingController(text: isoDate);
    _notesCtrl = TextEditingController();
    _rateCtrl = TextEditingController(text: '6.5');
    _institutionCtrl = TextEditingController(text: 'BTG Pactual');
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

  void _recalcTotal() {
    if (_isCustomMode) return;
    final qty = double.tryParse(_qtyCtrl.text.replaceAll(',', '.')) ?? 0;
    final price = double.tryParse(_unitPriceCtrl.text.replaceAll(',', '.')) ?? 0;
    if (qty > 0 && price > 0) {
      _totalCtrl.text = (qty * price).toStringAsFixed(2);
    }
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
    final snapshot = context.select((PortfolioBloc b) => b.state.snapshot);
    final customProducts = snapshot.customProducts;
    final matchedAsset = _findMatchingAsset(snapshot.assets);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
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
                      Text('Lançamento Rápido', style: t.pageTitle),
                      const SizedBox(height: 2),
                      Text(
                        'Registre compras, vendas, proventos ou aportes customizados',
                        style: t.label,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(LucideIcons.x, size: 18, color: c.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 14),
            CntSegmentedTabs<bool>(
              selected: _isCustomMode,
              items: const [
                (id: false, label: 'Bolsa / Padrão'),
                (id: true, label: 'Outros / Previdência'),
              ],
              onChanged: (isCustom) {
                setState(() {
                  _isCustomMode = isCustom;
                  if (_isCustomMode) {
                    _assetClass = AssetClass.previdenciaOutros;
                    _txType = TransactionType.aporte;
                  } else {
                    _assetClass = AssetClass.acoesBr;
                    _txType = widget.initialTxType ?? TransactionType.compra;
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
            Row(
              children: [
                Expanded(
                  child: CntFieldWell(
                    label: 'Data',
                    child: InkWell(
                      onTap: () async {
                        final current = DateTime.tryParse(_dateCtrl.text) ??
                            DateTime.now();
                        final picked = await showDatePicker(
                          context: context,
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
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              CntFormat.dateBr(_dateCtrl.text),
                              style: t.tableValue,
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
                          const TextInputType.numberWithOptions(decimal: true),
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
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(LucideIcons.check, size: 16),
              label: const Text('Registrar Lançamento'),
            ),
          ],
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
    final classColor = CntColors.assetClassColors[_assetClass.label] ?? c.primary;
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
            child: Row(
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
                      Text(
                        typedTicker,
                        style: t.bodySemiBold,
                      ),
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
                if (matchedAsset != null && matchedAsset.currentPrice > 0) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Cotação ref.', style: t.micro),
                      Text(
                        matchedAsset.currency == CurrencyCode.usd
                            ? AppFormatters.usd(matchedAsset.currentPrice)
                            : AppFormatters.brl(matchedAsset.currentPrice),
                        style: t.tableValue.copyWith(color: c.primary),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  CntPressable(
                    borderRadius: BorderRadius.circular(8),
                    haptic: CntHapticLevel.selection,
                    onTap: () {
                      setState(() {
                        _unitPriceCtrl.text =
                            matchedAsset.currentPrice.toStringAsFixed(2);
                        _assetClass = matchedAsset.assetClass;
                        _currency = matchedAsset.currency;
                        _recalcTotal();
                      });
                    },
                    child: Container(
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
                        style: t.micro.copyWith(
                          color: c.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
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
              setState(() {});
              context
                  .read<MarketSearchBloc>()
                  .add(MarketSearchQueryChanged(value));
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
                          _tickerCtrl.text = item.displayTicker;
                          _nameCtrl.text = item.name;
                        });
                        context
                            .read<MarketSearchBloc>()
                            .add(const MarketSearchCleared());
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            CntAssetLogo(
                              ticker: item.displayTicker,
                              size: 28,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.displayTicker, style: t.bodySemiBold),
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
        Row(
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
                        setState(() => _txType = v);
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
        Row(
          children: [
            Expanded(
              child: CntFieldWell(
                label: 'Quantidade',
                suffixText: 'un',
                child: TextField(
                  controller: _qtyCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: t.tableValue,
                  decoration: CntFieldWell.innerDecoration(context),
                  onChanged: (_) => _recalcTotal(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CntFieldWell(
                label: 'Preço unitário',
                prefixText: currencyPrefix,
                child: TextField(
                  controller: _unitPriceCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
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
                    color: _qtyCtrl.text.trim() == '$qty'
                        ? c.primarySoft
                        : c.elevated.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _qtyCtrl.text.trim() == '$qty'
                          ? c.primary.withValues(alpha: 0.45)
                          : c.borderSubtle,
                    ),
                  ),
                  child: Text(
                    '$qty un',
                    style: t.micro.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _qtyCtrl.text.trim() == '$qty'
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
          label: 'Total da operação',
          prefixText: 'R\$',
          child: TextField(
            controller: _totalCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: t.bodySemiBold,
            decoration: CntFieldWell.innerDecoration(
              context,
              hintText: 'Calculado automaticamente',
            ),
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
                value: _selectedCustomProductId,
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
        Row(
          children: [
            Expanded(
              child: CntFieldWell(
                label: 'Código',
                child: TextField(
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
          label: 'Nome do produto',
          child: TextField(
            controller: _nameCtrl,
            style: t.body,
            decoration: CntFieldWell.innerDecoration(
              context,
              hintText: 'Ex.: BTG Pactual Prev IPCA',
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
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
                        setState(() => _curveType = v);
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
                suffixText:
                    _curveType == YieldCurveType.pctCdi ? '% CDI' : '% a.a.',
                child: TextField(
                  controller: _rateCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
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

  void _submit() {
    final bloc = context.read<PortfolioBloc>();
    final ticker = _tickerCtrl.text.trim().toUpperCase();
    final qty = double.tryParse(_qtyCtrl.text.replaceAll(',', '.')) ?? 0.0;
    final unitPrice =
        double.tryParse(_unitPriceCtrl.text.replaceAll(',', '.')) ?? 0.0;
    final total =
        double.tryParse(_totalCtrl.text.replaceAll(',', '.')) ?? (qty * unitPrice);
    final fees = double.tryParse(_feesCtrl.text.replaceAll(',', '.')) ?? 0.0;
    final rate = double.tryParse(_rateCtrl.text.replaceAll(',', '.')) ?? 0.0;

    if (ticker.isEmpty || total <= 0) {
      CntHaptics.heavy();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha o código/ticker e um valor total válido.'),
        ),
      );
      return;
    }

    CntHaptics.medium();

    YieldCurveConfig? yieldCurve;
    String? customProductId = _selectedCustomProductId;

    if (_isCustomMode) {
      yieldCurve = YieldCurveConfig(
        curveType: _curveType,
        rateValue: rate,
      );
      if (customProductId == null) {
        final now = DateTime.now().toUtc();
        customProductId = 'prod_${now.millisecondsSinceEpoch}';
        bloc.add(
          PortfolioCustomProductSaved(
            CustomProductEntity(
              id: customProductId,
              ownerId: bloc.state.ownerId,
              code: ticker,
              name: _nameCtrl.text.trim().isEmpty
                  ? ticker
                  : _nameCtrl.text.trim(),
              category: _customCategory,
              institution: _institutionCtrl.text.trim(),
              curveType: _curveType,
              rateValue: rate,
              notes: _notesCtrl.text.trim(),
              createdAt: now,
              updatedAt: now,
            ),
          ),
        );
      }
    }

    bloc.add(
      PortfolioTransactionRecorded(
        date: _dateCtrl.text.trim(),
        type: _isCustomMode ? TransactionType.aporte : _txType,
        ticker: ticker,
        assetName:
            _nameCtrl.text.trim().isEmpty ? ticker : _nameCtrl.text.trim(),
        assetClass: _isCustomMode ? AssetClass.previdenciaOutros : _assetClass,
        sector: _isCustomMode ? 'Previdência Privada' : 'Geral',
        currency: _isCustomMode ? CurrencyCode.brl : _currency,
        quantity: _isCustomMode ? 1.0 : qty,
        unitPrice: _isCustomMode ? total : unitPrice,
        totalBrl: total,
        feesBrl: fees,
        notes: _notesCtrl.text.trim(),
        customProductId: customProductId,
        yieldCurve: yieldCurve,
      ),
    );

    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.of(context).pop();
    messenger?.showSnackBar(
      SnackBar(
        content: Text('Lançamento registrado para $ticker!'),
      ),
    );
  }
}
