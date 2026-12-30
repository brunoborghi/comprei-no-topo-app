import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Um marco na lista, com os textos prontos.
class CntJourneyEntry {
  const CntJourneyEntry({
    required this.group,
    required this.title,
    required this.date,
    this.amount,
    this.detail,
  });

  final CntJourneyGroup group;
  final String title;

  /// "31 out".
  final String date;

  /// Dinheiro antes de [detail]. Some com os valores ocultos.
  final double? amount;
  final String? detail;
}

/// Um grupo da lista. [title] troca o ano em cartaz por um título de seção,
/// onde o ano já aparece grande ao lado.
typedef CntJourneyYearGroup = ({
  int year,
  String? title,
  List<CntJourneyEntry> entries,
});

/// A história em lista, por ano, do mais recente ao mais antigo. É um sliver
/// preguiçoso: use em `CntPageScaffold.slivers` ou num `CustomScrollView`.
class CntJourneyTimeline extends StatelessWidget {
  const CntJourneyTimeline(this.years, {super.key, this.empty});

  final List<CntJourneyYearGroup> years;

  /// Frase de um grupo sem marcos.
  final String? empty;

  /// Coluna do ano e a largura a partir da qual ela fica ao lado.
  static const yearColumn = 200.0, besideFrom = 640.0;

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final group in years)
        for (
          var i = 0;
          i < (group.entries.isEmpty ? 1 : group.entries.length);
          i++
        )
          (group, i),
    ];
    return CntEntrance(
      builder: (_, progress) => SliverLayoutBuilder(
        builder: (_, sliver) => SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (_, row) {
            final (group, i) = rows[row];
            return _Row(
              group,
              i,
              empty: empty,
              beside: sliver.crossAxisExtent >= besideFrom,
              drop: inTurn(progress, row),
            );
          },
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(
    this.group,
    this.index, {
    required this.empty,
    required this.beside,
    required this.drop,
  });

  final CntJourneyYearGroup group;
  final int index;
  final String? empty;
  final bool beside;
  final Animation<double> drop;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final entries = group.entries;
    final content = entries.isEmpty
        ? Padding(
            padding: const EdgeInsets.only(bottom: CntSpace.x6),
            child: Text(
              empty ?? '',
              style: t.heading.copyWith(color: c.textSecondary),
            ),
          )
        // Até a largura de leitura, para a data não se afastar do título.
        : CntReadingWidth(
            child: _Entry(
              entries[index],
              last: index == entries.length - 1,
              drop: drop,
            ),
          );
    final year = index > 0
        ? null
        : Semantics(
            header: true,
            child: group.title != null
                ? Text(group.title!, style: t.pageTitle)
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topLeft,
                    child: Text(
                      '${group.year}',
                      textScaler: CntTextStyles.displayScaler(context),
                      style: t.poster.copyWith(color: c.textSecondary),
                    ),
                  ),
          );
    final row = beside
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x10,
            children: [
              SizedBox(
                width: CntJourneyTimeline.yearColumn,
                // Com um só marco, o ano em cartaz é mais alto que ele e
                // encostaria no divisor seguinte.
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: entries.length > 1 ? 0 : CntSpace.x8,
                  ),
                  child: year,
                ),
              ),
              Expanded(child: content),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x5,
            children: [?year, content],
          );
    if (index > 0) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x6,
      children: [const CntDivider(), row],
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry(this.entry, {required this.last, required this.drop});

  final CntJourneyEntry entry;
  final bool last;
  final Animation<double> drop;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final quiet = t.label;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x0_5,
      children: [
        Text(entry.title, style: t.heading),
        if (entry.amount != null || entry.detail != null)
          Wrap(
            spacing: CntSpace.x1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (entry.amount case final amount?)
                CntAmount(amount, size: CntAmountSize.caption),
              if (entry.detail case final detail?) Text(detail, style: quiet),
            ],
          ),
      ],
    );
    return MergeSemantics(
      child: Stack(
        children: [
          // O fio até o próximo marco.
          if (!last)
            Positioned(
              left: (CntSize.avatarSm - CntStroke.emphasis) / 2,
              top: CntSize.avatarSm,
              bottom: 0,
              width: CntStroke.emphasis,
              child: ColoredBox(color: c.borderStrong),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: CntSpace.x8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                dropIn(drop, CntJourneyHead(entry.group)),
                const SizedBox(width: CntSpace.x4),
                Expanded(child: text),
                const SizedBox(width: CntSpace.x4),
                Padding(
                  padding: const EdgeInsets.only(top: CntSpace.x1),
                  child: Text(
                    entry.date,
                    style: t.caption.copyWith(color: c.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
