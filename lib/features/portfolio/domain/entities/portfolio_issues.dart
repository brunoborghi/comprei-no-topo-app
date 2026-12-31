import 'package:comprei_no_topo_app/core/copy/return_reasons.dart';
import 'package:comprei_no_topo_app/core/utils/brazil_business_days.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';

import 'portfolio_snapshot.dart';

enum ReviewArea { position, ledger, income }

enum IssueKind {
  unconfirmed(
    'Confirme a última movimentação',
    'Ainda não recebemos a confirmação de que a operação foi salva.',
    'Procure a operação no extrato da carteira pela data, pelo ativo e pelo valor.',
    ReviewArea.ledger,
    secondStep: 'Se ela já aparecer, não envie de novo. Se não aparecer, atualize a carteira antes de tentar novamente.',
  ),
  rdb(
    'Confira o saldo do RDB',
    'As aplicações e os resgates vieram do arquivo importado. O saldo estimado pode diferir do extrato da instituição.',
    'Localize a aplicação no extrato do banco e anote o saldo na mesma data.',
    ReviewArea.ledger,
    secondStep: 'Compare as aplicações e os resgates com os da carteira. Verifique se falta alguma movimentação.',
  ),
  quoteDate(
    'Último preço disponível',
    'A carteira usou o fechamento anterior para calcular parte da rentabilidade.',
    'Isso pode acontecer em fins de semana e feriados. A data do fechamento varia por ativo.',
    null,
    automatic: true,
  ),
  withdrawal(
    'Resgate maior que o saldo registrado',
    'O saldo pode ser uma estimativa. Também pode faltar uma aplicação anterior ou haver um resgate em duplicidade.',
    'No extrato do banco, localize o resgate e confira a data e o valor.',
    ReviewArea.ledger,
    secondStep: 'Compare com o extrato da carteira. Os resgates aparecem como vendas e as aplicações, como compras. Limpe os filtros para ver meses anteriores.',
  ),
  contract(
    'Confira as aplicações com o mesmo código',
    'A carteira pode ter somado contratos diferentes em uma só posição.',
    'Compare a taxa e a data de vencimento de cada contrato com os dados da posição.',
    ReviewArea.position,
    secondStep: 'Se forem contratos distintos, separe os registros na origem dos dados.',
  ),
  terms(
    'Complete os dados da aplicação',
    'Sem a taxa contratada, a carteira pode deixar de incluir o saldo atualizado.',
    'Consulte o comprovante da aplicação e localize a taxa e o índice de referência.',
    ReviewArea.position,
    secondStep: 'Confira esses dados na posição ou informe o saldo que aparece no extrato.',
  ),
  maturity(
    'Confira o destino da aplicação vencida',
    'O prazo da aplicação terminou, mas ainda há saldo na carteira.',
    'Consulte o banco para saber se houve resgate ou renovação.',
    ReviewArea.ledger,
    secondStep: 'Confira se a operação aparece no extrato da carteira com a mesma data e o mesmo valor.',
  ),
  conversion(
    'Confira a troca de ativos',
    'Se faltar uma das movimentações, a troca pode aparecer como uma compra ou uma venda.',
    'Veja no extrato da corretora a data da troca e os códigos dos dois ativos.',
    ReviewArea.ledger,
    secondStep: 'Localize na carteira a saída do ativo antigo e a entrada do novo na mesma data.',
  ),
  transaction(
    'Confira a movimentação pendente',
    'A carteira ainda não confirmou a operação. Repetir o registro pode duplicar o valor.',
    'Compare a data e o valor da movimentação com o extrato da instituição.',
    ReviewArea.ledger,
    secondStep:
        'Se a movimentação já estiver registrada, não a envie novamente.',
  ),
  paymentReview(
    'Confira o pagamento de proventos',
    'A fonte não informou a data de pagamento ou faltam dados para confirmar o crédito na carteira.',
    'Localize o crédito no extrato da corretora e anote a data e o valor líquido.',
    ReviewArea.income,
    secondStep: 'Compare com o valor registrado na carteira. Se o crédito já constar, não o lance novamente.',
  ),
  planQuote(
    'Envie o extrato da previdência',
    'Sem a cota do mês, a carteira usa um valor antigo ou deixa o saldo do plano indisponível.',
    'Baixe no portal do plano o histórico de movimentações em PDF.',
    ReviewArea.position,
    secondStep: 'Abra a posição e envie o extrato. Você confere a prévia antes de gravar.',
  ),
  fx(
    'Câmbio em atualização',
    'Falta a cotação da moeda para calcular o custo ou o saldo em reais.',
    'A conversão depende do câmbio da data da operação. Só corrija a data se ela estiver diferente do extrato.',
    ReviewArea.ledger,
    automatic: true,
  ),
  price(
    'Cotações e taxas em atualização',
    'Quando falta um preço ou uma taxa, o saldo pode aparecer como estimado ou indisponível.',
    'Aguarde a atualização dos dados. Não é preciso registrar outra compra.',
    ReviewArea.position,
    automatic: true,
  ),
  incomeDate(
    'Proventos sem data de pagamento',
    'O evento já foi anunciado, mas a fonte ainda não confirmou quando o dinheiro será creditado.',
    'A data de referência identifica o evento. Ela não indica atraso no pagamento.',
    ReviewArea.income,
    automatic: true,
  ),
  cdi(
    'CDI ainda não publicado',
    'A taxa usada para atualizar parte da renda fixa ainda não está disponível.',
    'O rendimento pode mudar quando a taxa sair. Cada data aparece uma vez, mesmo que afete várias aplicações.',
    null,
    automatic: true,
  ),
  pricesHistory(
    'Preços históricos incompletos',
    'Em alguns períodos, a carteira usou o custo de compra ou uma cotação com mais de sete dias.',
    'A rentabilidade desses meses é uma estimativa. Mantenha o preço de compra que consta no comprovante.',
    null,
    automatic: true,
  ),
  payments(
    'Diferenças nos proventos',
    'Alguns créditos aparecem só na carteira ou só no arquivo importado. Em outros casos, os valores divergem.',
    'As fontes podem registrar o mesmo crédito em datas diferentes. Não some os dois valores.',
    ReviewArea.income,
    automatic: true,
  ),
  sourceDivergence(
    'Proventos diferentes na fonte',
    sourceDivergenceDry,
    'Nenhum valor da carteira mudou. O aviso sai quando os dois históricos coincidirem.',
    ReviewArea.income,
    automatic: true,
  ),
  returnGap(
    'Rentabilidade incompleta',
    'Ainda faltam dados para calcular o retorno de parte da carteira.',
    'O histórico depende dos preços e das movimentações do período. Um mês sem cálculo não significa rendimento zero.',
    null,
    automatic: true,
  ),
  book(
    'Recebimentos em atualização',
    'Ainda não foi possível conferir todos os pagamentos de proventos.',
    'Os créditos já registrados continuam disponíveis em Proventos.',
    ReviewArea.income,
    automatic: true,
  ),
  review(
    'Revise os dados da posição',
    'A carteira ainda não tem todas as informações para calcular o saldo deste ativo.',
    'Localize o ativo no extrato da instituição e confira a quantidade e o saldo.',
    ReviewArea.position,
    secondStep: 'Compare as operações da carteira com o extrato antes de corrigir alguma movimentação.',
  );

  const IssueKind(
    this.title,
    this.effect,
    this.step,
    this.area, {
    this.secondStep,
    this.automatic = false,
  });
  final String title, effect, step;
  final String? secondStep;
  final ReviewArea? area;
  final bool automatic;
}

typedef IssueDetail = ({String label, String? ticker, String? month});

class PortfolioIssues {
  /// After this many days from the ex-date, no source will publish the payment date.
  static const paymentWaitDays = 90;

  PortfolioIssues(PortfolioSnapshot data, {bool uncertain = false}) {
    void add(IssueKind kind, String label, {String? ticker, String? month}) {
      groups.putIfAbsent(kind, () => {}).add((
        label: label,
        ticker: ticker,
        month: month,
      ));
    }

    if (uncertain) {
      add(IssueKind.unconfirmed, 'Última operação');
    }
    for (final asset in data.assets) {
      if (!asset.hasPricingGap && asset.pricing?['estimatedAfter'] == null) {
        continue;
      }
      if (!asset.hasPricingGap &&
          asset.pricing?['reason'] == null &&
          _normalLag(
            asset.pricing?['estimatedAfter'],
            _latest(data.returnReport?.through, asset.pricing?['asOf']),
          )) {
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
        'missing_quote' => IssueKind.planQuote,
        null when asset.planQuoteOutdated => IssueKind.planQuote,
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
        ticker: tx.ticker,
        month: _month(tx.date),
      );
    }
    final book = data.dividendsSummary?.incomeBook;
    // The whole history when the API sends it. An empty list means none is left.
    final rights = book?.unresolved ?? book?.rights;
    final cutoff = book?.through ?? data.returnReport?.through;
    var unresolved = false;
    if (rights != null) {
      for (final r in rights) {
        final kind = switch (r.status) {
          'missing_payment' =>
            _overdue(_day(r.exDate) == null ? r.recordDate : r.exDate, cutoff)
                ? IssueKind.paymentReview
                : IssueKind.incomeDate,
          'missing_fx' => IssueKind.fx,
          'review' => IssueKind.paymentReview,
          _ => null,
        };
        if (kind == null) continue;
        unresolved = true;
        final date = [
          r.paymentDate,
          r.recordDate,
          r.exDate,
        ].firstWhere((d) => d != null && d.isNotEmpty, orElse: () => '')!;
        final ticker = r.ticker?.trim();
        final type = r.type?.trim();
        final code = ticker == null || ticker.isEmpty ? null : ticker;
        add(
          kind,
          [
            ?code,
            if (type != null && type.isNotEmpty)
              type
            else if (code == null)
              'Provento',
            _date(date),
          ].join(' · '),
          ticker: code,
          month: r.paymentDate == null ? null : _month(date),
        );
      }
    }
    if ((book?.complete == false && !unresolved) ||
        data.returnReport?.incomeEvidenceUnavailable == true) {
      add(IssueKind.book, 'Histórico de pagamentos');
    }
    for (final notice in data.sourceNotices) {
      if (notice.reason != sourceDivergence) continue;
      add(
        IssueKind.sourceDivergence,
        '${notice.ticker} · ${CntFormat.plural(notice.count, 'provento', 'proventos')} · Última data-ex ${_date(notice.lastExDate)}',
        ticker: notice.ticker,
      );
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
          !_normalLag(date, daily.through) &&
          daily.months.lastOrNull?.estimates.containsKey('carried_price') ==
              true) {
        add(
          IssueKind.quoteDate,
          'Cotação de ${_date(date)} · Carteira até ${_date(daily.through)}',
        );
      }
    }
    final lastCdi = daily.lastCdiDate;
    // Without the last published day, the oldest missing one tells the delay.
    final cdiOnTime = lastCdi != null
        ? _normalLag(lastCdi, daily.through)
        : daily.months
              .expand((m) => m.missingCdiDates)
              .every((d) => _normalLag(_dayBefore(d), daily.through));
    for (final m in daily.months.reversed) {
      final month = m.month;
      final label = CntFormat.monthKey(month);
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
        add(IssueKind.withdrawal, 'RDB · $label', month: month, ticker: 'RDB');
      }
      if (estimates.containsKey('ledger_cost') ||
          estimates.containsKey('price_older_than_week')) {
        add(IssueKind.pricesHistory, label, month: month);
      }
      if (m.missingCdiDates.isEmpty &&
          estimates.containsKey('missing_cdi') &&
          !(lastCdi != null && cdiOnTime && daily.through.startsWith(month))) {
        add(IssueKind.cdi, label);
      }
      for (final date in m.missingCdiDates) {
        // A gap before the last published day is never the normal delay.
        if (cdiOnTime && (lastCdi == null || date.compareTo(lastCdi) > 0)) {
          continue;
        }
        add(IssueKind.cdi, _date(date));
      }
      final p = m.paymentComparison;
      if (p != null && p.referenceOnly + p.bookOnly + p.differentAmount > 0) {
        add(
          IssueKind.payments,
          [
            label,
            if (p.referenceOnly > 0)
              'Só no arquivo importado: ${p.referenceOnly}',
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

  /// Itens que pedem conferência e itens que se atualizam sozinhos.
  int get toCheck => _count(automatic: false);
  int get automatic => _count(automatic: true);

  int _count({required bool automatic}) => groups.entries
      .where((group) => group.key.automatic == automatic)
      .fold(0, (total, group) => total + group.value.length);

  static String _date(String date) =>
      date.isEmpty ? 'Data a confirmar' : date.split('-').reversed.join('/');
  static DateTime? _day(Object? date) => date is String && date.length >= 10
      ? DateTime.tryParse('${date.substring(0, 10)}T00:00:00Z')
      : null;
  static String? _dayBefore(String date) =>
      _day(date)?.subtract(const Duration(days: 1)).toIso8601String();
  static Object? _latest(Object? a, Object? b) {
    final x = _day(a), y = _day(b);
    if (x == null) return b;
    return y == null || x.isAfter(y) ? a : b;
  }

  /// The sources publish on the next business day. An unknown or inconsistent
  /// date never counts as normal.
  static bool _normalLag(Object? published, Object? through) {
    final from = _day(published), to = _day(through);
    return from != null &&
        to != null &&
        to.isAfter(from) &&
        BrazilBusinessDays.between(from, to) <= 1;
  }

  static bool _overdue(String? exDate, String? cutoff) {
    final from = _day(exDate), to = _day(cutoff);
    return from != null &&
        to != null &&
        to.difference(from).inDays > paymentWaitDays;
  }

  static String? _month(String date) =>
      date.length >= 7 ? date.substring(0, 7) : null;
}
