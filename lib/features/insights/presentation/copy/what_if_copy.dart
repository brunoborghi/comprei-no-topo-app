import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/what_if.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_number.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';

abstract final class WhatIfCopy {
  static const emptyTitle = 'Sem aportes para comparar';
  static const emptyMessage =
      'O cenário refaz os aportes de cada mês em outro rendimento.';
  static const emptyAction = 'Ver Extrato';
  static const portfolio = 'Sua carteira';
  static const chart = 'Carteira e cenário';
  static const method =
      'O cenário aplica os aportes e as retiradas de cada mês ao rendimento do '
      'índice naquele mês. Não desconta imposto nem taxa, e proventos recebidos '
      'não contam como retirada.';

  /// O CDI vem com a carteira e não depende do Ibovespa.
  static const InsightMissing ibovMissing = (
    title: 'Não foi possível carregar o Ibovespa',
    note: 'A comparação com o CDI está em dia.',
  );

  static String tab(WhatIfId id) => switch (id) {
    WhatIfId.cdi => 'CDI',
    WhatIfId.ibov => 'Ibovespa',
  };

  static String difference(WhatIfId id) => 'Diferença para o ${tab(id)}';

  static String series(WhatIfId id) => 'Aportes no ${tab(id)}';

  static CntReadout lead(WhatIf scenario, {bool playful = false}) {
    final index = tab(scenario.id), gap = scenario.differencePct;
    final size = insightPct(gap.abs());
    if (size == '0%') {
      return CntReadout(
        playful
            ? 'Deu empate: a carteira e os mesmos aportes no $index.'
            : 'A carteira está igual aos mesmos aportes no $index.',
      );
    }
    final strong = '$size ${gap > 0 ? 'acima' : 'abaixo'}';
    return CntReadout(
      playful
          ? 'Mesmo dinheiro, outro rumo: a carteira está $strong dos aportes no '
                '$index.'
          : 'A carteira está $strong dos mesmos aportes no $index.',
      strong: strong,
    );
  }

  /// O Ibovespa só tem meses fechados: a comparação pode acabar antes de hoje.
  static String since(WhatIf scenario) {
    final from = CntFormat.month(scenario.months.first.month);
    final until = CntFormat.month(scenario.months.last.month);
    return scenario.partial
        ? 'Vale de $from a $until, depois de um mês sem comparação.'
        : 'Desde $from, até $until.';
  }
}
