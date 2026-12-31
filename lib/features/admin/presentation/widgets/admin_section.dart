import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:material_ui/material_ui.dart';

/// As seções de uma aba, com o vão da página.
class AdminSections extends StatelessWidget {
  const AdminSections({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: context.cntDensity.sectionGap,
    children: children,
  );
}

/// A primeira carga de uma aba: uma seção para cada título.
class AdminLoading extends StatelessWidget {
  const AdminLoading({
    super.key,
    required this.titles,
    required this.label,
    this.chart = false,
  });
  final List<String> titles;

  /// Para o leitor de tela: "Carregando o histórico".
  final String label;
  final bool chart;

  @override
  Widget build(BuildContext context) => CntPending(
    loading: true,
    label: label,
    placeholder: AdminSections(
      children: [
        for (final title in titles)
          CntSectionCard(
            title: title,
            child: chart
                ? const CntShapedSkeleton.columns()
                : const CntShapedSkeleton.lines(count: 5),
          ),
      ],
    ),
    child: const SizedBox.shrink(),
  );
}

/// Uma tabela de números: a primeira coluna à esquerda e as demais à direita.
/// Sem largura para todas, ela rola de lado.
class AdminNumbersTable extends StatelessWidget {
  const AdminNumbersTable({
    super.key,
    required this.label,
    required this.columns,
    required this.rows,
    this.nameWidth = 112,
  });

  /// Nome da tabela no leitor de tela.
  final String label;
  final List<String> columns;
  final List<List<String>> rows;
  final double nameWidth;

  static const _cell = 92.0;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    Widget line(Widget Function(int index) cell) => Row(
      spacing: CntSpace.x2,
      children: [
        for (var i = 0; i < columns.length; i++)
          Expanded(
            flex: i == 0 ? nameWidth.round() : _cell.round(),
            child: cell(i),
          ),
      ],
    );
    TextAlign align(int i) => i == 0 ? TextAlign.start : TextAlign.end;
    final least =
        (nameWidth + (_cell + CntSpace.x2) * (columns.length - 1)) * scale +
        CntSpace.x2;
    return LayoutBuilder(
      builder: (context, box) => Semantics(
        container: true,
        label: label,
        explicitChildNodes: true,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: box.maxWidth > least ? box.maxWidth : least,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CntTableHeader(
                  inset: CntSpace.x1,
                  child: line((i) => Text(columns[i], textAlign: align(i))),
                ),
                for (final row in rows)
                  Semantics(
                    container: true,
                    label: [
                      row.first,
                      for (var i = 1; i < columns.length; i++)
                        '${columns[i]} ${row[i]}',
                    ].join(', '),
                    excludeSemantics: true,
                    child: CntDataRow(
                      dense: true,
                      inset: CntSpace.x1,
                      child: line(
                        (i) => Text(
                          row[i],
                          textAlign: align(i),
                          style: i == 0 ? t.label : t.body,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
