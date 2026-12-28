part of 'quick_composer_sheet.dart';

/// Compra e venda ficam à vista. O resto do que se registra abre um seletor.
enum _Movement {
  buy('Compra'),
  sell('Venda'),
  other('Outros');

  const _Movement(this.label);
  final String label;
}

extension _Standard on _QuickComposerSheetState {
  static const _otherTypes = [
    TransactionType.dividendo,
    TransactionType.rendimento,
    TransactionType.jcp,
    TransactionType.aporte,
    TransactionType.retirada,
    TransactionType.taxaCorretagem,
    TransactionType.desdobramento,
    TransactionType.grupamento,
    TransactionType.bonificacao,
  ];

  void _setType(TransactionType type) {
    if (_txType == type) return;
    CntHaptics.selection();
    _updateView(() {
      _clearAmounts();
      _txType = type;
    });
  }

  Widget _buildStandardFields(
    BuildContext context,
    PortfolioAssetEntity? matchedAsset,
    List<PortfolioAssetEntity> held,
  ) {
    final usd = _currency == CurrencyCode.usd;
    final movement = switch (_txType) {
      TransactionType.compra => _Movement.buy,
      TransactionType.venda => _Movement.sell,
      _ => _Movement.other,
    };
    final quote = matchedAsset != null
        ? (matchedAsset.canSuggestQuote ? matchedAsset.currentPrice : null)
        : _found?.price;
    void useQuote() => _updateView(() {
      _unitPriceCtrl.text = OrderAmounts.plain(quote!);
      if (matchedAsset != null) {
        _assetClass = matchedAsset.assetClass;
        _currency = matchedAsset.currency;
      }
      _recalcTotal();
    });
    final assetClass = CntSelectField<AssetClass>(
      label: 'Classe',
      value: _assetClass,
      options: {
        for (final option in AssetClass.values)
          if (option != AssetClass.previdenciaOutros) option: option.label,
      },
      onChanged: (option) {
        CntHaptics.selection();
        _updateView(() {
          if (_assetClass != option) _clearAmounts();
          _classChosen = true;
          _classFilled = false;
          _assetClass = option;
          _currency = option == AssetClass.stocksEua
              ? CurrencyCode.usd
              : CurrencyCode.brl;
        });
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        CntSegmentedTabs<_Movement>(
          expand: true,
          items: [for (final m in _Movement.values) (id: m, label: m.label)],
          selected: movement,
          onChanged: (next) => _setType(switch (next) {
            _Movement.buy => TransactionType.compra,
            _Movement.sell => TransactionType.venda,
            _Movement.other =>
              _otherTypes.contains(_txType) ? _txType : _otherTypes.first,
          }),
        ),
        if (_chosen)
          _ChosenAsset(
            ticker: _symbol,
            name:
                matchedAsset?.name ??
                (_nameCtrl.text.trim().isEmpty
                    ? _assetClass.label
                    : _nameCtrl.text.trim()),
            brandCode: matchedAsset?.brandCode ?? '',
            accentColor: context.cnt.assetClassColor(_assetClass.label),
            price: matchedAsset?.currentPrice ?? _found?.price,
            changePct: matchedAsset?.dailyChangePct ?? _found?.changePct,
            usd: usd,
            note: matchedAsset != null && matchedAsset.showPricingContext
                ? matchedAsset.pricingLabel
                : null,
            onChange: _changeAsset,
          )
        else
          _search(context, held),
        if (movement == _Movement.other)
          CntFieldPair(
            minFieldWidth: 150,
            first: CntSelectField<TransactionType>(
              label: 'Tipo',
              value: _txType,
              options: {for (final type in _otherTypes) type: type.label},
              onChanged: _setType,
            ),
            second: assetClass,
          )
        else
          assetClass,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x2,
          children: [
            CntFieldPair(
              minFieldWidth: 150,
              first: CntTextField(
                key: const Key('composer_quantity'),
                label: 'Quantidade',
                suffix: 'un',
                reserveMessage: false,
                controller: _qtyCtrl,
                focusNode: _fieldFocus[_qtyCtrl],
                textInputAction: TextInputAction.next,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => _updateView(_recalcTotal),
                error: _showErrors ? _validate(_qtyCtrl) : null,
              ),
              second: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CntTextField(
                    key: const Key('composer_unit_price'),
                    label: 'Preço unitário',
                    prefix: usd ? 'US\$' : 'R\$',
                    hint: '0,00',
                    helper: matchedAsset != null && quote == null
                        ? 'Informe o preço da operação.'
                        : null,
                    reserveMessage: false,
                    controller: _unitPriceCtrl,
                    focusNode: _fieldFocus[_unitPriceCtrl],
                    textInputAction: TextInputAction.next,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (text) {
                      _recalcTotal();
                      _revalidate(text);
                    },
                    error: _showErrors ? _validate(_unitPriceCtrl) : null,
                  ),
                  if (quote != null && quote > 0)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: CntButton.ghost(
                        label: 'Usar preço atual',
                        size: CntControlSize.sm,
                        onPressed: useQuote,
                      ),
                    ),
                ],
              ),
            ),
            CntChoiceChips<int>(
              label: 'Quantidades rápidas',
              options: const {
                10: '10 un',
                25: '25 un',
                50: '50 un',
                100: '100 un',
              },
              value: switch (OrderAmounts.number(_qtyCtrl.text)) {
                final amount? when amount == amount.roundToDouble() =>
                  amount.round(),
                _ => null,
              },
              onChanged: (quantity) => _updateView(() {
                _qtyCtrl.text = '$quantity';
                _recalcTotal();
              }),
            ),
          ],
        ),
        CntTextField(
          label: 'Total da operação (BRL)',
          prefix: 'R\$',
          hint: 'Ex.: 1.250,50',
          helper: usd ? 'Informe o total em reais da nota da corretora.' : null,
          reserveMessage: false,
          controller: _totalCtrl,
          focusNode: _fieldFocus[_totalCtrl],
          textInputAction: TextInputAction.next,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: _revalidate,
          error: _showErrors ? _validate(_totalCtrl) : null,
        ),
      ],
    );
  }

  Widget _search(BuildContext context, List<PortfolioAssetEntity> held) =>
      BlocConsumer<MarketSearchBloc, MarketSearchState>(
        listener: (context, search) {
          final match = search.results
              .where((item) => item.displayTicker.toUpperCase() == _symbol)
              .firstOrNull;
          if (match == null) return;
          final (assetClass, currency) = _classOf(match);
          _updateView(() {
            // Quem já está na carteira fica com a classe que tem lá.
            if (!_classFilled) _recognize(assetClass, currency);
            if (_nameCtrl.text.isEmpty) _nameCtrl.text = match.name;
          });
        },
        builder: (context, search) {
          final query = _symbol;
          final mine = query.isEmpty
              ? const <PortfolioAssetEntity>[]
              : held
                    .where(
                      (asset) =>
                          asset.assetClass != AssetClass.previdenciaOutros &&
                          asset.ticker.toUpperCase().startsWith(query),
                    )
                    .take(3)
                    .toList();
          final current = search.query.toUpperCase() == query;
          final market = !current
              ? const <MarketSearchItemEntity>[]
              : search.results
                    .where(
                      (item) => !mine.any(
                        (asset) =>
                            asset.ticker.toUpperCase() ==
                            item.displayTicker.toUpperCase(),
                      ),
                    )
                    .take(6)
                    .toList();
          Widget? quote(double? price, double? change, {required bool usd}) =>
              price == null || price <= 0
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    CntAmount(
                      price,
                      size: CntAmountSize.body,
                      currency: usd ? CntCurrency.usd : CntCurrency.brl,
                      masked: false,
                    ),
                    if (change != null) CntDelta(change),
                  ],
                );
          return CntCombobox<Object>(
            label: 'Ativo',
            hint: 'Ex.: ITUB4, HGLG11, NVDA',
            helper: 'Código da B3, dos EUA ou cripto.',
            error: _showErrors ? _validate(_tickerCtrl) : null,
            controller: _tickerCtrl,
            focusNode: _fieldFocus[_tickerCtrl],
            status: mine.isNotEmpty || market.isNotEmpty || query.isEmpty
                ? CntSuggestionStatus.ready
                : current && search.status == MarketSearchStatus.failure
                ? CntSuggestionStatus.failed
                : current && search.status == MarketSearchStatus.ready
                ? CntSuggestionStatus.ready
                : CntSuggestionStatus.loading,
            suggestions: [
              for (final asset in mine)
                CntSuggestion(
                  value: asset,
                  title: asset.ticker,
                  subtitle: '${asset.name} · Na carteira',
                  brandCode: asset.brandCode,
                  accentColor: context.cnt.assetClassColor(
                    asset.assetClass.label,
                  ),
                  trailing: quote(
                    asset.canSuggestQuote ? asset.currentPrice : null,
                    asset.dailyChangePct,
                    usd: asset.currency == CurrencyCode.usd,
                  ),
                ),
              for (final item in market)
                CntSuggestion(
                  value: item,
                  title: item.displayTicker,
                  subtitle: '${item.name} · ${item.exchange}',
                  trailing: quote(
                    item.price,
                    item.changePct,
                    usd: item.currency == 'USD',
                  ),
                ),
            ],
            onSearch: (text) => context.read<MarketSearchBloc>().add(
              MarketSearchQueryChanged(text),
            ),
            onRetry: () => context.read<MarketSearchBloc>().add(
              MarketSearchQueryChanged(_tickerCtrl.text),
            ),
            emptyAction: 'Usar este código',
            onEmptyAction: (_) => _updateView(() => _chosen = true),
            onSelected: (choice) => switch (choice) {
              final MarketSearchItemEntity item => _choose(item),
              final PortfolioAssetEntity asset => _chooseHeld(asset),
              _ => null,
            },
          );
        },
      );

  void _chooseHeld(PortfolioAssetEntity asset) {
    _updateView(() {
      _clearAmounts();
      _setTicker(asset.ticker);
      _nameCtrl.text = asset.name;
      _classChosen = false;
      _recognizeHeld();
      _found = null;
      _chosen = true;
    });
    context.read<MarketSearchBloc>().add(const MarketSearchCleared());
    _fieldFocus[_qtyCtrl]!.requestFocus();
  }
}

/// O ativo do registro, com o preço de agora e a volta para a busca.
class _ChosenAsset extends StatelessWidget {
  const _ChosenAsset({
    required this.ticker,
    required this.name,
    required this.brandCode,
    required this.accentColor,
    required this.price,
    required this.changePct,
    required this.usd,
    required this.note,
    required this.onChange,
  });

  final String ticker, name, brandCode;
  final Color accentColor;
  final double? price, changePct;
  final bool usd;

  /// De quando é o preço, quando não é a cotação do dia.
  final String? note;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final price = this.price, change = changePct, note = this.note;
    return CntCardSurface(
      tone: CntCardTone.inset,
      padding: const EdgeInsets.all(CntSpace.x3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x2,
        children: [
          Row(
            spacing: CntSpace.x2,
            children: [
              Expanded(
                child: CntAssetCell(
                  ticker: ticker,
                  name: name,
                  brandCode: brandCode,
                  accentColor: accentColor,
                ),
              ),
              CntButton.ghost(
                label: 'Trocar',
                size: CntControlSize.sm,
                onPressed: onChange,
              ),
            ],
          ),
          if (price != null && price > 0)
            Wrap(
              spacing: CntSpace.x2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CntAmount(
                  price,
                  size: CntAmountSize.body,
                  currency: usd ? CntCurrency.usd : CntCurrency.brl,
                  masked: false,
                ),
                if (change != null && note == null)
                  CntDelta(change, period: 'hoje'),
                if (note != null)
                  Text(
                    note,
                    style: context.cntText.caption.copyWith(
                      color: context.cnt.textSecondary,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
