import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen session check. Its lifetime belongs to the caller.
class CntStartupLoader extends StatelessWidget {
  const CntStartupLoader({super.key, this.animateMark = true});

  final bool animateMark;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.cnt.canvas,
    body: SizedBox.expand(
      child: SafeArea(
        child: Column(
          children: [
            const CntTopProgress(label: 'Verificando sua sessão'),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CntBrandMark(size: 112, animate: animateMark),
                        const SizedBox(height: 16),
                        Text(
                          'Comprei no Topo',
                          textAlign: TextAlign.center,
                          style: context.cntText.pageTitle,
                        ),
                        const SizedBox(height: 12),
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
    ),
  );
}
