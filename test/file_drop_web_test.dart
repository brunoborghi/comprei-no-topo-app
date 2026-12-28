// Na raiz de test pelo mesmo motivo de tradingview_web_lifecycle_test.dart.
@TestOn('chrome')
library;

import 'dart:js_interop';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/file_drop.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_file_drop.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

void main() {
  testWidgets('O navegador entrega à área os bytes do arquivo solto', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final dropped = <DroppedFile>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 400,
              child: CntFileDrop(
                formats: 'CSV',
                onPick: () {},
                onDrop: dropped.add,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Solte o arquivo aqui'), findsOneWidget);

    final bytes = Uint8List.fromList([0, 1, 127, 128, 255, 13, 10]);
    web.DragEvent send(String type, Offset at) {
      final data = web.DataTransfer();
      data.items.add(
        web.File(
          <web.BlobPart>[bytes.toJS].toJS,
          'extrato.csv',
          web.FilePropertyBag(type: 'text/csv'),
        ),
      );
      final event = web.DragEvent(
        type,
        web.DragEventInit(
          bubbles: true,
          cancelable: true,
          clientX: at.dx.round(),
          clientY: at.dy.round(),
          dataTransfer: data,
        ),
      );
      web.document.body!.dispatchEvent(event);
      return event;
    }

    final area = tester.getRect(find.byType(CntFileDrop));
    // Fora da área, o navegador não abre o arquivo e nada chega.
    final outside = send('drop', area.bottomRight + const Offset(40, 40));
    expect(outside.defaultPrevented, isTrue);
    expect(dropped, isEmpty);

    send('dragover', area.center);
    send('drop', area.center);
    expect(dropped.single.name, 'extrato.csv');
    expect(dropped.single.size, bytes.length);
    final read = await tester.runAsync(dropped.single.read);
    expect(read, bytes);

    // Fora da tela, a área deixa de escutar.
    await tester.pumpWidget(const SizedBox.shrink());
    expect(send('drop', area.center).defaultPrevented, isFalse);
    expect(dropped, hasLength(1));
    debugDefaultTargetPlatformOverride = null;
  });
}
