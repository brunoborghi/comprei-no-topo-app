part of 'quick_composer_sheet.dart';

extension _Layout on _QuickComposerSheetState {
  Widget _content(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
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
    final customProducts = portfolioState.customProducts;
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
                            Text(switch (_txType) {
                              TransactionType.compra => 'Registrar compra',
                              TransactionType.venda => 'Registrar venda',
                              _ => 'Registrar movimentação',
                            }, style: t.pageTitle),
                            const SizedBox(height: 2),
                            Text(
                              _txType == TransactionType.venda
                                  ? 'O registro reduz a quantidade do ativo na sua carteira.'
                                  : 'Registre compras, vendas, proventos ou aportes',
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
                          CntUnderlineTabs<bool>.labels(
                            selected: _isCustomMode,
                            items: const [
                              (id: false, label: 'Bolsa e cripto'),
                              (id: true, label: 'Outros / Previdência'),
                            ],
                            onChanged: (isCustom) {
                              if (isCustom == _isCustomMode) return;
                              _updateView(() {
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
                          CntFieldPair(
                            minFieldWidth: 158,
                            first: CntFieldWell(
                              label: 'Data',
                              padding: EdgeInsets.zero,
                              child: InkWell(
                                borderRadius: CntRadius.fields,
                                onTap: () async {
                                  final current =
                                      DateTime.tryParse(_dateCtrl.text) ??
                                      DateTime.now();
                                  final picked = await showCntCalendar(
                                    context: context,
                                    helpText: 'Data da movimentação',
                                    confirmText: 'Confirmar',
                                    initialDate: current,
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                                  if (picked != null && mounted) {
                                    final iso =
                                        '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                                    _updateView(() => _dateCtrl.text = iso);
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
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
                            second: CntFieldWell(
                              label: 'Taxas',
                              prefixText: 'R\$',

                              errorText: _showErrors
                                  ? _validate(_feesCtrl)
                                  : null,
                              child: TextField(
                                controller: _feesCtrl,
                                focusNode: _fieldFocus[_feesCtrl],
                                textInputAction: TextInputAction.next,
                                onChanged: (_) {
                                  if (_showErrors) _updateView(() {});
                                },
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
                              context.read<PortfolioRefresh>().retry(
                                context.read<PortfolioFeed>().state,
                              );
                            },
                      child: const Text('Atualizar extrato para conferência'),
                    ),
                  const SizedBox(height: 18),
                  CntActionBar(
                    leading: _reviewing
                        ? TextButton(
                            onPressed: busy
                                ? null
                                : () => _updateView(() => _review = null),
                            child: const Text('Editar venda'),
                          )
                        : null,
                    secondary: CntCancelButton(
                      onPressed: busy ? null : _cancel,
                    ),
                    primary: FilledButton.icon(
                      onPressed: busy || blocked
                          ? null
                          : (_txType == TransactionType.venda && !_reviewing
                                ? _reviewSale
                                : _submit),
                      icon: Icon(
                        busy
                            ? LucideIcons.clock
                            : _txType == TransactionType.venda && !_reviewing
                            ? LucideIcons.arrowRight
                            : LucideIcons.check,
                      ),
                      label: Text(
                        busy
                            ? 'Registrando…'
                            : _txType == TransactionType.venda
                            ? (_reviewing
                                  ? 'Registrar venda no extrato'
                                  : 'Revisar venda')
                            : _txType == TransactionType.compra
                            ? 'Registrar compra'
                            : 'Registrar',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
