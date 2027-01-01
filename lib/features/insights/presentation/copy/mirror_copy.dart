import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/mirror_reading.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_number.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/mirror_view.dart';

/// Os textos do Espelho. Descrevem e não qualificam o comportamento.
abstract final class MirrorCopy {
  static const shortTitle = 'Histórico curto para ler padrões';

  static String shortMessage(int purchases) =>
      '${purchases == 0 ? 'A carteira ainda não tem compras' : 'A carteira tem ${CntFormat.plural(purchases, 'compra', 'compras')}'}. As '
      'leituras começam em ${MirrorView.minPurchases}.';

  static CntReadout lead(int purchases) {
    final strong = CntFormat.plural(purchases, 'compra', 'compras');
    return CntReadout('$strong no histórico da carteira.', strong: strong);
  }

  /// Essas compras ficam fora só da primeira leitura.
  static String skipped(int count) {
    final left = count == 1
        ? '1 compra ficou sem a faixa de preço de 52 semanas e não entrou'
        : '$count compras ficaram sem a faixa de preço de 52 semanas e não '
              'entraram';
    return '$left em "${title(MirrorReadingId.nearHigh)}".';
  }

  /// Os preços de [assets] ativos não vieram.
  static InsightMissing pricesMissing(int assets) => (
    title:
        'Não foi possível carregar os preços de '
        '${CntFormat.plural(assets, 'ativo', 'ativos')}',
    note:
        'As compras ${assets == 1 ? 'dele' : 'deles'} não entraram em '
        '"${title(MirrorReadingId.nearHigh)}".',
  );

  static String title(MirrorReadingId id) => switch (id) {
    MirrorReadingId.nearHigh => 'Compras perto da máxima',
    MirrorReadingId.afterRise => 'Aportes depois de alta',
    MirrorReadingId.fewAssets => 'Ativos mais comprados',
    MirrorReadingId.untouched => 'Posições sem compra recente',
  };

  /// O que foi contado.
  static String phrase(MirrorReading reading, {bool playful = false}) {
    switch (reading.id) {
      case MirrorReadingId.nearHigh:
        return playful
            ? 'Compras no andar de cima da faixa de 52 semanas. O nome do app já '
                  'avisava.'
            : 'Compras no terço superior da faixa de preço de 52 semanas.';
      case MirrorReadingId.afterRise:
        return playful
            ? 'Aportes que pegaram carona em um mês de alta da carteira.'
            : 'Aportes logo depois de um mês de alta da carteira.';
      case MirrorReadingId.fewAssets:
        return playful
            ? 'Compras que caíram nos mesmos três ativos.'
            : 'Compras nos três ativos mais comprados.';
      case MirrorReadingId.untouched:
        final weight = reading.weightPct;
        return [
          playful
              ? 'Posições quietas há 12 meses ou mais.'
              : 'Posições sem compra há 12 meses ou mais.',
          if (weight != null)
            '${reading.count == 1 ? 'Pesa' : 'Juntas, pesam'} '
                '${insightPct(weight)} da carteira.',
        ].join(' ');
    }
  }

  /// "14 de 40 compras".
  static String sample(MirrorReading reading) {
    final what = switch (reading.id) {
      MirrorReadingId.nearHigh ||
      MirrorReadingId.fewAssets => ('compra', 'compras'),
      MirrorReadingId.afterRise => ('mês com aporte', 'meses com aporte'),
      MirrorReadingId.untouched => ('posição', 'posições'),
    };
    return '${reading.count} de '
        '${CntFormat.plural(reading.sample, what.$1, what.$2)}';
  }
}
