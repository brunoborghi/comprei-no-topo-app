import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'cume_widths.dart';

final _surface = CntArrangeSurface(
  id: 'exemplo',
  title: 'Exemplo',
  specs: const [
    BlockSpec(id: 'reading', title: 'Leitura'),
    BlockSpec(id: 'side', title: 'Ao lado', region: BlockRegion.side),
  ],
  defaults: (_, _) => const ['reading', 'side'],
);

void main() {
  final prose = 'Uma frase comprida que explica a tela a quem lê. ' * 6;

  testCume(
    'Página de exemplo',
    build: (_) => CntPageScaffold(
      arrange: _surface,
      blocks: {
        'reading': CntSectionCard(title: 'Leitura', child: Text(prose)),
        'side': const CntSectionCard(title: 'Ao lado', child: Text('Texto')),
      },
    ),
  );

  test('São as seis larguras e dois casos de texto grande', () {
    expect(cumeCases, hasLength(32));
    expect(cumeCases.toSet(), hasLength(32));
  });

  testWidgets(
    'Acusa o teto de largura, o texto curto preso e a tela sem bloco',
    (tester) async {
      const at = (width: 2560.0, scale: 1.0, dark: true, masked: false);
      Future<List<String>> problems(Widget page) async {
        await showCume(tester, page, at);
        await tester.pump();
        return cumeProblems(tester, at);
      }

      final card = CntSectionCard(
        title: 'Leitura',
        child: CntReadingWidth(
          child: CntNotice(type: CntNoticeType.info, message: prose),
        ),
      );
      final help = CntSectionCard(
        title: 'Ajuda',
        child: Builder(
          builder: (context) =>
              CntReadingWidth(child: Text(prose, style: context.cntText.label)),
        ),
      );
      final reading = CntSectionCard(
        title: 'Análise',
        child: Builder(
          builder: (context) =>
              CntReadingWidth(child: Text(prose, style: context.cntText.body)),
        ),
      );
      final capped = Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 1680, child: CntPageScaffold(body: [card])),
      );
      expect(await problems(capped), [
        contains('o conteúdo para em'),
        contains('prosa curta presa em 680'),
      ]);
      expect(await problems(CntPageScaffold(body: [card])), [
        contains('prosa curta presa em 680'),
      ]);
      expect(await problems(ListView(children: [card])), [
        contains('passa da margem direita'),
        contains('prosa curta presa em 680'),
      ]);
      expect(await problems(CntPageScaffold(body: [help])), [
        contains('prosa curta presa em 680'),
      ]);
      expect(await problems(CntPageScaffold(body: [reading])), isEmpty);
      expect(await problems(const SizedBox()), [contains('nenhum card')]);
    },
  );
}
