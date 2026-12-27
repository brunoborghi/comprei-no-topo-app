part of 'quick_composer_sheet.dart';

extension _Standard on _QuickComposerSheetState {
  Widget _buildStandardFields(
    BuildContext context,
    PortfolioAssetEntity? matchedAsset,
  ) {
    final c = context.cnt;
    final t = context.cntText;
    final typedTicker = _tickerCtrl.text.trim().toUpperCase();
    final classColor = c.assetClassColor(_assetClass.label);
    final currencyPrefix = _currency == CurrencyCode.usd ? 'US\$' : 'R\$';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Preview Card with Real Company Logo + Reference Quote
        if (typedTicker.isNotEmpty) ...[
          _ComposerAssetPreview(
            typedTicker: typedTicker,
            classColor: classColor,
            matchedAsset: matchedAsset,
            fallbackName: _nameCtrl.text.trim().isNotEmpty
                ? _nameCtrl.text.trim()
                : _assetClass.label,
            onUse: (matchedAsset) {
              _updateView(() {
                _unitPriceCtrl.text = OrderAmounts.plain(
                  matchedAsset.currentPrice,
                );
                _assetClass = matchedAsset.assetClass;
                _currency = matchedAsset.currency;
                _recalcTotal();
              });
            },
          ),
          const SizedBox(height: 12),
        ],

        CntFieldWell(
          label: 'Ticker do ativo',
          hint: 'B3, EUA ou Cripto',

          errorText: _showErrors ? _validate(_tickerCtrl) : null,
          child: TextField(
            controller: _tickerCtrl,
            focusNode: _fieldFocus[_tickerCtrl],
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.characters,
            style: t.bodySemiBold,
            decoration: CntFieldWell.innerDecoration(
              context,
              hintText: 'Ex.: ITUB4, HGLG11, NVDA',
            ),
            onChanged: (value) {
              _updateView(() {
                _nameCtrl.clear();
                _clearAmounts();
                _classChosen = false;
                _recognizeHeld();
              });
              context.read<MarketSearchBloc>().add(
                MarketSearchQueryChanged(value),
              );
            },
          ),
        ),
        BlocConsumer<MarketSearchBloc, MarketSearchState>(
          listener: (context, search) {
            final match = search.results
                .where((item) => item.displayTicker.toUpperCase() == _symbol)
                .firstOrNull;
            if (match == null) return;
            final (assetClass, currency) = _classOf(match);
            _updateView(() {
              // A position already in the portfolio keeps its own class.
              if (!_classFilled) _recognize(assetClass, currency);
              if (_nameCtrl.text.isEmpty) _nameCtrl.text = match.name;
            });
          },
          builder: (context, searchState) {
            if (searchState.results.isEmpty) {
              // The first answer of a search is on its way.
              if (searchState.status != MarketSearchStatus.searching) {
                return const SizedBox.shrink();
              }
              return const Padding(
                padding: EdgeInsets.only(top: 12),
                child: CntAreaSkeleton.custom(
                  label: 'Buscando ativos',
                  child: Column(
                    spacing: 10,
                    children: [CntBone(1, 28), CntBone(.7, 28)],
                  ),
                ),
              );
            }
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
                        _updateView(() {
                          final (assetClass, currency) = _classOf(item);
                          _classChosen = false;
                          if (typedTicker != item.displayTicker.toUpperCase() ||
                              _currency != currency ||
                              _assetClass != assetClass) {
                            _clearAmounts();
                          }
                          _assetClass = assetClass;
                          _currency = currency;
                          _classFilled = true;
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
                                    style: t.micro.copyWith(
                                      color: c.textSecondary,
                                    ),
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
        CntFieldPair(
          minFieldWidth: 150,
          first: CntFieldWell(
            label: 'Tipo',
            padding: EdgeInsets.zero,
            child: CntDropdown<TransactionType>(
              value: _txType,
              items: TransactionType.values
                  .map(
                    (item) =>
                        DropdownMenuItem(value: item, child: Text(item.label)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  CntHaptics.selection();
                  _updateView(() {
                    if (_txType != v) _clearAmounts();
                    _txType = v;
                  });
                }
              },
            ),
          ),
          second: CntFieldWell(
            label: 'Classe',
            padding: EdgeInsets.zero,
            child: CntDropdown<AssetClass>(
              value: _assetClass,
              items: AssetClass.values
                  .where((cls) => cls != AssetClass.previdenciaOutros)
                  .map(
                    (cls) =>
                        DropdownMenuItem(value: cls, child: Text(cls.label)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  CntHaptics.selection();
                  _updateView(() {
                    if (_assetClass != v) _clearAmounts();
                    _classChosen = true;
                    _classFilled = false;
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
        const SizedBox(height: 12),
        CntFieldPair(
          minFieldWidth: 150,
          first: CntFieldWell(
            label: 'Quantidade',
            suffixText: 'un',

            errorText: _showErrors ? _validate(_qtyCtrl) : null,
            child: TextField(
              key: const Key('composer_quantity'),
              controller: _qtyCtrl,
              focusNode: _fieldFocus[_qtyCtrl],
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: t.tableValue,
              decoration: CntFieldWell.innerDecoration(context),
              onChanged: (_) => _updateView(_recalcTotal),
            ),
          ),
          second: CntFieldWell(
            label: 'Preço unitário',
            prefixText: currencyPrefix,

            errorText: _showErrors ? _validate(_unitPriceCtrl) : null,
            child: TextField(
              key: const Key('composer_unit_price'),
              controller: _unitPriceCtrl,
              focusNode: _fieldFocus[_unitPriceCtrl],
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: t.tableValue,
              decoration: CntFieldWell.innerDecoration(
                context,
                hintText: '0,00',
              ),
              onChanged: (_) {
                _recalcTotal();
                if (_showErrors) _updateView(() {});
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final qty in const [10, 25, 50, 100])
              CntFilterChip(
                label: '$qty un',
                selected: OrderAmounts.number(_qtyCtrl.text) == qty,
                onTap: () {
                  _updateView(() {
                    _qtyCtrl.text = '$qty';
                    _recalcTotal();
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        CntFieldWell(
          label: 'Total da operação (BRL)',
          errorText: _showErrors ? _validate(_totalCtrl) : null,
          prefixText: 'R\$',
          child: TextField(
            controller: _totalCtrl,
            focusNode: _fieldFocus[_totalCtrl],
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_showErrors) _updateView(() {});
            },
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
}

class _ComposerAssetPreview extends StatelessWidget {
  const _ComposerAssetPreview({
    required this.typedTicker,
    required this.classColor,
    required this.matchedAsset,
    required this.fallbackName,
    required this.onUse,
  });

  final String typedTicker, fallbackName;
  final Color classColor;
  final PortfolioAssetEntity? matchedAsset;
  final ValueChanged<PortfolioAssetEntity> onUse;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final matchedAsset = this.matchedAsset;
    return Container(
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
                      matchedAsset?.name ?? fallbackName,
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
                  Text(
                    matchedAsset.showPricingContext
                        ? matchedAsset.pricingLabel
                        : 'Cotação ref.',
                    style: t.micro,
                  ),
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
                onTap: () => onUse(matchedAsset),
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
    );
  }
}
