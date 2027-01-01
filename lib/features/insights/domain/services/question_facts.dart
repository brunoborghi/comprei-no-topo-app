import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/market_code.dart';

/// Os números que a explicação de cada pergunta pode citar, pelo nome. Um fato
/// fora da lista, como um valor em reais, nunca sai do aparelho.
final _allowed = {
  QuestionId.incomeSources: RegExp(
    r'^(class[1-8]Pct|asset[1-5]Pct|topThreePct)$',
  ),
  QuestionId.concentration: RegExp(
    r'^(class[1-8]Pct|asset[1-5]Pct|topThreePct|sectorPct)$',
  ),
  QuestionId.goalGap: RegExp(r'^class([1-9]|10)(Pct|TargetPct|GapPp)$'),
  QuestionId.monthMovers: RegExp(r'^(riser|faller)[1-3]Pct$'),
  QuestionId.versusIndexes: RegExp(
    r'^(portfolioPct|cdiPct|ipcaPct|ibovPct|months)$',
  ),
  QuestionId.marketDrop: RegExp(r'^(shockPct|portfolioPct|equityPct)$'),
};

final _item = RegExp(r'^(class|asset|riser|faller)(\d+)');

/// Os tickers vão em uma lista por série. O nome da classe, um por posição.
const _lists = {'asset': 'topAssets', 'riser': 'risers', 'faller': 'fallers'};

const _maxEntries = 24, _maxValue = 1000;

/// O corpo `facts` de um pedido de explicação.
///
/// O fato de um ativo ou de uma classe tem a posição no nome, a partir de 1, e o
/// ticker ou a classe em [QuestionFact.subject]: `asset1Pct` de PETR4,
/// `class2TargetPct` de FIIs. O nome de cada posição sai daí. Passado o limite de
/// 24 entradas da API, o resto não vai: mande primeiro o que importa.
///
/// O nome de um título ou produto próprio não sai do aparelho. A lista dele acaba
/// ali: sem ele, o seguinte passaria por maior.
Map<String, Object> questionFactsPayload(
  QuestionId question,
  Iterable<QuestionFact> facts,
) {
  final body = <String, Object>{};
  final closed = <String>{};
  for (final fact in facts) {
    if (!_allowed[question]!.hasMatch(fact.id) ||
        !fact.value.isFinite ||
        fact.value.abs() > _maxValue) {
      continue;
    }
    final item = _item.firstMatch(fact.id);
    if (item == null) {
      if (body.length + 1 > _maxEntries) break;
      body[fact.id] = fact.value;
      continue;
    }
    final subject = fact.subject?.trim() ?? '';
    if (subject.isEmpty) continue;
    final position = int.parse(item[2]!);
    final list = _lists[item[1]];
    if (closed.contains(list)) continue;
    if (list != null && !isMarketCode(subject)) {
      closed.add(list);
      continue;
    }
    final name = list ?? '${item[1]}$position';
    if (body.length + (body.containsKey(name) ? 1 : 2) > _maxEntries) break;
    if (list == null) {
      body[name] = subject;
    } else {
      final tickers = (body[name] ??= <String?>[]) as List<String?>;
      while (tickers.length < position) {
        tickers.add(null);
      }
      tickers[position - 1] = subject;
    }
    body[fact.id] = fact.value;
  }
  return body;
}
