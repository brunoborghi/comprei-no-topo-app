part of 'quick_composer_sheet.dart';

extension _Custom on _QuickComposerSheetState {
  Widget _buildCustomProductFields(
    BuildContext context,
    List<CustomProductEntity> products,
  ) {
    final t = context.cntText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (products.isNotEmpty) ...[
          CntFieldWell(
            label: 'Produto cadastrado',
            hint: 'Ou crie um novo abaixo',
            padding: EdgeInsets.zero,
            child: CntDropdown<String?>(
              value: products.any((p) => p.id == _selectedCustomProductId)
                  ? _selectedCustomProductId
                  : null,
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
                _updateView(() {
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
                    _rateCtrl.text = OrderAmounts.plain(match.rateValue);
                  }
                });
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
        CntFieldPair(
          first: CntFieldWell(
            label: 'Código',
            readOnly: _selectedCustomProductId != null,
            errorText: _showErrors ? _validate(_tickerCtrl) : null,
            child: TextField(
              readOnly: _selectedCustomProductId != null,
              controller: _tickerCtrl,
              focusNode: _fieldFocus[_tickerCtrl],
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_showErrors) _updateView(() {});
              },
              textCapitalization: TextCapitalization.characters,
              style: t.bodySemiBold,
              decoration: CntFieldWell.innerDecoration(
                context,
                hintText: 'VGBL-IPCA',
              ),
            ),
          ),
          second: CntFieldWell(
            label: 'Categoria',
            padding: EdgeInsets.zero,
            child: CntDropdown<String>(
              value: _customCategory,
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
                  _updateView(() => _customCategory = v);
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        CntFieldWell(
          label: 'Instituição',
          readOnly: _selectedCustomProductId != null,
          errorText: _showErrors ? _validate(_institutionCtrl) : null,
          child: TextField(
            key: const Key('composer_institution'),
            controller: _institutionCtrl,
            focusNode: _fieldFocus[_institutionCtrl],
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_showErrors) _updateView(() {});
            },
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
          readOnly: _selectedCustomProductId != null,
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
        CntFieldPair(
          first: CntFieldWell(
            label: 'Curva anualizada *',
            padding: EdgeInsets.zero,
            child: CntDropdown<YieldCurveType>(
              value: _curveType,
              items: YieldCurveType.values
                  .map(
                    (ct) => DropdownMenuItem(value: ct, child: Text(ct.label)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  CntHaptics.selection();
                  if (_curveType != v) {
                    _updateView(() {
                      _curveType = v;
                      _rateCtrl.clear();
                    });
                  }
                }
              },
            ),
          ),
          second: CntFieldWell(
            label: 'Taxa *',
            suffixText: _curveType == YieldCurveType.pctCdi
                ? '% CDI'
                : '% a.a.',

            errorText: _showErrors ? _validate(_rateCtrl) : null,
            child: TextField(
              controller: _rateCtrl,
              focusNode: _fieldFocus[_rateCtrl],
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_showErrors) _updateView(() {});
              },
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: t.tableValue,
              decoration: CntFieldWell.innerDecoration(context),
            ),
          ),
        ),
        const SizedBox(height: 12),
        CntFieldWell(
          label: 'Valor do aporte *',
          prefixText: 'R\$',

          errorText: _showErrors ? _validate(_totalCtrl) : null,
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
              hintText: '1.000,00',
            ),
          ),
        ),
        const SizedBox(height: 8),
        ValueListenableBuilder(
          valueListenable: _totalCtrl,
          builder: (context, value, _) => Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final amt in const [500, 1000, 2500, 5000])
                CntFilterChip(
                  label:
                      'R\$ ${CntFormat.decimal(amt.toDouble(), decimals: 0)}',
                  selected: OrderAmounts.brl(value.text) == amt,
                  onTap: () {
                    _updateView(() => _totalCtrl.text = amt.toStringAsFixed(2));
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  String? _validate(TextEditingController field) =>
      switch (_order().validate(_fields[field]!)) {
        OrderIssue.missingTicker => 'Informe o ticker do ativo.',
        OrderIssue.missingProduct => 'Informe o código do produto.',
        OrderIssue.positiveQuantity => 'Informe uma quantidade maior que zero.',
        OrderIssue.positivePrice => 'Informe um preço unitário maior que zero.',
        OrderIssue.invalidQuantity => 'Confira a quantidade.',
        OrderIssue.invalidPrice => 'Confira o preço unitário.',
        OrderIssue.invalidTotal =>
          'Informe um total maior que zero. Exemplo: 1.250,50.',
        OrderIssue.invalidFees =>
          'Confira as taxas. Use zero se não houver cobrança.',
        OrderIssue.missingInstitution => 'Informe a instituição do produto.',
        OrderIssue.invalidRate => 'Informe uma taxa válida para o produto.',
        null => null,
      };

  void _reviewSale() {
    if (!_reviewing) _submit(reviewOnly: true);
  }

  void _submit({bool reviewOnly = false}) {
    final feed = context.read<PortfolioFeed>();
    if (_pending ||
        feed.state.ownerId != _originOwner ||
        feed.state.transactionStatus == PortfolioTransactionStatus.pending ||
        feed.state.transactionStatus == PortfolioTransactionStatus.uncertain ||
        feed.state.readFailed ||
        feed.state.readInProgress ||
        feed.state.isAuthenticated != _originAuthenticated) {
      return;
    }
    final revision = feed.state.snapshot.revision;
    // The previous confirmation button may still receive a second tap
    // before the editor has been rebuilt after a revision change.
    if (!reviewOnly && _txType == TransactionType.venda && _review == null) {
      return;
    }
    final order = _review ?? _order(revision: revision);
    if (order.revision != revision) {
      _updateView(() {
        _review = null;
        _formError = 'A carteira mudou. Revise a venda novamente.';
      });
      return;
    }
    final invalid = _fields.keys
        .where((field) => order.validate(_fields[field]!) != null)
        .firstOrNull;
    if (invalid != null) {
      CntHaptics.heavy();
      _updateView(() {
        _showErrors = true;
        _formError = null;
      });
      focusInvalidField(_fieldFocus[invalid]!);
      return;
    }
    FocusScope.of(context).unfocus();
    if (reviewOnly) {
      _updateView(() {
        _formError = null;
        _review = order;
      });
      return;
    }
    CntHaptics.medium();
    final entries = context.read<PortfolioEntries>();
    final draft = order.confirm(
      attemptId: entries.newAttemptId(),
      now: DateTime.now().toUtc(),
      pendingProductId: _newProductId,
    );
    _newProductId = draft.newCustomProduct?.id;
    _newPositionTicker = order.opensPosition(feed.state.snapshot.assets)
        ? draft.ticker
        : null;
    _newPositionClass = draft.assetClass;
    _updateView(() {
      _attemptId = draft.attemptId;
      _pending = true;
      _formError = null;
    });
    entries.record(draft);
  }
}
