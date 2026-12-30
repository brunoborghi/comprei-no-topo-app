import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/ativos.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/mercado.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/proventos_extrato.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/visao_geral.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/cume_widths.dart';

/// Toda tela em que a frase é esperada guarda a linha dela na carga.
void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  final waiting = find.byWidgetPredicate(
    (widget) =>
        widget is CntAreaSkeleton &&
        (widget.label == 'Carregando a leitura' ||
            widget.label == 'Carregando resumo'),
  );

  final screens = [
    ...visaoGeralScreens,
    ...ativosScreens,
    ...proventosExtratoScreens,
    ...riscoScreens,
    ...mercadoScreens,
    ...panoramaScreens,
  ];
  for (final (screen, state, reserved) in [
    ('Visão geral, tela', 'Carregando', true),
    ('Meus ativos, tela', 'Carregando', true),
    ('Meus ativos, tela', 'Vazio', false),
    ('Meus ativos, tela', 'Falha', false),
    ('Proventos · Análise', 'Carregando', true),
    ('Proventos · Análise', 'Vazio', false),
    ('Proventos · Análise', 'Falha', false),
    ('Proventos · Mapa anual', 'Carregando', false),
    ('Extrato', 'Carregando', false),
    ('Risco e metas', 'Carregando', true),
    ('Risco e metas', 'Falha', false),
    ('Mercado', 'Carregando', true),
    ('Mercado', 'Fora da carteira', false),
    ('Mercado', 'Falha', false),
    // A manchete já está pronta: não há o que esperar.
    ('Panorama, Notícias', 'Carregando', false),
    ('Panorama, Notícias', 'Vazio', false),
    ('Panorama, Notícias', 'Falha', false),
    ('Panorama, Boletim Focus', 'Carregando', true),
    ('Panorama, Boletim Focus', 'Vazio', false),
    ('Panorama, Boletim Focus', 'Falha', false),
    ('Panorama, Indicadores e juros', 'Carregando', false),
  ]) {
    testWidgets('$screen · $state', (tester) async {
      final story = screens
          .firstWhere((s) => s.name == screen)
          .states
          .firstWhere((s) => s.name == state);
      await showCume(
        tester,
        CntPathOpener(
          onOpen: (_) {},
          child: Builder(builder: story.builder),
        ),
        (width: 1440, scale: 1, dark: true, masked: false),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(waiting, reserved ? findsOneWidget : findsNothing);
      if (reserved) expect(find.byType(CntLeadLine), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Panorama, Notícias · Carregando, sem resumo', (tester) async {
    await showCume(
      tester,
      const PanoramaPreview(
        PanoramaSection.noticias,
        data: PanoramaData.loading,
        summary: false,
      ),
      (width: 1440, scale: 1, dark: true, masked: false),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(waiting, findsOneWidget);
  });
}
