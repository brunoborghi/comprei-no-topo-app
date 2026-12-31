part of 'quick_composer_sheet.dart';

/// Opção do seletor que abre um cadastro em branco.
const _newProduct = '';

/// Nome à vista das categorias gravadas.
const customCategoryLabels = {
  'Previdência Privada (VGBL)': 'Previdência privada (VGBL)',
  'Previdência Privada (PGBL)': 'Previdência privada (PGBL)',
  'Renda Fixa Customizada': 'Renda fixa',
  'Fundo de Investimento': 'Fundo de investimento',
  'Outro': 'Outro',
};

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
      onBlur: () => _check(text),
      error: _errorOf(text),
    ),
  );

  String? _errorOf(TextEditingController field) =>
      _wrong.contains(field) ? _validate(field) : null;

  /// Ao sair do campo. O que ficou vazio só é cobrado ao enviar: passar por ele
  /// ainda não é um erro.
  void _check(TextEditingController field) {
    if (!mounted || field.text.trim().isEmpty || _validate(field) == null) {
      return;
    }
    _updateView(() => _wrong.add(field));
  }

  void _revalidate(String _) {
    if (_wrong.isNotEmpty) _updateView(() {});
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
        _customCategory:
            customCategoryLabels[_customCategory] ?? _customCategory,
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
        CntTextField(
          label: 'Código',
          hint: 'VGBL-IPCA',
          readOnly: locked,
          reserveMessage: false,
          controller: _tickerCtrl,
          focusNode: _fieldFocus[_tickerCtrl],
          textInputAction: TextInputAction.next,
          inputFormatters: const [_UpperCase()],
          error: _errorOf(_tickerCtrl),
        ),
        CntSelectField<String>(
          label: 'Categoria',
          value: _customCategory,
          options: categories,
          onChanged: (category) {
            CntHaptics.selection();
            _updateView(() => _customCategory = category);
          },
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
          error: _errorOf(_institutionCtrl),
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
            label: 'Curva de juros',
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
          second: _amount(
            _rateCtrl,
            label: 'Taxa',
            kind: CntNumberKind.percent,
            suffix: _curveType == YieldCurveType.pctCdi
                ? '% do CDI'
                : '% ao ano',
            cents: false,
            onChanged: () => _revalidate(''),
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
                    amount: CntFormat.brl(amount.toDouble(), decimals: 0),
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
        OrderIssue.missingTicker => 'Informe o código do ativo.',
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
        context.settingsNow.pauseTransactions ||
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
    final invalid = [
      for (final MapEntry(key: field, value: kind) in _fields.entries)
        if (order.validate(kind) != null) field,
    ];
    final dateMissing = _dateCtrl.text.isEmpty;
    if (invalid.isNotEmpty || dateMissing) {
      _updateView(() {
        _wrong.addAll(invalid);
        _dateMissing = dateMissing;
        _formError = null;
      });
      // Na tela, a data vem antes das taxas.
      final first = dateMissing && invalid.every((f) => f == _feesCtrl)
          ? _dateFocus.traversalDescendants.firstOrNull
          : _fieldFocus[invalid.first];
      first == null ? CntHaptics.heavy() : focusInvalidField(first);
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
