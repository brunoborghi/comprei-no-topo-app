import 'dart:async';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_calendar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'cnt_dates.dart';

/// Ação dentro de um poço. No celular o poço tem 48 px e cabe o alvo inteiro.
class _WellAction extends StatelessWidget {
  const _WellAction(this.icon, this.tooltip, this.onPressed);

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => CntIconButton(
    icon: icon,
    tooltip: tooltip,
    size: CntControlSize.sm,
    tight: CntFieldWell.heightOf(context) < CntSize.controlLg,
    onPressed: onPressed,
  );
}

/// Campo de texto de uma linha, com rótulo, ajuda e erro.
class CntTextField extends StatefulWidget {
  const CntTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.error,
    this.prefix,
    this.suffix,
    this.leading,
    this.trailing,
    this.clearable = false,
    this.sensitive = false,
    this.optional = false,
    this.readOnly = false,
    this.enabled = true,
    this.labelVisible = true,
    this.reserveMessage = true,
    this.keyboardType,
    this.textInputAction,
    this.textAlign = TextAlign.start,
    this.minLines,
    this.maxLines = 1,
    this.autocorrect = true,
    this.inputFormatters,
    this.autofillHints,
    this.autofocus = false,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.onBlur,
  }) : assert(maxLines == 1 || !sensitive);

  final String label;
  final TextEditingController? controller;

  /// Exemplo dentro do campo. Não substitui [label].
  final String? hint;
  final String? helper;

  /// Diz o que fazer: "Informe um valor maior que zero".
  final String? error;

  /// Unidade antes e depois do texto.
  final String? prefix, suffix;
  final Widget? leading, trailing;

  /// Mostra "Limpar" quando há texto.
  final bool clearable;

  /// Esconde o texto e mostra o botão de ver.
  final bool sensitive;
  final bool optional, readOnly, enabled, labelVisible;

  /// Guarda a linha da mensagem mesmo sem ajuda nem erro.
  final bool reserveMessage;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextAlign textAlign;

  /// Acima de uma linha, o campo cresce até [maxLines] e depois rola.
  final int? minLines;
  final int maxLines;

  /// Falso para texto que não é prosa, como o de um formulário oficial.
  final bool autocorrect;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final bool autofocus;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged, onSubmitted;

  /// Momento de validar.
  final VoidCallback? onBlur;

  @override
  State<CntTextField> createState() => _CntTextFieldState();
}

class _CntTextFieldState extends State<CntTextField> {
  TextEditingController? _own;
  bool _hidden = true;

  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editable = widget.enabled && !widget.readOnly;
    final actions = widget.clearable || widget.sensitive;
    return CntFieldWell(
      label: widget.label,
      labelVisible: widget.labelVisible,
      optional: widget.optional,
      reserveMessage: widget.reserveMessage,
      helperText: widget.helper,
      errorText: widget.error,
      prefixText: widget.prefix,
      suffixText: widget.suffix,
      readOnly: widget.readOnly,
      enabled: widget.enabled,
      onBlur: widget.onBlur,
      padding: EdgeInsets.only(
        left: CntSpace.x3,
        right: actions || widget.trailing != null ? CntSpace.x1 : CntSpace.x3,
      ),
      leading: widget.leading,
      trailing: !actions
          ? widget.trailing
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.clearable && editable)
                  ValueListenableBuilder(
                    valueListenable: _text,
                    builder: (context, value, _) => value.text.isEmpty
                        ? const SizedBox.shrink()
                        : _WellAction(
                            LucideIcons.x,
                            'Limpar ${widget.label}',
                            () {
                              _text.clear();
                              widget.onChanged?.call('');
                            },
                          ),
                  ),
                if (widget.sensitive)
                  _WellAction(
                    _hidden ? LucideIcons.eye : LucideIcons.eyeOff,
                    '${_hidden ? 'Mostrar' : 'Ocultar'} ${widget.label}',
                    widget.enabled
                        ? () => setState(() => _hidden = !_hidden)
                        : null,
                  ),
                ?widget.trailing,
              ],
            ),
      child: TextField(
        controller: _text,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        readOnly: widget.readOnly,
        enabled: widget.enabled,
        obscureText: widget.sensitive && _hidden,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textAlign: widget.textAlign,
        minLines: widget.minLines,
        maxLines: widget.maxLines,
        autocorrect: widget.autocorrect,
        enableSuggestions: widget.autocorrect,
        inputFormatters: widget.inputFormatters,
        autofillHints: widget.autofillHints,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style: context.cntText.body,
        decoration: CntFieldWell.innerDecoration(
          context,
          hintText: widget.hint,
        ),
      ),
    );
  }
}

enum CntNumberKind {
  /// Duas casas e milhar com ponto.
  money(2),
  percent(2),

  /// Até oito casas, para cripto.
  quantity(8),
  integer(0);

  const CntNumberKind(this.decimals);
  final int decimals;

  String format(double value) =>
      (this == quantity
              ? CntFormat.quantity(value)
              : CntFormat.decimal(value, decimals: decimals))
          .replaceFirst('-', '−');
}

/// Lê um número colado, em português ou em inglês. O último separador é o
/// decimal quando há os dois. Um ponto sozinho antes de três dígitos separa
/// milhar ("1.234"), a não ser depois de zero ("0.125").
double? parsePastedNumber(String raw) {
  var text = raw
      .replaceAll(RegExp(r'US\$|R\$|[%\s\u00A0\u2009\u202F]'), '')
      .replaceFirst('−', '-');
  if (!RegExp(r'^-?[\d.,]*\d[\d.,]*$').hasMatch(text)) return null;
  final comma = text.lastIndexOf(','), dot = text.lastIndexOf('.');
  final String decimal;
  if (comma >= 0 && dot >= 0) {
    decimal = comma > dot ? ',' : '.';
  } else if (comma >= 0) {
    decimal = ','.allMatches(text).length == 1 ? ',' : '';
  } else {
    decimal = RegExp(r'^-?[1-9]\d{0,2}(\.\d{3})+$').hasMatch(text) ? '' : '.';
  }
  final cut = decimal.isEmpty ? -1 : text.lastIndexOf(decimal);
  String digits(String part) => part.replaceAll(RegExp('[.,]'), '');
  text = cut < 0
      ? digits(text)
      : '${digits(text.substring(0, cut))}.${digits(text.substring(cut + 1))}';
  return double.tryParse(text.endsWith('.') ? '${text}0' : text);
}

/// Aceita só o que forma um número. Vírgula e ponto digitados viram a vírgula
/// decimal; um valor colado é lido por [parsePastedNumber]. Um ponto digitado
/// volta a ser milhar quando a digitação seguinte mostra isso, como em
/// "1.250,50".
class _NumberFormatter extends TextInputFormatter {
  _NumberFormatter(
    this.decimals, {
    required bool signed,
    this.dotIsDecimal = false,
  }) : _shape = RegExp(
         '^${signed ? '−?' : ''}\\d*${decimals > 0 ? '(,\\d{0,$decimals})?' : ''}\$',
       );

  final int decimals;
  final RegExp _shape;

  /// Num valor colado, o ponto sozinho é sempre decimal: "12.346" num campo de
  /// muitas casas não é doze mil.
  final bool dotIsDecimal;
  static final _dotDecimal = RegExp(r'^\d+\.\d+$');

  /// A vírgula no texto veio da tecla de ponto.
  bool _dotted = false;

  /// Parte inteira já lida com ponto de milhar.
  String _whole = '';

  static final _group = RegExp(r'^−?[1-9]\d{0,2},\d{3}$');
  bool _grouped(String text) =>
      _group.hasMatch(text) ||
      (_whole.isNotEmpty &&
          text.startsWith('$_whole,') &&
          text.length == _whole.length + 4);

  /// Meio centavo vai para o par, como no registro. As casas que o número não
  /// tem não aparecem: 123456,789 com doze casas não traz o resto do binário.
  static String plain(double value, int decimals) {
    var text = value.toString();
    final cut = text.contains('e') || !text.contains('.')
        ? null
        : text.length - text.indexOf('.') - 1 - decimals;
    if (cut == 1 && text.endsWith('5')) {
      final kept = double.parse(
        text.substring(0, text.length - (decimals == 0 ? 2 : 1)),
      );
      final digit = text.codeUnitAt(text.length - (decimals == 0 ? 3 : 2));
      final step = digit.isEven ? 0 : math.pow(10, -decimals) * value.sign;
      text = (kept + step).toStringAsFixed(decimals);
    } else if (cut == null || cut > 0) {
      text = value.toStringAsFixed(decimals);
    }
    if (text.contains('.')) text = text.replaceFirst(RegExp(r'\.?0+$'), '');
    return text.replaceFirst('.', ',').replaceFirst('-', '−');
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final before = oldValue.text, after = newValue.text;
    if (!before.contains(',')) _dotted = false;
    if (!before.startsWith(_whole)) _whole = '';
    final most = math.min(before.length, after.length);
    var start = 0, end = 0;
    while (start < most && before[start] == after[start]) {
      start++;
    }
    while (end < most - start &&
        before[before.length - 1 - end] == after[after.length - 1 - end]) {
      end++;
    }
    var added = after.substring(start, after.length - end);
    if (added.length > 1) {
      // Um valor inteiro por cima de outro pode começar igual ao anterior.
      final number = dotIsDecimal && _dotDecimal.hasMatch(after)
          ? double.tryParse(after)
          : parsePastedNumber(after);
      if (number != null) {
        final text = plain(number, decimals);
        return _shape.hasMatch(text)
            ? TextEditingValue(
                text: text,
                selection: TextSelection.collapsed(
                  offset: math.max(0, text.length - end),
                ),
              )
            : oldValue;
      }
      final value = parsePastedNumber(added);
      if (value == null) return oldValue;
      added = plain(value, decimals);
    } else {
      if (added == '.' && !before.contains(',')) _dotted = true;
      added = added.replaceFirst('.', ',').replaceFirst('-', '−');
    }
    final text =
        before.substring(0, start) +
        added +
        after.substring(after.length - end);
    if (_dotted && end == 0 && added.length == 1) {
      final next = added == ',' && _grouped(before)
          ? before
          : decimals < 3 && _grouped(text)
          ? text
          : null;
      if (next != null) {
        _whole = next.replaceFirst(',', '');
        final whole = _whole + (added == ',' ? ',' : '');
        _dotted = added == ',' && after.endsWith('.');
        return TextEditingValue(
          text: whole,
          selection: TextSelection.collapsed(offset: whole.length),
        );
      }
    }
    if (!_shape.hasMatch(text)) return oldValue;
    return TextEditingValue(
      text: text,
      selection: added.isEmpty
          ? newValue.selection
          : TextSelection.collapsed(offset: start + added.length),
    );
  }
}

/// Campo de dinheiro, percentual e quantidade. Alinha à direita e formata ao
/// sair. As setas somam um passo e, com Shift, dez.
class CntNumberField extends StatefulWidget {
  const CntNumberField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.kind = CntNumberKind.money,
    this.currency = 'R\$',
    this.step = 1,
    this.decimals,
    this.stepper = false,
    this.min = 0,
    this.max,
    this.hint,
    this.helper,
    this.error,
    this.suffix,
    this.optional = false,
    this.readOnly = false,
    this.enabled = true,
    this.labelVisible = true,
    this.reserveMessage = true,
    this.textInputAction,
    this.focusNode,
    this.onSubmitted,
    this.onBlur,
  });

  final String label;

  /// Nulo quando o campo está vazio.
  final double? value;

  /// Chamado a cada tecla. O cálculo pesado fica em [onBlur].
  final ValueChanged<double?>? onChanged;
  final CntNumberKind kind;

  /// "R$" ou "US$", só em [CntNumberKind.money].
  final String currency;
  final double step;

  /// Máximo de casas. Padrão: as de [kind]. O dinheiro mostra ao menos duas.
  final int? decimals;

  /// Botões de menos e mais dentro do poço.
  final bool stepper;

  /// Limites do passo. O valor digitado não é cortado: quem usa valida. Com
  /// [min] negativo ou nulo, o campo aceita sinal.
  final double? min, max;
  final String? hint, helper, error;

  /// Padrão: "%" em [CntNumberKind.percent].
  final String? suffix;
  final bool optional, readOnly, enabled, labelVisible, reserveMessage;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final VoidCallback? onSubmitted, onBlur;

  @override
  State<CntNumberField> createState() => _CntNumberFieldState();
}

class _CntNumberFieldState extends State<CntNumberField> {
  late final _text = TextEditingController(text: _formatted(widget.value));
  late final _own = FocusNode();
  late FocusNode _node = widget.focusNode ?? _own;

  int get _decimals => widget.decimals ?? widget.kind.decimals;
  late var _formatter = _newFormatter();
  _NumberFormatter _newFormatter() => _NumberFormatter(
    _decimals,
    signed: _signed,
    dotIsDecimal: (widget.decimals ?? 0) > 2,
  );

  bool get _signed => widget.min == null || widget.min! < 0;
  bool get _editable =>
      widget.enabled && !widget.readOnly && widget.onChanged != null;

  /// O texto só tem ponto de milhar e vírgula decimal, então a leitura é exata.
  double? get _typed => double.tryParse(
    _text.text
        .replaceAll('.', '')
        .replaceFirst(RegExp(r',$'), '')
        .replaceFirst(',', '.')
        .replaceFirst('−', '-'),
  );

  String _formatted(double? value) {
    if (value == null) return '';
    if (widget.decimals == null) return widget.kind.format(value);
    final parts = _NumberFormatter.plain(value, _decimals).split(',');
    final least = widget.kind == CntNumberKind.quantity
        ? 0
        : math.min(_decimals, widget.kind.decimals);
    final rest = (parts.length > 1 ? parts.last : '').padRight(least, '0');
    final whole = parts.first.replaceAllMapped(
      RegExp(r'\d(?=(\d{3})+$)'),
      (match) => '${match[0]}.',
    );
    return rest.isEmpty ? whole : '$whole,$rest';
  }

  @override
  void initState() {
    super.initState();
    _node.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(CntNumberField old) {
    super.didUpdateWidget(old);
    final node = widget.focusNode ?? _own;
    if (node != _node) {
      _node.removeListener(_onFocus);
      _node = node..addListener(_onFocus);
    }
    if (_decimals != _formatter.decimals || widget.min != old.min) {
      _formatter = _newFormatter();
    }
    if (widget.value != _typed) {
      _write(widget.value);
    } else if ((widget.kind != old.kind || widget.decimals != old.decimals) &&
        !_node.hasFocus) {
      _text.text = _formatted(widget.value);
    }
  }

  @override
  void dispose() {
    _node.removeListener(_onFocus);
    _own.dispose();
    _text.dispose();
    super.dispose();
  }

  void _write(double? value) {
    final text = value == null
        ? ''
        : _node.hasFocus
        ? _NumberFormatter.plain(value, _decimals)
        : _formatted(value);
    if (text == _text.text) return;
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _onFocus() {
    if (!_editable) return;
    if (_node.hasFocus) {
      // Sem o ponto de milhar, a edição não esbarra na pontuação.
      final text = _text.text;
      if (text.contains('.')) _text.text = text.replaceAll('.', '');
    } else {
      _write(_typed);
    }
  }

  void _add(int steps) {
    final next = ((_typed ?? 0) + widget.step * steps).clamp(
      widget.min ?? double.negativeInfinity,
      widget.max ?? double.infinity,
    );
    final value = double.parse(next.toStringAsFixed(_decimals));
    if (value == _typed) return;
    CntHaptics.selection();
    _write(value);
    widget.onChanged!(value);
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final field = CntTextField(
      label: widget.label,
      controller: _text,
      focusNode: _node,
      hint: widget.hint,
      helper: widget.helper,
      error: widget.error,
      prefix: kind == CntNumberKind.money ? widget.currency : null,
      suffix: widget.suffix ?? (kind == CntNumberKind.percent ? '%' : null),
      optional: widget.optional,
      readOnly: widget.readOnly,
      enabled: widget.enabled && (widget.readOnly || widget.onChanged != null),
      labelVisible: widget.labelVisible,
      reserveMessage: widget.reserveMessage,
      textAlign: TextAlign.end,
      textInputAction: widget.textInputAction,
      keyboardType: TextInputType.numberWithOptions(
        decimal: _decimals > 0,
        signed: _signed,
      ),
      inputFormatters: [_formatter],
      onChanged: (_) => widget.onChanged?.call(_typed),
      onSubmitted: (_) => widget.onSubmitted?.call(),
      onBlur: widget.onBlur,
      trailing: !widget.stepper
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _WellAction(
                  LucideIcons.minus,
                  'Diminuir ${widget.label}',
                  _editable ? () => _add(-1) : null,
                ),
                _WellAction(
                  LucideIcons.plus,
                  'Aumentar ${widget.label}',
                  _editable ? () => _add(1) : null,
                ),
              ],
            ),
    );
    if (!_editable) return field;
    return CallbackShortcuts(
      bindings: {
        for (final (key, sign) in [
          (LogicalKeyboardKey.arrowUp, 1),
          (LogicalKeyboardKey.arrowDown, -1),
        ]) ...{
          SingleActivator(key): () => _add(sign),
          SingleActivator(key, shift: true): () => _add(sign * 10),
        },
      },
      child: field,
    );
  }
}

/// Busca. [onSearch] espera a digitação parar; enviar e limpar valem na hora.
class CntSearchField extends StatefulWidget {
  const CntSearchField({
    super.key,
    required this.hint,
    this.label,
    this.labelVisible = false,
    this.helper,
    this.error,
    this.wrapWell,
    this.keepFocus = false,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    this.loading = false,
    this.shortcut,
    this.trailing,
    this.onChanged,
    this.onSearch,
    this.onSubmitted,
  }) : _command = false;

  /// Sem poço nem borda, no papel `command`: o campo que ocupa o topo de uma
  /// camada, como a barra de comandos. A camada desenha o limite.
  const CntSearchField.command({
    super.key,
    required this.hint,
    this.label,
    this.keepFocus = false,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.onChanged,
    this.onSearch,
    this.onSubmitted,
  }) : _command = true,
       labelVisible = false,
       helper = null,
       error = null,
       wrapWell = null,
       enabled = true,
       loading = false,
       shortcut = null,
       trailing = null;

  final bool _command;
  final String hint;

  /// Nome no leitor de tela. Padrão: [hint].
  final String? label;
  final bool labelVisible;
  final String? helper, error;

  /// Âncora de uma lista. Ver [CntFieldWell.wrapWell].
  final Widget Function(Widget well)? wrapWell;

  /// Enviar não tira o foco do campo.
  final bool keepFocus;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus, enabled;

  /// Troca a lupa pelo arco de espera.
  final bool loading;

  /// Tecla que leva até aqui, mostrada com o campo vazio.
  final Widget? shortcut;
  final Widget? trailing;
  final ValueChanged<String>? onChanged, onSearch, onSubmitted;

  @override
  State<CntSearchField> createState() => _CntSearchFieldState();
}

class _CntSearchFieldState extends State<CntSearchField> {
  TextEditingController? _own;
  Timer? _wait;

  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _wait?.cancel();
    _own?.dispose();
    super.dispose();
  }

  void _changed(String text) {
    widget.onChanged?.call(text);
    _wait?.cancel();
    if (widget.onSearch == null) return;
    if (text.trim().isEmpty) {
      widget.onSearch!('');
    } else {
      _wait = Timer(
        CntMotion.debounce,
        () => widget.onSearch?.call(_text.text.trim()),
      );
    }
  }

  void _submitted(String text) {
    _wait?.cancel();
    widget.onSearch?.call(text.trim());
    widget.onSubmitted?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    if (widget._command) return _bare(context);
    return CntFieldWell(
      label: widget.label ?? widget.hint,
      labelVisible: widget.labelVisible,
      helperText: widget.helper,
      errorText: widget.error,
      wrapWell: widget.wrapWell,
      enabled: widget.enabled,
      padding: const EdgeInsets.only(left: CntSpace.x3, right: CntSpace.x1),
      leading: SizedBox.square(
        dimension: CntSize.iconSm,
        child: widget.loading
            ? CntSpinner(size: CntSize.iconSm, color: c.textTertiary)
            : Icon(
                LucideIcons.search,
                size: CntSize.iconSm,
                color: c.textTertiary,
              ),
      ),
      trailing: ValueListenableBuilder(
        valueListenable: _text,
        builder: (context, value, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (value.text.isNotEmpty && widget.enabled)
              _WellAction(LucideIcons.x, 'Limpar busca', () {
                _text.clear();
                _changed('');
              })
            else if (widget.shortcut != null)
              Padding(
                padding: const EdgeInsets.only(right: CntSpace.x1),
                child: ExcludeSemantics(child: widget.shortcut),
              ),
            ?widget.trailing,
          ],
        ),
      ),
      child: _input(
        context.cntText.body,
        CntFieldWell.innerDecoration(context, hintText: widget.hint),
      ),
    );
  }

  static const _commandHeight = 52.0;

  Widget _bare(BuildContext context) {
    final c = context.cnt, style = context.cntText.command;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _commandHeight),
      child: Row(
        children: [
          Icon(
            LucideIcons.search,
            size: CntSize.iconLg,
            color: c.textSecondary,
          ),
          const SizedBox(width: CntSpace.x3),
          Expanded(
            child: Semantics(
              label: widget.label ?? widget.hint,
              child: _input(
                style,
                CntFieldWell.innerDecoration(
                  context,
                  hintText: widget.hint,
                ).copyWith(
                  hintMaxLines: 1,
                  hintStyle: style.copyWith(color: c.textSecondary),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: CntSpace.x3,
                  ),
                ),
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: _text,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : CntIconButton(
                    icon: LucideIcons.circleX,
                    tooltip: 'Limpar busca',
                    onPressed: () {
                      _text.clear();
                      _changed('');
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _input(TextStyle style, InputDecoration decoration) => TextField(
    controller: _text,
    focusNode: widget.focusNode,
    autofocus: widget.autofocus,
    enabled: widget.enabled,
    textInputAction: TextInputAction.search,
    // Sem folga em cima: ao digitar, a página não rola sob o dedo que vai ao
    // botão de limpar.
    scrollPadding: const EdgeInsets.only(bottom: CntSpace.x5),
    style: style,
    decoration: decoration,
    onChanged: _changed,
    onSubmitted: _submitted,
    onEditingComplete: widget.keepFocus ? () {} : null,
  );
}
