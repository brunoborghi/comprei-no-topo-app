import 'portfolio_snapshot.dart';

enum ReviewArea { position, ledger, income }

enum IssueKind {
  rdb(
    'Saldo dos RDBs a conferir',
    'A referência inicial vem do Investidor 10. Os saldos podem diferir do banco.',
    'Compare os saldos e os resgates com o extrato do banco antes de fazer ajustes.',
    ReviewArea.ledger,
  ),
  quoteDate(
    'Último preço utilizado',
    'A rentabilidade pode usar preços de dias anteriores. Isso também acontece em feriados e fins de semana.',
    'Aguarde a atualização dos fechamentos. A data mais recente pode variar por ativo.',
    null,
    automatic: true,
  ),
  withdrawal(
    'Resgate acima do saldo conhecido',
    'O saldo deste investimento pode estar incompleto.',
    'Confira no extrato se todas as aplicações e os resgates foram importados. Verifique também as datas.',
    ReviewArea.ledger,
  ),
  contract(
    'Investimentos com o mesmo código',
    'Contratos diferentes podem estar agrupados na mesma posição.',
    'Confira o vencimento e a taxa de cada aplicação e separe os contratos na origem.',
    ReviewArea.position,
  ),
  terms(
    'Faltam dados da aplicação',
    'Sem a taxa contratada, o saldo atualizado pode ficar de fora.',
    'Abra a posição e confira o indexador e a taxa. Se preferir, informe o saldo do extrato.',
    ReviewArea.position,
  ),
  maturity(
    'Aplicação vencida',
    'O vencimento chegou e ainda há saldo na carteira.',
    'Confira se houve resgate ou renovação e verifique o lançamento no extrato.',
    ReviewArea.ledger,
  ),
  conversion(
    'Conversão incompleta',
    'A troca de um ativo por outro pode parecer uma compra ou venda.',
    'Confira no extrato a saída do ativo antigo e a entrada do novo na mesma data.',
    ReviewArea.ledger,
  ),
  transaction(
    'Movimentação a confirmar',
    'Uma operação ainda precisa de conferência.',
    'Confira o lançamento antes de reenviar para evitar duplicidade.',
    ReviewArea.ledger,
  ),
  paymentReview(
    'Proventos para conferir',
    'Há pagamentos que precisam de confirmação.',
    'Compare a data e o valor líquido com o extrato da corretora. Não registre novamente um crédito já lançado.',
    ReviewArea.income,
  ),
  fx(
    'Câmbio em atualização',
    'O custo ou o valor em reais pode ficar incompleto.',
    'Aguarde a cotação de câmbio. Se a data da operação estiver errada, corrija o lançamento.',
    ReviewArea.ledger,
    automatic: true,
  ),
  price(
    'Cotação ou taxa em atualização',
    'A posição pode estar sem preço ou com um valor estimado.',
    'Aguarde a próxima atualização. Você não precisa lançar uma nova compra.',
    ReviewArea.position,
    automatic: true,
  ),
  incomeDate(
    'Proventos sem data de pagamento',
    'Conhecemos o evento, mas ainda falta a data do crédito. A data listada é a data de referência.',
    'Aguarde a confirmação da fonte. Isso não significa que o pagamento esteja atrasado.',
    ReviewArea.income,
    automatic: true,
  ),
  cdi(
    'CDI ainda não publicado',
    'O rendimento da renda fixa pode mudar quando a taxa chegar.',
    'Aguarde a publicação. Cada data aparece uma vez, mesmo que afete várias aplicações.',
    null,
    automatic: true,
  ),
  pricesHistory(
    'Preços históricos incompletos',
    'Em parte do período usamos o custo ou uma cotação com mais de uma semana.',
    'A plataforma precisa de preços históricos. Não altere o preço de compra para compensar.',
    null,
    automatic: true,
  ),
  payments(
    'Diferenças entre fontes de proventos',
    'Alguns pagamentos aparecem em uma única fonte ou com valores diferentes.',
    'Confira o extrato se desejar. Uma diferença de data pode explicar o caso. Não some as duas fontes.',
    ReviewArea.income,
    automatic: true,
  ),
  returnGap(
    'Rentabilidade incompleta',
    'Faltam dados para calcular o retorno de parte da carteira.',
    'Confira as pendências das posições e movimentações. O histórico será atualizado quando houver base para o cálculo.',
    null,
    automatic: true,
  ),
  book(
    'Conferência de proventos incompleta',
    'Ainda não foi possível verificar todos os recebimentos.',
    'Os créditos conhecidos continuam visíveis. Aguarde a próxima atualização.',
    ReviewArea.income,
    automatic: true,
  ),
  review(
    'Posição com dados incompletos',
    'Faltam informações para avaliar esta posição.',
    'Abra o ativo e confira as operações e o saldo antes de fazer ajustes.',
    ReviewArea.position,
  );

  const IssueKind(
    this.title,
    this.effect,
    this.step,
    this.area, {
    this.automatic = false,
  });
  final String title, effect, step;
  final ReviewArea? area;
  final bool automatic;
}

typedef IssueDetail = ({String label, String? ticker, String? month});

class PortfolioIssues {
  PortfolioIssues(PortfolioSnapshot data) {
    void add(IssueKind kind, String label, {String? ticker, String? month}) {
      groups.putIfAbsent(kind, () => {}).add((
        label: label,
        ticker: ticker,
        month: month,
      ));
    }

    for (final asset in data.assets) {
      if (!asset.hasPricingGap && asset.pricing?['estimatedAfter'] == null) {
        continue;
      }
      final kind = switch (asset.pricing?['reason']) {
        'missing_fx' || 'missing_cost_fx' => IssueKind.fx,
        'unmatched_withdrawal' => IssueKind.withdrawal,
        'contract_conflict' => IssueKind.contract,
        'missing_curve' => IssueKind.terms,
        'conversion_pending' => IssueKind.conversion,
        'matured' => IssueKind.maturity,
        'missing_pu' || 'missing_price' || 'missing_rate' => IssueKind.price,
        _ =>
          asset.pricing?['estimatedAfter'] != null
              ? IssueKind.price
              : IssueKind.review,
      };
      add(kind, asset.ticker, ticker: asset.ticker);
    }
    for (final tx in data.transactions) {
      if (tx.status != 'Pendente') continue;
      add(
        IssueKind.transaction,
        '${tx.ticker ?? 'Operação'} · ${_date(tx.date)}',
        month: _month(tx.date),
      );
    }
    final book = data.dividendsSummary?.incomeBook;
    final rights = book?['rights'];
    var unresolved = false;
    if (rights is List) {
      for (final r in rights.whereType<Map>()) {
        final kind = switch (r['status']) {
          'missing_payment' => IssueKind.incomeDate,
          'missing_fx' => IssueKind.fx,
          'review' => IssueKind.paymentReview,
          _ => null,
        };
        if (kind == null) continue;
        unresolved = true;
        final date = (r['paymentDate'] ?? r['recordDate'] ?? '').toString();
        final ticker = r['ticker']?.toString() ?? 'Provento';
        add(
          kind,
          '$ticker · ${r['type'] ?? 'Provento'} · ${_date(date)}',
          month: r['paymentDate'] == null ? null : _month(date),
        );
      }
    }
    if ((book?['complete'] == false && !unresolved) ||
        data.returnReport?['incomeEvidenceUnavailable'] == true) {
      add(IssueKind.book, 'Histórico de pagamentos');
    }
    final daily = data.managementReturns.daily;
    if ((daily == null || daily.months.isEmpty) &&
        data.transactions.isNotEmpty) {
      add(IssueKind.returnGap, 'Histórico diário ainda indisponível');
    }
    if (daily == null) return;
    if (daily.rdbSource == 'investidor10') {
      for (final tx in data.transactions) {
        final ticker = tx.ticker;
        if (ticker != null && (ticker == 'RDB' || ticker.startsWith('RDB-'))) {
          add(IssueKind.rdb, ticker, ticker: ticker);
        }
      }
    }
    if (daily.lastQuoteDate case final String date) {
      if (date.compareTo(daily.through) < 0 &&
          daily.months.lastOrNull?.estimates.containsKey('carried_price') ==
              true) {
        add(
          IssueKind.quoteDate,
          'Último preço em ${_date(date)} · Carteira até ${_date(daily.through)}',
        );
      }
    }
    for (final m in daily.months.reversed) {
      final month = m.month;
      final label = _date(month);
      final estimates = m.estimates;
      if (!m.available) {
        final k = m.blockers.containsKey('unpaired_conversion')
            ? IssueKind.conversion
            : m.blockers.containsKey('missing_fx')
            ? IssueKind.fx
            : IssueKind.returnGap;
        add(k, label, month: month);
      }
      if (estimates.containsKey('rdb_excess_redemption')) {
        add(IssueKind.withdrawal, 'Renda fixa · $label', month: month);
      }
      if (estimates.containsKey('ledger_cost') ||
          estimates.containsKey('price_older_than_week')) {
        add(IssueKind.pricesHistory, label, month: month);
      }
      if (m.missingCdiDates.isEmpty && estimates.containsKey('missing_cdi')) {
        add(IssueKind.cdi, label);
      }
      for (final date in m.missingCdiDates) {
        add(IssueKind.cdi, _date(date));
      }
      final p = m.paymentComparison;
      if (p != null && p.referenceOnly + p.bookOnly + p.differentAmount > 0) {
        add(
          IssueKind.payments,
          [
            label,
            if (p.referenceOnly > 0) 'Só no Investidor 10: ${p.referenceOnly}',
            if (p.bookOnly > 0) 'Só na carteira: ${p.bookOnly}',
            if (p.differentAmount > 0)
              'Valores diferentes: ${p.differentAmount}',
          ].join(' · '),
          month: month,
        );
      }
    }
  }
  final groups = <IssueKind, Set<IssueDetail>>{};
  static String _date(String date) =>
      date.isEmpty ? 'Data a confirmar' : date.split('-').reversed.join('/');
  static String? _month(String date) =>
      date.length >= 7 ? date.substring(0, 7) : null;
}
