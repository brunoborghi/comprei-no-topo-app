part of 'quick_composer_sheet.dart';

/// Formulário mais a coluna do resumo.
const _sideWidth = 260.0;
const _wideWidth = CntSize.dialogWide + _sideWidth + CntSpace.x6 * 2;

extension _Layout on _QuickComposerSheetState {
  Widget _content(BuildContext context) {
    final portfolioState = context.select((PortfolioFeed feed) {
      final state = feed.state;
      return (
        ownerId: state.ownerId,
        isAuthenticated: state.isAuthenticated,
        transactionStatus: state.transactionStatus,
        transactionError: state.transactionError,
        readFailed: state.readFailed,
        readInProgress: state.readInProgress,
        assets: state.snapshot.assets,
        customProducts: state.snapshot.customProducts,
      );
    });
    final sameAccount =
        portfolioState.ownerId == _originOwner &&
        portfolioState.isAuthenticated == _originAuthenticated;
    if (!sameAccount) _lostContext = true;
    if (_lostContext) {
      return Padding(
        padding: const EdgeInsets.all(CntSpace.x5),
        child: CntNotice(
          type: CntNoticeType.warning,
          title: 'Conta alterada',
          message: 'O rascunho pertence à conta de origem.',
          action: CntButton.ghost(
            label: 'Fechar',
            size: CntControlSize.sm,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      );
    }
    final pause = context.entryPause;
    final blocked =
        portfolioState.transactionStatus ==
            PortfolioTransactionStatus.uncertain ||
        portfolioState.readFailed ||
        portfolioState.readInProgress;
    final busy =
        _pending ||
        portfolioState.transactionStatus == PortfolioTransactionStatus.pending;
    // Ler a carteira não é falha: o aviso só diz por que é preciso esperar.
    final reading =
        portfolioState.readInProgress &&
        !portfolioState.readFailed &&
        portfolioState.transactionStatus !=
            PortfolioTransactionStatus.uncertain &&
        _formError == null;
    final matchedAsset = _findMatchingAsset(portfolioState.assets);

    return BlocListener<PortfolioFeed, PortfolioView>(
      listenWhen: (previous, current) =>
          _attemptId != null &&
          current.transactionAttemptId == _attemptId &&
          current.ownerId == _originOwner &&
          current.isAuthenticated == _originAuthenticated &&
          (previous.transactionStatus != current.transactionStatus ||
              previous.transactionAttemptId != current.transactionAttemptId),
      listener: (context, state) {
        if (state.transactionStatus == PortfolioTransactionStatus.confirmed) {
          _updateView(() => _pending = false);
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
          _updateView(() {
            _pending = false;
            _review = null;
            _formError = state.transactionError;
          });
        }
      },
      child: PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !busy) _leave();
        },
        child: _frame(
          context,
          header: _header(context, busy: busy),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x4,
            children: [
              if (pause != null)
                CntNotice(type: CntNoticeType.info, message: pause)
              else if (reading)
                const CntNotice(
                  type: CntNoticeType.info,
                  message:
                      'Atualizando a carteira. O registro libera em seguida.',
                )
              else if (_formError != null || blocked)
                CntNotice(
                  type: CntNoticeType.error,
                  message:
                      portfolioState.transactionError ??
                      _formError ??
                      'Atualize a carteira antes de registrar.',
                  action: blocked
                      ? CntButton.ghost(
                          label: 'Atualizar extrato',
                          size: CntControlSize.sm,
                          onPressed: busy || portfolioState.readInProgress
                              ? null
                              : () => context.read<PortfolioRefresh>().retry(
                                  context.read<PortfolioFeed>().state,
                                ),
                        )
                      : null,
                ),
              if (_reviewing)
                _reviewSteps()
              else
                AbsorbPointer(
                  absorbing: busy,
                  child: _form(
                    context,
                    matchedAsset: matchedAsset,
                    held: portfolioState.assets,
                    products: portfolioState.customProducts,
                  ),
                ),
            ],
          ),
          actions: _actions(busy: busy, blocked: blocked || pause != null),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, {required bool busy}) {
    final t = context.cntText;
    final sale = _txType == TransactionType.venda;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x3,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x1,
            children: [
              Semantics(
                header: true,
                namesRoute: true,
                child: Text(
                  _action,
                  style: context.cntDensity.compact
                      ? t.sectionTitle
                      : t.pageTitle,
                ),
              ),
              if (sale)
                Text(
                  _reviewing
                      ? 'Passo 2 de 2'
                      : 'Passo 1 de 2 · Reduz a quantidade na carteira',
                  style: t.caption,
                ),
            ],
          ),
        ),
        CntIconButton(
          icon: CntIcons.close,
          tooltip: 'Cancelar',
          onPressed: busy ? null : () => _leave(cancel: true),
        ),
      ],
    );
  }

  /// O resumo fica ao lado quando cabe. Sem espaço, o total fica preso acima
  /// das ações. Numa tela muito baixa, tudo rola junto.
  Widget _frame(
    BuildContext context, {
    required Widget header,
    required Widget body,
    required Widget actions,
  }) => LayoutBuilder(
    builder: (context, outer) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final wide = outer.maxWidth >= _wideWidth && scale <= 1.3 && !_reviewing;
      final width = wide ? _wideWidth : CntSize.dialogWide;
      final sheet = MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min;
      final short = outer.maxHeight < 420 * scale;
      final edge = sheet ? CntSpace.x4 : CntSpace.x6;
      final top = Padding(
        padding: EdgeInsets.fromLTRB(
          edge,
          sheet ? CntSpace.x5 : CntSpace.x4,
          CntSpace.x3,
          CntSpace.x3,
        ),
        child: header,
      );
      final foot = Padding(
        padding: EdgeInsets.fromLTRB(edge, CntSpace.x3, edge, CntSpace.x4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x3,
          children: [
            if (!wide && !_reviewing)
              ListenableBuilder(
                listenable: _totalCtrl,
                builder: (_, _) => ComposerTotal(_totalLabel),
              ),
            actions,
          ],
        ),
      );
      final fields = SingleChildScrollView(
        key: ValueKey(_reviewing),
        padding: short
            ? EdgeInsets.zero
            : EdgeInsets.fromLTRB(edge, CntSpace.x1, edge, CntSpace.x4),
        child: short
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  top,
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: edge),
                    child: body,
                  ),
                  foot,
                ],
              )
            : body,
      );
      return SizedBox(
        width: sheet ? null : width,
        // A folha mantém a altura quando o passo tem menos conteúdo.
        height: sheet ? double.infinity : null,
        child: Material(
          type: MaterialType.transparency,
          child: short
              ? fields
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    top,
                    Flexible(
                      fit: sheet ? FlexFit.tight : FlexFit.loose,
                      child: wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: fields),
                                _side(edge),
                              ],
                            )
                          : fields,
                    ),
                    // O total já traz a linha de cima.
                    if (wide || _reviewing) const CntDivider(),
                    foot,
                  ],
                ),
        ),
      );
    },
  );

  Widget _side(double edge) => SizedBox(
    width: _sideWidth + edge,
    child: SingleChildScrollView(
      padding: EdgeInsets.only(right: edge, bottom: CntSpace.x4),
      child: CntCardSurface(
        tone: CntCardTone.inset,
        child: CntSectionCard(
          embedded: true,
          title: 'Resumo',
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
    ),
  );

  Widget _reviewSteps() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CntStepHeading(
        number: 1,
        title: 'Dados',
        state: CntStepState.done,
        summary:
            '${_QuickComposerSheetState._localized(_review!.quantityText)} '
            '${_review!.symbol}',
      ),
      CntStepHeading(
        number: 2,
        title: 'Revisão',
        state: CntStepState.current,
        last: true,
        child: _summary(),
      ),
    ],
  );

  Widget _actions({required bool busy, required bool blocked}) {
    final review = _txType == TransactionType.venda && !_reviewing;
    return CntActionBar(
      busyMessage: busy ? 'Gravando o registro na carteira…' : null,
      leading: _reviewing
          ? CntButton.ghost(
              label: 'Editar venda',
              onPressed: busy ? null : () => _updateView(() => _review = null),
            )
          : null,
      secondary: CntButton.quiet(
        label: 'Cancelar',
        onPressed: busy ? null : () => _leave(cancel: true),
      ),
      primary: CntButton(
        label: review ? 'Revisar venda' : _action,
        loading: busy,
        loadingLabel: 'Registrando…',
        onPressed: blocked ? null : (review ? _reviewSale : _submit),
      ),
    );
  }

  Widget _form(
    BuildContext context, {
    required PortfolioAssetEntity? matchedAsset,
    required List<PortfolioAssetEntity> held,
    required List<CustomProductEntity> products,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x4,
    children: [
      CntUnderlineTabs<bool>.labels(
        selected: _isCustomMode,
        items: const [
          (id: false, label: 'Bolsa e cripto'),
          (id: true, label: 'Previdência e outros'),
        ],
        onChanged: (isCustom) {
          if (isCustom == _isCustomMode) return;
          _updateView(() {
            _isCustomMode = isCustom;
            _resetProduct();
            _classChosen = false;
            _classFilled = false;
            if (isCustom) {
              _assetClass = AssetClass.previdenciaOutros;
              _txType = TransactionType.aporte;
            } else {
              _assetClass = AssetClass.acoesBr;
              _txType = widget.initialTxType ?? TransactionType.compra;
            }
          });
        },
      ),
      if (_isCustomMode)
        _buildCustomProductFields(context, products)
      else
        _buildStandardFields(context, matchedAsset, held),
      Focus(
        focusNode: _dateFocus,
        includeSemantics: false,
        child: CntDateField(
          label: 'Data',
          value: DateTime.tryParse(_dateCtrl.text),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          errorText: _dateMissing ? 'Informe a data.' : null,
          onChanged: (date) => _updateView(() {
            _dateMissing = false;
            _dateCtrl.text = _isoDay(date);
          }),
          onCleared: () => _updateView(_dateCtrl.clear),
        ),
      ),
      _amount(
        _feesCtrl,
        label: 'Taxas',
        hint: '0,00',
        onChanged: () => _revalidate(''),
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntTextField(
            label: 'Observações',
            hint: 'Corretora, motivo ou número da nota',
            optional: true,
            reserveMessage: false,
            controller: _notesCtrl,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) =>
                _txType == TransactionType.venda ? _reviewSale() : _submit(),
            inputFormatters: [LengthLimitingTextInputFormatter(280)],
          ),
          if (!_isCustomMode && _txType == TransactionType.compra) _preview(),
        ],
      ),
    ],
  );

  /// Zero enquanto falta dado. Em dólar, o preço em reais só existe com o total
  /// da nota, que já é em reais: o app não supõe o câmbio.
  static double _unitPriceBrl(PrepareAssetOrder order) {
    final price = order.price ?? 0, quantity = order.quantity ?? 0;
    if (price <= 0 || quantity <= 0) return 0;
    return order.currency == CurrencyCode.brl
        ? price
        : (order.total ?? 0) / quantity;
  }

  /// O que a compra muda na carteira. Fica depois dos campos, que assim não
  /// saem do lugar quando ele aparece, e traz o próprio espaço de cima.
  Widget _preview() => ListenableBuilder(
    key: _previewKey,
    listenable: Listenable.merge([
      _tickerCtrl,
      _qtyCtrl,
      _unitPriceCtrl,
      _totalCtrl,
    ]),
    builder: (context, _) {
      final order = _order();
      return context.read<AssetInsightBuilders?>()?.purchasePreview(
            context,
            ticker: order.symbol,
            assetClass: order.assetClass,
            quantity: order.quantity ?? 0,
            priceBrl: _unitPriceBrl(order),
            price: order.price ?? 0,
            currency: order.currency,
          ) ??
          const SizedBox.shrink();
    },
  );
}

String _isoDay(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
