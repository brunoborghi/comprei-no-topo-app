import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart'
    show monthNames;
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart'
    show isPluralName;
import 'package:flutter/foundation.dart' show VoidCallback;

// Os caminhos de cada tela (`design.md` 5 da mudança `telas-que-conversam`). O
// texto só traz percentual, data, contagem e código: não muda com os valores
// ocultos. Nulo quando não há dado. A tela lista os seus na ordem de prioridade:
// `[?crossingsPath(n), ?topPositionPath(posições)]`.

/// A partir de quanto da carteira a maior posição vira caminho.
const topPositionMinPct = 25.0;

/// A partir de quanto da renda a classe que mais paga vira caminho.
const topPayingClassMinPct = 50.0;

/// A partir de quantos pontos percentuais o desvio da meta vira caminho.
const goalDriftMinPp = 5.0;

/// "2 compras em travessia", para a aba Topos. [count] vem de
/// `CntJourneySignals.crossingsOf`.
CntPath? crossingsPath(int? count) => count == null || count <= 0
    ? null
    : (
        text:
            '${CntFormat.plural(count, 'compra', 'compras')} '
            'em travessia',
        target: CntPathTarget.tops,
      );

/// "ITSA4 é 34% da carteira", para o Raio-X. Só a maior posição.
CntPath? topPositionPath(
  Iterable<({String ticker, double weightPct})> positions,
) {
  final top = _largest(positions, (item) => item.weightPct);
  return top == null || top.weightPct < topPositionMinPct
      ? null
      : (
          text: '${top.ticker} é ${_whole(top.weightPct)} da carteira',
          target: CntPathTarget.asset(top.ticker),
        );
}

/// "Próximo pagamento em 05/01/2027", para os pagamentos a receber do Extrato.
CntPath? nextPaymentPath(DateTime? date) => date == null
    ? null
    : (
        text: 'Próximo pagamento em ${CntFormat.dateBr(date)}',
        target: CntPathTarget.receivables,
      );

/// "FIIs pagam 58% da renda", para o bloco Proventos por classe, que [onOpen]
/// mostra.
CntPath? topPayingClassPath(
  Iterable<({String name, double sharePct})> classes, {
  required VoidCallback onOpen,
}) {
  final top = _largest(classes, (item) => item.sharePct);
  return top == null || top.sharePct < topPayingClassMinPct
      ? null
      : (
          text:
              '${top.name} ${isPluralName(top.name) ? 'pagam' : 'paga'} '
              '${_whole(top.sharePct)} da renda',
          target: CntPathTarget.here(onOpen),
        );
}

/// "3 pagamentos a receber", para a seção do próprio Extrato, que [onOpen]
/// mostra.
CntPath? receivablesPath(int count, {required VoidCallback onOpen}) =>
    count <= 0
    ? null
    : (
        text:
            '${CntFormat.plural(count, 'pagamento', 'pagamentos')} '
            'a receber',
        target: CntPathTarget.here(onOpen),
      );

/// "Ações BR está 9 p.p. acima da meta", para a aba Metas. Só o maior desvio,
/// para qualquer lado. Passe só as classes com meta.
CntPath? goalDriftPath(Iterable<({String name, double driftPp})> classes) {
  final top = _largest(classes, (item) => item.driftPp.abs());
  return top == null || top.driftPp.abs() < goalDriftMinPp
      ? null
      : (
          text:
              '${top.name} está '
              '${CntFormat.decimal(top.driftPp.abs(), decimals: 0)} p.p. '
              '${top.driftPp > 0 ? 'acima' : 'abaixo'} da meta',
          target: CntPathTarget.goals,
        );
}

/// "VALE3 está na sua carteira", para o Raio-X. [ticker] é nulo fora dela.
CntPath? ownedAssetPath(String? ticker) => ticker == null || ticker.isEmpty
    ? null
    : (
        text: '$ticker está na sua carteira',
        target: CntPathTarget.asset(ticker),
      );

/// "Faltam 20% para o próximo degrau", para a aba Renda. [missingPct] vem de
/// `CntJourneySignals.missingToNextStepOf`.
CntPath? incomeStepPath(int? missingPct) =>
    missingPct == null || missingPct <= 0
    ? null
    : (
        text:
            '${missingPct == 1 ? 'Falta' : 'Faltam'} $missingPct% '
            'para o próximo degrau',
        target: CntPathTarget.income,
      );

/// "Dezembro tem DARF a pagar", para o mês, que [onOpen] mostra. [dueMonths] vai
/// de 1 a 12; com mais de um, vale o mais antigo.
CntPath? taxDuePath(
  Iterable<int> dueMonths, {
  required void Function(int month) onOpen,
}) {
  if (dueMonths.isEmpty) return null;
  final month = dueMonths.reduce((a, b) => b < a ? b : a);
  final name = monthNames[month - 1];
  return (
    text: '${name[0].toUpperCase()}${name.substring(1)} tem DARF a pagar',
    target: CntPathTarget.here(() => onOpen(month)),
  );
}

T? _largest<T>(Iterable<T> items, double Function(T item) size) {
  T? top;
  for (final item in items) {
    if (size(item).isFinite && (top == null || size(item) > size(top))) {
      top = item;
    }
  }
  return top;
}

String _whole(double percent) => CntFormat.percent(percent, decimals: 0);
