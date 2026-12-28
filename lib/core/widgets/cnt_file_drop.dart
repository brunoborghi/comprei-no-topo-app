import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/file_drop.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Situação do arquivo em [CntFileDrop].
sealed class CntFileStatus {
  const CntFileStatus();
}

class CntFileIdle extends CntFileStatus {
  const CntFileIdle();
}

class CntFileReading extends CntFileStatus {
  const CntFileReading(this.name, {this.progress});
  final String name;

  /// De 0 a 1. Nulo quando não se sabe quanto falta.
  final double? progress;
}

class CntFileReady extends CntFileStatus {
  const CntFileReady(this.name, {required this.size});
  final String name;

  /// Em bytes.
  final int size;
}

class CntFileFailed extends CntFileStatus {
  const CntFileFailed(this.message);

  /// O motivo e o que fazer.
  final String message;
}

/// Escolha de um arquivo, com arraste no navegador do computador. No celular,
/// em repouso, é só o botão. Quem usa confere o formato nos dois caminhos.
class CntFileDrop extends StatefulWidget {
  const CntFileDrop({
    super.key,
    required this.formats,
    required this.onPick,
    this.onDrop,
    this.status = const CntFileIdle(),
    this.canDrop,
  });

  /// Formatos aceitos, como "CSV, XLSX ou JSON".
  final String formats;

  /// Abre o seletor. Nulo desabilita também o arraste.
  final VoidCallback? onPick;

  /// Nulo mostra só o botão.
  final ValueChanged<DroppedFile>? onDrop;
  final CntFileStatus status;

  /// Padrão: navegador do computador.
  final bool? canDrop;

  @override
  State<CntFileDrop> createState() => _CntFileDropState();
}

class _CntFileDropState extends State<CntFileDrop> {
  VoidCallback? _stop;
  bool _over = false;

  bool get _drops =>
      widget.onDrop != null &&
      widget.onPick != null &&
      (widget.canDrop ?? canDropFiles);

  bool _contains(Offset position) {
    final box = context.findRenderObject();
    return widget.status is! CntFileReading &&
        // Coberto por outra camada, não recebe.
        (ModalRoute.of(context)?.isCurrent ?? true) &&
        box is RenderBox &&
        box.hasSize &&
        (Offset.zero & box.size).contains(box.globalToLocal(position));
  }

  void _listen() {
    if (_drops == (_stop != null)) return;
    if (!_drops) {
      _stop!();
      _stop = null;
      _over = false;
      return;
    }
    _stop = listenFileDrop(
      contains: _contains,
      onHover: (over) {
        if (mounted && over != _over) setState(() => _over = over);
      },
      onDrop: (file) => widget.onDrop?.call(file),
    );
  }

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(CntFileDrop old) {
    super.didUpdateWidget(old);
    _listen();
  }

  @override
  void dispose() {
    _stop?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final status = widget.status;
    final formats = Text(
      widget.formats,
      style: t.caption,
      textAlign: TextAlign.center,
    );
    Widget pick(String label) =>
        CntButton.secondary(label: label, onPressed: widget.onPick);

    if (status is CntFileIdle && !_drops) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: CntSpace.x1,
        children: [
          CntButton.secondary(
            label: 'Escolher arquivo',
            icon: LucideIcons.upload,
            expand: true,
            onPressed: widget.onPick,
          ),
          formats,
        ],
      );
    }

    Widget name(String text) => Text(
      text,
      style: t.bodyStrong,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    Widget icon(IconData data, Color color) =>
        Icon(data, size: CntSize.iconLg, color: color);

    return CustomPaint(
      foregroundPainter: _DashedBorder(
        color: _over
            ? c.primary
            : status is CntFileFailed
            ? c.negative
            : c.borderControl,
        width: _over ? CntStroke.emphasis : CntStroke.hairline,
      ),
      child: AnimatedContainer(
        duration: CntMotion.of(context).fast,
        curve: CntMotion.standard,
        width: double.infinity,
        padding: const EdgeInsets.all(CntSpace.x6),
        decoration: CntShape.box(
          color: _over ? c.primarySoft : null,
          radius: CntRadius.cards,
        ),
        child: Semantics(
          container: true,
          liveRegion: status is! CntFileIdle,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: CntSpace.x2,
            children: switch (status) {
              CntFileIdle() => [
                icon(LucideIcons.upload, _over ? c.primary : c.textSecondary),
                Text(
                  'Solte o arquivo aqui',
                  style: t.bodyStrong,
                  textAlign: TextAlign.center,
                ),
                formats,
                pick('Escolher arquivo'),
              ],
              CntFileReading(name: final file, :final progress) => [
                name(file),
                CntProgress(progress, label: 'Lendo o arquivo'),
                ExcludeSemantics(
                  child: Text('Lendo o arquivo', style: t.caption),
                ),
              ],
              CntFileReady(name: final file, :final size) => [
                icon(LucideIcons.fileCheck, c.positive),
                name(file),
                Text(CntFormat.fileSize(size), style: t.caption),
                pick('Trocar'),
              ],
              CntFileFailed(:final message) => [
                icon(LucideIcons.circleAlert, c.negative),
                Text(
                  message,
                  style: t.body.copyWith(color: c.negative),
                  textAlign: TextAlign.center,
                ),
                pick('Tentar outro arquivo'),
              ],
            },
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color, required this.width});
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRSuperellipse(
        CntRadius.cards.toRSuperellipse(Offset.zero & size).deflate(width / 2),
      );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    for (final metric in outline.computeMetrics()) {
      const dash = CntSpace.x1_5, step = dash + CntSpace.x1;
      for (var at = 0.0; at < metric.length; at += step) {
        canvas.drawPath(metric.extractPath(at, at + dash), stroke);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) =>
      old.color != color || old.width != width;
}
