import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_share_card.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// O cartão de [year] em PNG. É desenhado por um quadro à esquerda da tela, sem
/// aparecer nem para o leitor de tela.
Future<Uint8List> journeyShareImage(
  BuildContext context,
  JourneyYearView year,
) async {
  final boundary = GlobalKey();
  final entry = OverlayEntry(
    builder: (_) => Positioned(
      left: -JourneyShareCard.size.width,
      top: 0,
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: RepaintBoundary(
            key: boundary,
            child: Material(
              type: MaterialType.transparency,
              child: JourneyShareCard(year),
            ),
          ),
        ),
      ),
    ),
  );
  Overlay.of(context, rootOverlay: true).insert(entry);
  try {
    await WidgetsBinding.instance.endOfFrame;
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: JourneyShareCard.pixelRatio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } finally {
    entry
      ..remove()
      ..dispose();
  }
}
