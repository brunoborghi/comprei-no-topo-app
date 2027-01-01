import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/panorama_split.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Um dos dois blocos de uma seção do Panorama.
typedef PanoramaPart = ({String id, Widget child});

/// O bloco principal e o de apoio de uma seção, no arranjo da pessoa.
///
/// Lado a lado, no padrão de hoje o apoio tem uma largura mínima e toma o que
/// falta do principal, o que a grade não faz. Por isso quem nunca organizou a seção vê o
/// [PanoramaSplit], e a grade entra no modo Organizar e com arranjo próprio. Os
/// blocos passam de um para a outra sem perder o estado.
class PanoramaBlocks extends StatefulWidget {
  const PanoramaBlocks({
    super.key,
    required this.surface,
    required this.main,
    required this.support,
    this.supportFirst = false,
    this.minSupport = 0,
  });

  final CntArrangeSurface surface;
  final PanoramaPart main, support;

  /// Ver [PanoramaSplit].
  final bool supportFirst;
  final double minSupport;

  @override
  State<PanoramaBlocks> createState() => _PanoramaBlocksState();
}

class _PanoramaBlocksState extends State<PanoramaBlocks> {
  final _main = GlobalKey(), _support = GlobalKey();

  void _hold(LongPressStartDetails at) {
    // Ali os dois blocos começam no alto: a faixa do título é uma só.
    if (at.localPosition.dy > CntSize.touch) return;
    CntHaptics.medium();
    context.read<ArrangeHub?>()?.state.host?.start();
  }

  @override
  Widget build(BuildContext context) {
    final PanoramaBlocks(:surface, :main, :support) = widget;
    final blocks = {
      main.id: KeyedSubtree(key: _main, child: main.child),
      support.id: KeyedSubtree(key: _support, child: support.child),
    };
    final standard = surface.resolve(
      context.arrangeLens,
      context.arrangeForm,
      null,
    );
    final hosted = context.read<ArrangeCubit?>() != null;
    final asToday =
        PanoramaSplit.besideOf(context) &&
        !context.arranging &&
        context.arranged(surface) == standard;
    if (hosted && !asToday) {
      return CntArrangeBlocks(surface: surface, blocks: blocks);
    }
    final split = PanoramaSplit(
      supportFirst: widget.supportFirst,
      minSupport: widget.minSupport,
      main: blocks[main.id]!,
      support: blocks[support.id]!,
    );
    if (!hosted || context.read<LayoutCubit?>() == null) return split;
    return RawGestureDetector(
      excludeFromSemantics: true,
      gestures: {
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              () => LongPressGestureRecognizer(
                duration: CntMotion.hold,
                supportedDevices: const {PointerDeviceKind.touch},
              ),
              (hold) => hold.onLongPressStart = _hold,
            ),
      },
      child: split,
    );
  }
}
