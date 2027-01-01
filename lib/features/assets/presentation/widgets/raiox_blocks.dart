import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:material_ui/material_ui.dart';

/// Os blocos de uma aba do Raio-X no arranjo da pessoa.
///
/// O Raio-X é um card só, e as seções dele têm entre si o espaço da densidade
/// compacta em qualquer densidade. Cada bloco continua na densidade da pessoa.
class RaioXBlocks extends StatefulWidget {
  const RaioXBlocks({super.key, required this.surface, required this.blocks});

  final CntArrangeSurface surface;

  /// Só os que o ativo tem agora.
  final Map<String, Widget> blocks;

  @override
  State<RaioXBlocks> createState() => _RaioXBlocksState();
}

class _RaioXBlocksState extends State<RaioXBlocks> {
  late ThemeData _own, _close;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _own = Theme.of(context);
    _close = _own.copyWith(
      extensions: [..._own.extensions.values, const CntDensity(compact: true)],
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: _close,
    child: CntArrangeBlocks(
      surface: widget.surface,
      blocks: {
        for (final MapEntry(:key, :value) in widget.blocks.entries)
          key: Theme(data: _own, child: value),
      },
    ),
  );
}
