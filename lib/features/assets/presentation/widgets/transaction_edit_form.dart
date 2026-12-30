part of 'transaction_actions.dart';

/// Correção de uma movimentação já registrada. O ativo, a classe e a moeda não
/// mudam: para isso, exclui-se e registra-se outra.
class _TransactionEditForm extends StatefulWidget {
  const _TransactionEditForm(this.tx, {required this.unsaved});
  final PortfolioTransactionEntity tx;
  final ValueNotifier<bool> unsaved;

  @override
  State<_TransactionEditForm> createState() => _TransactionEditFormState();
}

class _TransactionEditFormState extends State<_TransactionEditForm>
    with _Amending {
  late DateTime? _date = widget.tx.parsedDate;
  late TransactionType _type = widget.tx.type;
  late double? _quantity = widget.tx.quantity;
  late double? _unitPrice = widget.tx.unitPrice;
  late double? _total = widget.tx.totalBrl;
  late double? _fees = widget.tx.feesBrl;
  late final _notes = TextEditingController(text: widget.tx.notes);
  bool _showErrors = false;

  @override
  String get transactionId => widget.tx.id;

  @override
  void onConfirmed() => Navigator.of(context).pop(true);

  @override
  void initState() {
    super.initState();
    _notes.addListener(_changed);
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _changed([VoidCallback? change]) {
    setState(change ?? () {});
    widget.unsaved.value = _correction != TransactionCorrection.of(widget.tx);
  }

  /// O total acompanha a conta enquanto a pessoa não informa outro.
  void _changeTrade(VoidCallback change) => _changed(() {
    final followed = _gross != null && _gross == _total;
    change();
    if (followed && _gross != null) _total = _gross;
  });

  double? get _gross => _quantity == null || _unitPrice == null
      ? null
      : OrderAmounts.brl(
          OrderAmounts.gross(
            OrderAmounts.plain(_quantity!),
            OrderAmounts.plain(_unitPrice!),
            widget.tx.currency,
          ),
        );

  /// Nula enquanto falta a data ou o total.
  TransactionCorrection? get _correction {
    final date = _date, total = _total;
    if (date == null || total == null) return null;
    return TransactionCorrection(
      // A data que não mudou volta como veio.
      date: date == widget.tx.parsedDate
          ? widget.tx.date
          : date.toIso8601String().substring(0, 10),
      type: _type,
      quantity: _quantity,
      unitPrice: _unitPrice,
      totalBrl: total,
      feesBrl: _fees ?? 0,
      notes: _notes.text.trim(),
    );
  }

  Set<CorrectionIssue> _issues(PortfolioTransactionEntity tx) =>
      TransactionCorrection.check(
        tx,
        date: _date?.toIso8601String(),
        type: _type,
        quantity: _quantity,
        total: _total,
        fees: _fees ?? 0,
      );

  Future<void> _save(PortfolioTransactionEntity tx) async {
    if (_issues(tx).isNotEmpty) {
      setState(() => _showErrors = true);
      return;
    }
    final reviewed = context.read<PortfolioFeed>().state;
    final correction = _correction!;
    final confirmed = await showCntDialog<bool>(
      context: context,
      builder: (_) => CntActionDialog(
        title: 'Salvar a correção?',
        icon: CntIcons.edit,
        action: 'Salvar correção',
        content: _CorrectionReview(tx, correction),
      ),
    );
    if (confirmed == true && mounted) send(reviewed, correction);
  }

  @override
  Widget build(BuildContext context) => amending((
    context,
    tx, {
    required busy,
    required blocked,
    required notice,
  }) {
    if (tx == null) {
      return notice ??
          const CntNotice(
            type: CntNoticeType.warning,
            message: CntFailureCopy.transactionGone,
          );
    }
    if (context.select<PrivacyCubit, bool>((c) => c.state)) {
      return CntEmptyState(
        kind: CntEmptyKind.masked,
        title: 'Valores ocultos',
        message: 'Mostre os valores para corrigir a movimentação.',
        onAction: () => context.read<PrivacyCubit>().setMasked(false),
      );
    }
    final issues = _showErrors ? _issues(tx) : const <CorrectionIssue>{};
    final original = tx.parsedDate;
    final hasAsset = (tx.ticker ?? '').isNotEmpty;
    final changed = _correction != TransactionCorrection.of(tx);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        CntKeyValueList(
          children: [
            if (hasAsset) CntKeyValue(label: 'Ativo', value: Text(tx.ticker!)),
            CntKeyValue(label: 'Classe', value: Text(tx.assetClass.label)),
          ],
        ),
        AbsorbPointer(
          absorbing: busy,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x4,
            children: [
              CntSelectField<TransactionType>(
                label: 'Tipo',
                value: _type,
                options: {
                  for (final type in TransactionCorrection.typesFor(tx))
                    type: type.label,
                },
                onChanged: (type) => _changed(() => _type = type),
              ),
              CntDateField(
                label: 'Data',
                value: _date,
                firstDate: original != null && original.year < 2000
                    ? original
                    : DateTime(2000),
                lastDate: DateTime(2100),
                errorText: issues.contains(CorrectionIssue.date)
                    ? 'Informe a data.'
                    : null,
                onChanged: (date) => _changed(() => _date = date),
                onCleared: () => _changed(() => _date = null),
              ),
              if (hasAsset)
                CntFieldPair(
                  minFieldWidth: 150,
                  first: CntNumberField(
                    label: 'Quantidade',
                    kind: CntNumberKind.quantity,
                    decimals: 12,
                    reserveMessage: false,
                    value: _quantity,
                    error: issues.contains(CorrectionIssue.quantity)
                        ? 'Informe uma quantidade maior que zero.'
                        : null,
                    onChanged: (value) => _changeTrade(() => _quantity = value),
                  ),
                  second: CntNumberField(
                    label: 'Preço unitário',
                    decimals: 12,
                    currency: tx.currency == CurrencyCode.brl ? 'R\$' : 'US\$',
                    reserveMessage: false,
                    value: _unitPrice,
                    onChanged: (value) =>
                        _changeTrade(() => _unitPrice = value),
                  ),
                ),
              CntFieldPair(
                minFieldWidth: 150,
                first: CntNumberField(
                  label: 'Total em reais',
                  reserveMessage: false,
                  value: _total,
                  error: issues.contains(CorrectionIssue.total)
                      ? 'Informe o total em reais.'
                      : null,
                  onChanged: (value) => _changed(() => _total = value),
                ),
                second: CntNumberField(
                  label: 'Taxas',
                  hint: '0,00',
                  reserveMessage: false,
                  value: _fees,
                  onChanged: (value) => _changed(() => _fees = value),
                ),
              ),
              CntTextField(
                label: 'Observações',
                optional: true,
                reserveMessage: false,
                controller: _notes,
                inputFormatters: [
                  // Uma observação antiga e longa não é cortada.
                  LengthLimitingTextInputFormatter(
                    tx.notes.length > 280 ? tx.notes.length : 280,
                  ),
                ],
              ),
            ],
          ),
        ),
        // Junto do botão: no celular, o topo pode estar fora da tela.
        ?notice,
        CntActionBar(
          busyMessage: busy ? 'Gravando a correção na carteira…' : null,
          primary: CntButton(
            label: 'Revisar correção',
            loading: busy,
            loadingLabel: 'Salvando…',
            onPressed: changed && !blocked && !busy
                ? () => unawaited(_save(tx))
                : null,
          ),
          secondary: CntButton.quiet(
            label: 'Cancelar',
            onPressed: busy ? null : () => Navigator.of(context).maybePop(),
          ),
        ),
      ],
    );
  });
}

/// Antes e depois do que muda.
class _CorrectionReview extends StatelessWidget {
  const _CorrectionReview(this.tx, this.after);
  final PortfolioTransactionEntity tx;
  final TransactionCorrection after;

  @override
  Widget build(BuildContext context) {
    final before = TransactionCorrection.of(tx);
    String units(double? value) => value == null ? 'Vazio' : _units(value);
    String price(double? value) =>
        value == null ? 'Vazio' : _price(value, tx.currency);
    String text(String value) => value.isEmpty ? 'Vazio' : value;
    final rows = {
      'Tipo': (before.type.label, after.type.label),
      'Data': (CntFormat.dateBr(before.date), CntFormat.dateBr(after.date)),
      'Quantidade': (units(before.quantity), units(after.quantity)),
      'Preço unitário': (price(before.unitPrice), price(after.unitPrice)),
      'Total': (CntFormat.brl(before.totalBrl), CntFormat.brl(after.totalBrl)),
      'Taxas': (CntFormat.brl(before.feesBrl), CntFormat.brl(after.feesBrl)),
      'Observações': (text(before.notes), text(after.notes)),
    };
    final otherMonth =
        before.date.length >= 7 &&
        before.date.substring(0, 7) != after.date.substring(0, 7);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: CntSpace.x4,
      children: [
        if ((tx.ticker ?? '').isNotEmpty) Text(_subtitle(tx)),
        CntKeyValueList(
          children: [
            for (final MapEntry(:key, :value) in rows.entries)
              if (value.$1 != value.$2)
                CntKeyValue(
                  label: key,
                  value: Text('${value.$1} → ${value.$2}'),
                ),
          ],
        ),
        if (otherMonth)
          const CntNotice(
            type: CntNoticeType.warning,
            size: CntNoticeSize.sm,
            message: 'A movimentação muda de mês. Os resultados dos dois meses serão recalculados.',
          ),
      ],
    );
  }
}
