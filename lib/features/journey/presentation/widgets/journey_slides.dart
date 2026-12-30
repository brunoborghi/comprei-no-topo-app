import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_crossing_span.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_mini_bars.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_month_dots.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:material_ui/material_ui.dart';

String _capital(String text) => '${text[0].toUpperCase()}${text.substring(1)}';

String _list(Iterable<int> months) {
  final names = [for (final m in months) monthNames[m - 1]];
  if (names.length < 2) return names.join();
  return '${names.take(names.length - 1).join(', ')} e ${names.last}';
}

String _monthOf(DateTime date) =>
    '${monthNames[date.month - 1]} de ${date.year}';

const _counts = [
  '', 'Um', 'Dois', 'Três', 'Quatro', 'Cinco', 'Seis', //
  'Sete', 'Oito', 'Nove', 'Dez', 'Onze', 'Doze',
];

/// As telas da retrospectiva, na ordem do palco. Tela sem dado não existe.
/// Com [masked], nenhuma frase traz reais.
List<CntStorySlide> journeySlides(
  JourneyYearView y, {
  required CntVoiceCopy voice,
  required bool masked,
}) {
  final year = y.year;
  final summits = y.summitMonths.length;
  final summitText = CntFormat.plural(summits, 'mês', 'meses');
  return [
    if (y.contributionMonths case final contributed?)
      () {
        final missed = [
          for (var m = 1; m <= y.monthsElapsed; m++)
            if (!contributed.contains(m)) m,
        ];
        final note = switch (missed.length) {
          0 when y.monthsElapsed == 12 => voice.everyMonth,
          0 => 'Aportes em todos os meses até aqui.',
          1 => 'Um mês sem aporte, em ${_list(missed)}.',
          final n => '${_counts[n]} meses sem aporte.',
        };
        return CntStorySlide(
          label: 'Aportes',
          value: '${contributed.length} de ${y.monthsElapsed}',
          note: note,
          spoken:
              'Em $year você aportou em ${contributed.length} de '
              '${y.monthsElapsed} meses. $note',
          graphic: CntMonthDots(
            months: contributed,
            through: y.monthsElapsed,
            label: contributed.isEmpty
                ? 'Nenhum mês com aporte'
                : 'Aporte em ${_list(contributed)}',
          ),
        );
      }(),
    if (y.incomeBrl case final income?)
      () {
        final best = y.bestIncomeMonth;
        final note = best == null
            ? 'Recebidos no ano.'
            : '${_capital(monthNames[best - 1])} foi o melhor mês.';
        return CntStorySlide.money(
          label: 'Proventos do ano',
          amount: income,
          note: note,
          spoken: masked
              ? 'Proventos de $year: valor oculto. $note'
              : 'Em $year você recebeu ${CntFormat.moneySpoken(income)} em '
                    'proventos. $note',
          graphic: CntMiniBars(
            values: y.incomeByMonth,
            label: masked
                ? 'Proventos por mês, com valores ocultos'
                : [
                    for (final (i, value) in y.incomeByMonth.indexed)
                      if (value != null)
                        '${_capital(monthNames[i])}: '
                            '${CntFormat.moneySpoken(value)}',
                  ].join('. '),
          ),
        );
      }(),
    if (y.incomeGrowthPct case final growth?)
      () {
        final pct = CntFormat.percent(growth, decimals: 0, showPlusSign: true);
        return CntStorySlide(
          label: 'Crescimento dos proventos',
          value: pct,
          // Um ano aberto é comparado até o mesmo dia do anterior.
          note: y.open
              ? 'Sobre o mesmo período de ${year - 1}.'
              : 'Sobre o que você recebeu em ${year - 1}.',
          spoken:
              'Seus proventos de $year variaram $pct sobre '
              '${y.open ? 'o mesmo período de ' : ''}${year - 1}.',
        );
      }(),
    if (summits > 0)
      CntStorySlide(
        label: 'Topos do ano',
        value: summitText,
        note: summits == 1
            ? 'Terminou em novo topo do patrimônio.'
            : 'Terminaram em novo topo do patrimônio.',
        spoken:
            'Em $year, $summitText '
            '${summits == 1 ? 'terminou' : 'terminaram'} em novo topo do '
            'patrimônio.',
        graphic: CntMonthDots(
          months: y.summitMonths,
          through: y.monthsElapsed,
          label: 'Novo topo em ${_list(y.summitMonths)}',
        ),
      ),
    if (y.topPayer case (:final ticker, :final sharePct))
      () {
        final share = CntFormat.percent(sharePct, decimals: 0);
        return CntStorySlide(
          label: 'Maior pagador',
          value: ticker,
          note: '$share dos proventos do ano vieram dele.',
          spoken: '$ticker foi o maior pagador de $year, com $share do total.',
          graphic: _ShareBar(sharePct / 100),
        );
      }(),
    if (y.mostBought case (:final ticker, :final purchases))
      () {
        final count = CntFormat.plural(purchases, 'compra', 'compras');
        return CntStorySlide(
          label: 'Mais comprado',
          value: ticker,
          note: '$count ao longo do ano.',
          spoken: '$ticker foi o mais comprado de $year, com $count.',
        );
      }(),
    if (y.fromSummitPct case final below?)
      () {
        final top = below <= 0;
        final pct = CntFormat.percent(below, decimals: top ? 0 : 1);
        final verb = y.open ? 'está' : 'terminou';
        final from = y.summitMonth == null
            ? 'Abaixo do maior saldo.'
            : 'Abaixo do maior saldo, de ${monthNames[y.summitMonth! - 1]}.';
        return CntStorySlide(
          label: CntTerm.distanciaDoPico.label,
          value: pct,
          note: top ? 'O ano $verb no topo.' : from,
          spoken: top
              ? 'O ano de $year $verb no topo do patrimônio.'
              : 'O ano de $year $verb $pct abaixo do maior saldo.',
        );
      }(),
    if (y.topsOvercome case final count? when count > 0)
      CntStorySlide(
        label: 'Topos superados',
        value: '$count',
        note: count == 1
            ? 'Compra perto da máxima que voltou ao preço pago.'
            : 'Compras perto da máxima que voltaram ao preço pago.',
        spoken: count == 1
            ? 'Em $year, uma compra perto da máxima voltou ao preço pago.'
            : 'Em $year, $count compras perto da máxima voltaram ao preço '
                  'pago.',
      ),
    if (y.longestCrossing case (
      :final ticker,
      :final days,
      :final from,
      :final to,
    ))
      () {
        final span = crossingSpan(days);
        final period = '$ticker, de ${_monthOf(from)} a ${_monthOf(to)}.';
        return CntStorySlide(
          label: 'Maior travessia',
          value: span,
          note: period,
          spoken: 'A maior travessia concluída em $year durou $span. $period',
        );
      }(),
  ];
}

/// A parte de um pagador no total. A frase do palco já diz o percentual.
class _ShareBar extends StatelessWidget {
  const _ShareBar(this.share);
  final double share;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return ExcludeSemantics(
      child: SizedBox(
        width: double.infinity,
        height: CntSpace.x3,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: CntRadius.pills,
            color: Color.alphaBlend(c.borderStrong, c.card),
          ),
          child: CntEntrance(
            builder: (_, progress) => ClipRect(
              clipper: RevealClipper(progress),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: share.clamp(0, 1),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: CntRadius.pills,
                    color: c.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
