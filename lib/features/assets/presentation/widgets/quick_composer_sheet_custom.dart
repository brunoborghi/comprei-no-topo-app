part of 'quick_composer_sheet.dart';

/// Opção do seletor que abre um cadastro em branco.
const _newProduct = '';

/// Preço e quantidade de cripto passam de oito casas.
const _unitDecimals = 12;

extension _Custom on _QuickComposerSheetState {
  static const _categories = {
    'VGBL': 'VGBL',
    'PGBL': 'PGBL',
    'Renda Fixa Customizada': 'Renda fixa',
    'Fundo': 'Fundo',
    'Outro': 'Outro',
  };

  /// Um valor do registro. O texto do controlador continua a ser a origem: é
  /// dele que sai a conta exata. Os totais em centavos ficam com duas casas.
  Widget _amount(
    TextEditingController text, {
    Key? key,
    required String label,
    required VoidCallback onChanged,
    CntNumberKind kind = CntNumberKind.money,
    String currency = 'R\$',
    String? hint,
    String? helper,
    String? suffix,
    bool cents = true,
  }) => ListenableBuilder(
    listenable: text,
    builder: (context, _) => CntNumberField(
      key: key,
      label: label,
      kind: kind,
      currency: currency,
      decimals: cents ? null : _unitDecimals,
      hint: hint,
      helper: helper,
      suffix: suffix,
      reserveMessage: false,
      value: cents
          ? OrderAmounts.brl(text.text)
          : OrderAmounts.number(text.text),
      focusNode: _fieldFocus[text],
      textInputAction: TextInputAction.next,
      onChanged: (value) {
        text.text = value == null
            ? ''
            : OrderAmounts.plain(value)
                  .replaceFirst(RegExp(r'\.0$'), '')
                  .replaceFirst('.', ',');
        onChanged();
      },
      error: _showErrors ? _validate(text) : null,
    ),
  );

  void _revalidate(String _) {
    if (_showErrors) _updateView(() {});
  }

  Widget _buildCustomProductFields(
    BuildContext context,
    List<CustomProductEntity> products,
  ) {
    final locked = _selectedCustomProductId != null;
    // Um rascunho recuperado pode trazer a categoria de um cadastro antigo.
    final categories = {
      ..._categories,
      if (!_categories.containsKey(_customCategory))
        _customCategory: _customCategory,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        if (products.isNotEmpty)
          CntSelectField<String>(
            label: 'Produto cadastrado',
            value: products.any((p) => p.id == _selectedCustomProductId)
                ? _selectedCustomProductId
                : _newProduct,
            options: {
              _newProduct: 'Novo produto',
              for (final p in products) p.id: '${p.code} · ${p.name}',
            },
            onChanged: (choice) {
              final id = choice == _newProduct ? null : choice;
              if (_selectedCustomProductId == id) return;
              CntHaptics.selection();
              _updateView(() {
                _resetProduct();
                _selectedCustomProductId = id;
                if (id == null) return;
                final match = products.firstWhere((p) => p.id == id);
                _setTicker(match.code);
                _nameCtrl.text = match.name;
                _customCategory = match.category;
                _institutionCtrl.text = match.institution;
                _curveType = match.curveType;
                _rateCtrl.text = OrderAmounts.plain(match.rateValue);
              });
            },
          ),
        CntFieldPair(
          first: CntTextField(
            label: 'Código',
            hint: 'VGBL-IPCA',
            readOnly: locked,
            reserveMessage: false,
            controller: _tickerCtrl,
            focusNode: _fieldFocus[_tickerCtrl],
            textInputAction: TextInputAction.next,
            inputFormatters: const [_UpperCase()],
            error: _showErrors ? _validate(_tickerCtrl) : null,
          ),
          second: CntSelectField<String>(
            label: 'Categoria',
            value: _customCategory,
            options: categories,
            onChanged: (category) {
              CntHaptics.selection();
              _updateView(() => _customCategory = category);
            },
          ),
        ),
        CntTextField(
          key: const Key('composer_institution'),
          label: 'Instituição',
          hint: 'Nome da instituição',
          readOnly: locked,
          reserveMessage: false,
          controller: _institutionCtrl,
          focusNode: _fieldFocus[_institutionCtrl],
          textInputAction: TextInputAction.next,
          onChanged: _revalidate,
          error: _showErrors ? _validate(_institutionCtrl) : null,
        ),
        CntTextField(
          label: 'Nome do produto',
          hint: 'Ex.: BTG Pactual Prev IPCA',
          optional: !locked,
          readOnly: locked,
          reserveMessage: false,
          controller: _nameCtrl,
          textInputAction: TextInputAction.next,
        ),
        CntFieldPair(
          first: CntSelectField<YieldCurveType>(
            label: 'Curva anualizada',
            value: _curveType,
            options: {
              for (final type in YieldCurveType.values) type: type.label,
            },
            onChanged: (type) {
              if (_curveType == type) return;
              CntHaptics.selection();
              _updateView(() {
                _curveType = type;
                _rateCtrl.clear();
              });
            },
          ),
          second: CntTextField(
            label: 'Taxa',
            suffix: _curveType == YieldCurveType.pctCdi
                ? '% do CDI'
                : '% ao ano',
            reserveMessage: false,
            controller: _rateCtrl,
            focusNode: _fieldFocus[_rateCtrl],
            textInputAction: TextInputAction.next,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: _revalidate,
            error: _showErrors ? _validate(_rateCtrl) : null,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x2,
          children: [
            _amount(
              _totalCtrl,
              label: 'Valor do aporte',
              hint: '1.000,00',
              onChanged: () => _revalidate(''),
            ),
            ValueListenableBuilder(
              valueListenable: _totalCtrl,
              builder: (context, value, _) => CntChoiceChips<int>(
                label: 'Valores rápidos',
                options: {
                  for (final amount in const [500, 1000, 2500, 5000])
                    amount:
                        'R\$ ${CntFormat.decimal(amount.toDouble(), decimals: 0)}',
                },
                value: OrderAmounts.brl(value.text)?.round(),
                onChanged: (amount) =>
                    _updateView(() => _totalCtrl.text = '$amount,00'),
              ),
            ),
          ],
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
    final dateMissing = _dateCtrl.text.isEmpty;
    if (invalid != null || dateMissing) {
      CntHaptics.heavy();
      _updateView(() {
        _showErrors = true;
        _dateMissing = dateMissing;
        _formError = null;
      });
      if (invalid != null) focusInvalidField(_fieldFocus[invalid]!);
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

/// Códigos ficam sempre em maiúsculas.
class _UpperCase extends TextInputFormatter {
  const _UpperCase();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
