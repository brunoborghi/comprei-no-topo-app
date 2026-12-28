import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:material_ui/material_ui.dart';

/// O que vai ser gravado, linha a linha, com o total no fim. Quem chama já
/// entrega os textos com moeda e unidade.
class ComposerSummary extends StatelessWidget {
  const ComposerSummary({
    super.key,
    required this.rows,
    required this.total,
    required this.sale,
    required this.usd,
  });

  /// Texto vazio aparece como "A informar".
  final Map<String, String> rows;
  final String total;
  final bool sale, usd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x4,
    children: [
      CntKeyValueList(
        children: [
          for (final MapEntry(:key, :value) in rows.entries)
            CntKeyValue(
              label: key,
              value: Text(value.isEmpty ? 'A informar' : value),
            ),
          ComposerTotal(total),
        ],
      ),
      if (usd)
        const CntNotice(
          type: CntNoticeType.info,
          size: CntNoticeSize.sm,
          message: 'Confira o total em reais com a nota da corretora.',
        ),
      if (sale)
        const CntNotice(
          type: CntNoticeType.info,
          size: CntNoticeSize.sm,
          message: 'Nenhuma ordem será enviada à corretora.',
        ),
    ],
  );
}

/// O total nunca é abreviado: é o que a pessoa confere com a nota.
class ComposerTotal extends CntKeyValue {
  ComposerTotal(String total, {super.key})
    : super(
        label: 'Total bruto em reais',
        kind: CntKeyValueKind.emphasis,
        value: Text(total),
      );
}
