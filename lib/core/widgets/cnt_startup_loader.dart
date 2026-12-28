import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:material_ui/material_ui.dart';

/// Conferência da sessão em tela cheia. A marca se redesenha enquanto a
/// conferência dura. Quem usa decide quando ela sai.
class CntStartupLoader extends StatelessWidget {
  const CntStartupLoader({super.key, this.animateMark = true});

  final bool animateMark;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.cnt.canvas,
    body: SafeArea(
      child: Column(
        children: [
          const CntTopProgress(label: 'Verificando sua sessão'),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(CntSpace.x6),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: CntSize.dialog),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CntBrandMark(size: 112, loop: animateMark),
                      const SizedBox(height: CntSpace.x4),
                      Text(
                        'Comprei no Topo',
                        textAlign: TextAlign.center,
                        style: context.cntText.pageTitle,
                      ),
                      const SizedBox(height: CntSpace.x3),
                      Text(
                        'Preparando sua carteira...',
                        textAlign: TextAlign.center,
                        style: context.cntText.label,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
