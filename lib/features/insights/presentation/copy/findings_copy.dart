import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_number.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';

/// Os textos da aba Achados. Cada frase traz o número e o critério, sem valor em
/// reais e sem conselho. As duas vozes citam os mesmos números.
abstract final class FindingsCopy {
  static const attention = 'Atenção';
  static const info = 'Informação';
  static const emptyTitle = 'Nada fora do lugar';
  static const emptyMessage =
      'Nenhum peso, meta ou provento passou dos limites que o app acompanha.';
  static const openCompass = 'Ver na Bússola';
  static const emptyAction = 'Ver Visão geral';
  static const partialTitle = 'Histórico parcial';
  static const partial =
      'Parte da carteira não foi lida. Esta aba aparece quando a leitura '
      'estiver completa.';

  static String level(InsightLevel level) => switch (level) {
    InsightLevel.attention => attention,
    InsightLevel.info => info,
  };

  /// "3 achados, 1 pede atenção."
  static CntReadout lead(FindingsView view) {
    final total = view.findings.length;
    if (total == 0) return CntReadout.none;
    final strong = CntFormat.plural(total, 'achado', 'achados');
    final urgent = view.countOf(InsightLevel.attention);
    return CntReadout(
      urgent == 0
          ? '$strong, nenhum de atenção.'
          : '$strong, $urgent ${urgent == 1 ? 'pede' : 'pedem'} atenção.',
      strong: strong,
    );
  }

  static String skippedFunds(int count) => count == 1
      ? '1 fundo imobiliário ficou sem a vacância avaliada.'
      : '$count fundos imobiliários ficaram sem a vacância avaliada.';

  /// Substantivo curto.
  static String title(InsightKind kind) => switch (kind) {
    InsightKind.assetWeight => 'Peso de um ativo',
    InsightKind.topThree => 'Três maiores posições',
    InsightKind.sectorWeight => 'Peso de um setor',
    InsightKind.classDrift => 'Meta de classe',
    InsightKind.incomeCut => 'Provento menor',
    InsightKind.incomeRaise => 'Provento maior',
    InsightKind.incomeDependency => 'Renda em um ativo',
    InsightKind.twinAssets => 'Ativos parecidos',
    InsightKind.belowPeak => 'Distância do topo',
    InsightKind.behindCdi => 'Carteira e CDI',
    InsightKind.exDateSoon => 'Data-com próxima',
    InsightKind.thesisChanged => 'Conferência da tese',
    InsightKind.vacancyUp => 'Vacância maior',
  };

  /// Para onde o achado leva: "Ver PETR4".
  static String path(Insight insight) => switch (insight.target) {
    InsightTarget.asset => 'Ver ${insight.subject}',
    InsightTarget.positions => 'Ver Meus ativos',
    InsightTarget.risk => 'Ver Risco e metas',
    InsightTarget.goals => 'Ver metas',
    InsightTarget.dividends => 'Ver Proventos',
    InsightTarget.receivables => 'Ver a receber',
    InsightTarget.journeyLine => 'Ver Travessia',
    InsightTarget.overview => 'Ver Visão geral',
  };

  /// O texto curto de um caminho em outra tela: "VALE3 paga 32% menos".
  static String short(Insight insight) {
    final name = insight.subject;
    num of(String key) => insight.metrics[key] ?? 0;
    String whole(num value) =>
        CntFormat.percent(value.abs().toDouble(), decimals: 0);
    final share = whole(of(InsightMetric.pct));
    return switch (insight.kind) {
      InsightKind.assetWeight ||
      InsightKind.sectorWeight => '$name é $share da carteira',
      InsightKind.topThree => 'Três posições somam $share da carteira',
      InsightKind.incomeCut => '$name paga $share menos',
      InsightKind.incomeRaise => '$name paga $share mais',
      InsightKind.incomeDependency => '$name paga $share da renda',
      InsightKind.exDateSoon =>
        '$name tem data-com em '
            '${CntFormat.dateBr(insight.date)}',
      InsightKind.twinAssets => '$name e ${insight.otherSubject} andam juntos',
      InsightKind.classDrift ||
      InsightKind.belowPeak ||
      InsightKind.behindCdi ||
      InsightKind.thesisChanged ||
      InsightKind.vacancyUp => title(insight.kind),
    };
  }

  static String phrase(Insight insight, {bool playful = false}) {
    final name = insight.subject;
    num of(String key) => insight.metrics[key] ?? 0;
    String pct(String key) => insightPct(of(key));
    final share = pct(InsightMetric.pct), limit = pct(InsightMetric.limit);
    final gap = insightPoints(of(InsightMetric.gapPp).abs());
    String until(String fact) => playful
        ? '$fact O app começa a reparar em $limit.'
        : '$fact O limite que o app acompanha é $limit.';

    switch (insight.kind) {
      case InsightKind.assetWeight:
        return until(
          playful
              ? '$name já ocupa $share da carteira.'
              : '$name é $share da carteira.',
        );
      case InsightKind.topThree:
        return until(
          playful
              ? 'Três ativos carregam $share da carteira.'
              : 'As três maiores posições somam $share da carteira.',
        );
      case InsightKind.sectorWeight:
        return until(
          playful
              ? '$name tomou $share da carteira.'
              : 'O setor $name é $share da carteira.',
        );
      case InsightKind.classDrift:
        final side = of(InsightMetric.gapPp) > 0 ? 'acima' : 'abaixo';
        final target = pct(InsightMetric.targetPct);
        final are = isPluralName(name) ? 'estão' : 'está';
        return playful
            ? 'A meta de $name era $target. Hoje a classe tem $share, $gap '
                  '$side.'
            : '$name $are $gap $side da meta: $share da carteira, com meta '
                  'de $target.';
      case InsightKind.incomeCut || InsightKind.incomeRaise:
        final change = insightSignedPct(of(InsightMetric.pct));
        return playful
            ? '$name pingou diferente: $change em 12 meses, contra os 12 '
                  'anteriores.'
            : 'Os proventos de $name variaram $change em 12 meses, contra os '
                  '12 anteriores.';
      case InsightKind.incomeDependency:
        return until(
          playful
              ? '$name banca $share dos proventos de 12 meses.'
              : '$name paga $share dos proventos de 12 meses.',
        );
      case InsightKind.twinAssets:
        final value = CntFormat.decimal(
          of(InsightMetric.correlation).toDouble(),
        );
        final least = CntFormat.decimal(of(InsightMetric.limit).toDouble());
        final span = CntFormat.plural(
          of(InsightMetric.months).toInt(),
          'mês',
          'meses',
        );
        final pair = '$name e ${insight.otherSubject}';
        return playful
            ? '$pair andam de mãos dadas: correlação de $value em $span. O app '
                  'começa a reparar em $least.'
            : '$pair têm correlação de $value em $span. O limite que o app '
                  'acompanha é $least.';
      case InsightKind.belowPeak:
        return playful
            ? 'O topo ficou para trás: a carteira está $share abaixo dele.'
            : 'A carteira está $share abaixo do maior patrimônio.';
      case InsightKind.behindCdi:
        return playful
            ? 'O CDI chegou $gap na frente da carteira em 12 meses.'
            : 'A carteira rendeu $gap menos que o CDI em 12 meses.';
      case InsightKind.exDateSoon:
        final days = of(InsightMetric.days).toInt();
        final day = CntFormat.dateBr(insight.date);
        final when = switch (days) {
          0 => 'hoje',
          1 => 'amanhã',
          _ => 'em $days dias',
        };
        return playful
            ? '$name tem data-com em $day, $when. Já está na agenda.'
            : 'A data-com de $name é $day, $when.';
      case InsightKind.thesisChanged:
        final broken = insight.level == InsightLevel.attention;
        final day = CntFormat.dateBr(insight.date);
        return playful
            ? 'A tese de $name passou pela conferência de $day e saiu '
                  '${broken ? 'quebrada' : 'em dúvida'}.'
            : 'Na conferência de $day, a tese de $name ficou '
                  '${broken ? 'quebrada' : 'em dúvida'}.';
      case InsightKind.vacancyUp:
        return playful
            ? '$name tem mais espaço vago: $share de vacância, $gap a mais que '
                  'há seis meses.'
            : 'A vacância de $name está em $share, $gap acima da de seis meses '
                  'antes.';
    }
  }
}
