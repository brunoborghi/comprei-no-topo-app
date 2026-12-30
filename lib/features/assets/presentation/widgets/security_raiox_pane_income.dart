part of 'security_raiox_pane.dart';

/// As movimentações do ativo, ou só os proventos recebidos.
class _Movements extends StatelessWidget {
  const _Movements(this.data) : incomeOnly = false;
  const _Movements.income(this.data) : incomeOnly = true;

  final _RaioXData data;
  final bool incomeOnly;

  static CntTone _tone(TransactionType type) => type.isIncome
      ? CntTone.positive
      : switch (type) {
          TransactionType.compra || TransactionType.aporte => CntTone.brand,
          TransactionType.venda || TransactionType.retirada => CntTone.warning,
          _ => CntTone.neutral,
        };

  @override
  Widget build(BuildContext context) {
    final asset = data.asset, t = context.cntText;
    if (data.masked) {
      return CntEmptyState(
        kind: CntEmptyKind.masked,
        title: 'Histórico oculto',
        message: incomeOnly
            ? 'Mostre os valores para ver os proventos recebidos.'
            : 'Mostre os valores para ver as movimentações.',
        onAction: () => context.read<PrivacyCubit>().setMasked(false),
      );
    }
    final transactions = incomeOnly
        ? [
            for (final tx in data.transactions)
              if (tx.type.isIncome) tx,
          ]
        : data.transactions;
    final masked =
        transactions.any((tx) => tx.notes.isNotEmpty) &&
        context.select<PrivacyCubit, bool>((c) => c.state);
    return CntSectionCard(
      embedded: true,
      title: incomeOnly
          ? 'Proventos recebidos de ${asset.ticker} (${transactions.length})'
          : 'Movimentações em ${asset.ticker} (${transactions.length})',
      child: transactions.isEmpty
          ? CntEmptyState(
              title: incomeOnly
                  ? 'Nenhum provento registrado de ${asset.ticker}'
                  : 'Nenhuma movimentação em ${asset.ticker}',
              message: incomeOnly
                  ? 'Os proventos recebidos aparecem aqui.'
                  : 'As compras, as vendas e os proventos aparecem aqui.',
            )
          : CntPagedList<PortfolioTransactionEntity>(
              items: transactions,
              filterKey: asset.ticker,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, tx, index) => CntDataRow(
                divider: index < transactions.length - 1,
                onTap: () => showTransactionDetail(context, tx),
                child: CntRecord(
                  title: Wrap(
                    spacing: CntSpace.x2,
                    runSpacing: CntSpace.x1,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      CntBadge(tx.type.label, tone: _tone(tx.type)),
                      Text(CntFormat.dateBr(tx.date), style: t.labelStrong),
                    ],
                  ),
                  subtitle: tx.notes.isEmpty || masked
                      ? null
                      : Text(
                          tx.notes,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                  trailing: CntMaskedValue(
                    CntFormat.brl(tx.totalBrl),
                    maxLines: null,
                    overflow: TextOverflow.clip,
                    style: t.bodyStrong.copyWith(
                      color: tx.type.isIncome
                          ? context.cnt.positive
                          : context.cnt.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
