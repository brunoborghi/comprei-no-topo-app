import 'package:comprei_no_topo_app/core/utils/cnt_chart_text.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';

/// A frase do topo: [lead] em destaque, seguido de [rest].
typedef CntSummitSentenceText = ({String lead, String rest});

/// "2,7%". A série abaixo do topo nunca lê "0,0%".
String summitDistance(double percent) {
  final text = CntFormat.percent(percent, decimals: 1, showPlusSign: false);
  return percent > 0 && text == '0,0%' ? 'menos de 0,1%' : text;
}

String _ago(int days) => 'há ${CntFormat.plural(days, 'dia', 'dias')}';

/// "12 de dezembro", com o ano quando não é o de [now].
String _day(DateTime at, DateTime now) =>
    '${at.day} de ${spokenPeriod(CntFormat.month(at)).split(' ').first}'
    '${at.year == now.year ? '' : ' de ${at.year}'}';

/// O que o gráfico do topo diz antes do desenho. Com [masked], a distância e o
/// tempo ficam e o valor sai: percentual não revela dinheiro.
CntSummitSentenceText summitSentence(
  CntHighWater? high, {
  bool masked = false,
  DateTime? now,
}) {
  if (high == null) {
    return (lead: '', rest: 'Ainda sem histórico para medir o topo.');
  }
  if (high.atTop) {
    final since = high.since;
    return (
      lead: 'No topo',
      rest: since == null
          ? '.'
          : ' desde ${_day(since, now ?? DateTime.now())}.',
    );
  }
  final below = summitDistance(high.distance);
  final days = high.days ?? 0;
  return (
    lead: '${below[0].toUpperCase()}${below.substring(1)}',
    rest:
        ' abaixo do topo'
        '${masked ? '' : ' de ${CntFormat.brlWords(high.top)}'}'
        '${days > 0 ? ', ${_ago(days)}' : ''}.',
  );
}

/// O complemento da métrica "Distância do topo": "do topo de R$ 189,4 mil, há
/// 61 dias".
String summitCaption(CntHighWater high, {bool masked = false, DateTime? now}) {
  if (high.atTop) {
    final since = high.since;
    return since == null
        ? 'O maior valor até aqui'
        : 'Desde ${_day(since, now ?? DateTime.now())}';
  }
  final days = high.days ?? 0;
  return [
    if (!masked) 'do topo de ${CntFormat.brlWords(high.top)}',
    if (days > 0) _ago(days) else if (masked) 'do maior valor até aqui',
  ].join(', ');
}
