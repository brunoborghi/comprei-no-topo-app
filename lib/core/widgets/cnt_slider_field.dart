import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:material_ui/material_ui.dart';

/// Deslizante com rótulo e valor. O valor acompanha o dedo sem reconstruir a
/// tela; o cálculo roda em [onChangeEnd].
class CntSliderField extends StatefulWidget {
  const CntSliderField({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChangeEnd,
    this.onChanged,
    this.divisions,
    this.help,
    this.minLabel,
    this.maxLabel,
    this.reference,
    this.editable = false,
    this.kind = CntNumberKind.percent,
    this.onCanvas = false,
  });

  final String label;
  final double value, min, max;

  /// Texto do valor, na tela e no leitor de tela.
  final String Function(double value) format;

  /// Nulo deixa o campo desabilitado.
  final ValueChanged<double>? onChangeEnd;

  /// A cada movimento. Só para o que não calcula.
  final ValueChanged<double>? onChanged;
  final int? divisions;

  /// Ao lado do rótulo, como um `CntTermHelpButton`.
  final Widget? help;

  /// Nas pontas do trilho.
  final String? minLabel, maxLabel;
  final double? reference;

  /// Troca o valor por um campo do tipo [kind], para o número exato.
  final bool editable;
  final CntNumberKind kind;
  final bool onCanvas;

  @override
  State<CntSliderField> createState() => _CntSliderFieldState();
}

class _CntSliderFieldState extends State<CntSliderField> {
  /// Cabe "R$ 1.000.000" sem cortar.
  static const _fieldWidth = 120.0;

  double? _draft;
  bool _dragging = false;

  /// Último valor calculado. Enviar também tira o foco, e não calcula de novo.
  late double _sent = widget.value;

  double get _value => _draft ?? widget.value;

  @override
  void didUpdateWidget(CntSliderField old) {
    super.didUpdateWidget(old);
    // Fora do arraste e da digitação, vale o que a tela mandar.
    if (widget.value == old.value) return;
    _sent = widget.value;
    if (!_dragging) _draft = null;
  }

  void _commit(double value) {
    final next = value.clamp(widget.min, widget.max);
    setState(() {
      _dragging = false;
      _draft = next;
    });
    if (next == _sent) return;
    _sent = next;
    widget.onChangeEnd?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final enabled = widget.onChangeEnd != null;
    final edges = t.caption;
    Widget dim(Widget child) =>
        enabled ? child : Opacity(opacity: CntOpacity.disabled, child: child);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        dim(
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: CntSpace.x3,
            runSpacing: CntSpace.x1,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: ExcludeSemantics(
                      child: Text(widget.label, style: t.label),
                    ),
                  ),
                  ?widget.help,
                ],
              ),
              if (widget.editable)
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(_fieldWidth),
                  child: CntNumberField(
                    label: widget.label,
                    labelVisible: false,
                    reserveMessage: false,
                    kind: widget.kind,
                    min: widget.min,
                    max: widget.max,
                    value: _value,
                    enabled: enabled,
                    onChanged: (value) => _draft = value ?? widget.value,
                    onSubmitted: () => _commit(_value),
                    onBlur: () => _commit(_value),
                  ),
                )
              else
                ExcludeSemantics(
                  child: Text(
                    widget.format(_value),
                    style: t.bodyStrong.copyWith(
                      color: _dragging ? c.primary : null,
                    ),
                  ),
                ),
            ],
          ),
        ),
        MergeSemantics(
          child: Semantics(
            label: widget.label,
            child: CntSlider(
              value: _value,
              min: widget.min,
              max: widget.max,
              divisions: widget.divisions,
              reference: widget.reference,
              onCanvas: widget.onCanvas,
              semanticFormatterCallback: widget.format,
              onChangeStart: (_) => setState(() => _dragging = true),
              onChanged: !enabled
                  ? null
                  : (value) {
                      setState(() => _draft = value);
                      widget.onChanged?.call(value);
                    },
              onChangeEnd: _commit,
            ),
          ),
        ),
        if (widget.minLabel != null || widget.maxLabel != null)
          dim(
            ExcludeSemantics(
              child: Padding(
                // O recuo do trilho, para os textos ficarem sob as pontas.
                padding: const EdgeInsets.symmetric(horizontal: CntSpace.x4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: CntSpace.x2,
                  children: [
                    Flexible(child: Text(widget.minLabel ?? '', style: edges)),
                    Flexible(
                      child: Text(
                        widget.maxLabel ?? '',
                        style: edges,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
