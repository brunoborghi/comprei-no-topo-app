import 'dart:js_interop';
import 'dart:ui' show Offset;

import 'package:comprei_no_topo_app/core/utils/file_drop.dart';
import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

/// Celular e tablet abrem o seletor de arquivos.
bool get canDropFiles => switch (defaultTargetPlatform) {
  TargetPlatform.android || TargetPlatform.iOS => false,
  _ => true,
};

/// Escuta a página inteira: sem isso, soltar fora da área faria o navegador
/// abrir o arquivo no lugar do app. A função devolvida encerra a escuta.
VoidCallback listenFileDrop({
  required DropArea contains,
  required ValueChanged<bool> onHover,
  required ValueChanged<DroppedFile> onDrop,
}) {
  bool hasFile(web.DragEvent event) =>
      event.dataTransfer?.types.toDart.any((type) => type.toDart == 'Files') ??
      false;
  bool inside(web.DragEvent event) =>
      contains(Offset(event.clientX.toDouble(), event.clientY.toDouble()));

  final over = (web.DragEvent event) {
    if (!hasFile(event)) return;
    event.preventDefault();
    final on = inside(event);
    event.dataTransfer!.dropEffect = on ? 'copy' : 'none';
    onHover(on);
  }.toJS;
  final leave = (web.DragEvent event) {
    // Sem destino, o ponteiro saiu da janela.
    if (event.relatedTarget == null) onHover(false);
  }.toJS;
  final drop = (web.DragEvent event) {
    if (!hasFile(event)) return;
    event.preventDefault();
    onHover(false);
    final file = event.dataTransfer!.files.item(0);
    if (file == null || !inside(event)) return;
    onDrop(
      DroppedFile(
        name: file.name,
        size: file.size,
        read: () async =>
            (await file.arrayBuffer().toDart).toDart.asUint8List(),
      ),
    );
  }.toJS;

  web.window
    ..addEventListener('dragover', over)
    ..addEventListener('dragleave', leave)
    ..addEventListener('drop', drop);
  return () => web.window
    ..removeEventListener('dragover', over)
    ..removeEventListener('dragleave', leave)
    ..removeEventListener('drop', drop);
}
