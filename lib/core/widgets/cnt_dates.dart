part of 'cnt_text_fields.dart';

/// Escreve as barras. Aceita também uma data colada, com outros separadores ou
/// no formato ISO.
class _DateFormatter extends TextInputFormatter {
  const _DateFormatter();

  static final _loose = RegExp(r'^(\d{1,2})[/.\- ](\d{1,2})[/.\- ](\d{4})$');
  static final _iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})');

  static String _mask(String digits) => [
    digits.substring(0, math.min(2, digits.length)),
    if (digits.length > 2) digits.substring(2, math.min(4, digits.length)),
    if (digits.length > 4) digits.substring(4, math.min(8, digits.length)),
  ].join('/');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text.trim();
    TextEditingValue at(String text, [int? offset]) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset ?? text.length),
    );
    if (_iso.firstMatch(raw) case final match?) {
      return at('${match[3]}/${match[2]}/${match[1]}');
    }
    if (_loose.firstMatch(raw) case final match?) {
      return at(
        '${match[1]!.padLeft(2, '0')}/${match[2]!.padLeft(2, '0')}/${match[3]}',
      );
    }
    // "1/" vira "01/": quem digita a barra já terminou o dia ou o mês.
    if (raw.length > oldValue.text.length && raw.endsWith('/')) {
      final parts = raw.split('/')..removeLast();
      if (parts.length < 3 && parts.last.length == 1) {
        parts.last = '0${parts.last}';
        return at('${parts.join('/')}/');
      }
    }
    final notDigit = RegExp(r'\D');
    final digits = raw.replaceAll(notDigit, '');
    final text = _mask(digits);
    final cursor = newValue.selection.end;
    if (cursor < 0 || cursor >= newValue.text.length) return at(text);
    final before = _mask(
      newValue.text.substring(0, cursor).replaceAll(notDigit, ''),
    );
    return at(text, math.min(before.length, text.length));
  }
}

DateTime? _parseDate(String text) {
  if (!RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(text)) return null;
  final [day, month, year] = text.split('/').map(int.parse).toList();
  final date = DateTime(year, month, day);
  return CntFormat.dateBr(date) == text ? date : null;
}

/// Data digitada, colada ou escolhida no calendário.
class CntDateField extends StatefulWidget {
  const CntDateField({
    super.key,
    required this.label,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    this.onCleared,
    this.errorText,
    this.helperText,
    this.enabled = true,
    this.optional = false,
  });

  final String label;
  final DateTime? value;
  final DateTime firstDate, lastDate;

  /// Só recebe datas completas e dentro do período. Nulo deixa o campo como
  /// somente leitura.
  final ValueChanged<DateTime>? onChanged;

  /// O texto deixou de ser uma data válida e [value] não vale mais.
  final VoidCallback? onCleared;
  final String? errorText, helperText;
  final bool enabled, optional;

  @override
  State<CntDateField> createState() => _CntDateFieldState();
}

class _CntDateFieldState extends State<CntDateField> {
  late final _text = TextEditingController(text: _format(widget.value));
  String? _error;

  static String _format(DateTime? date) =>
      date == null ? '' : CntFormat.dateBr(date);

  static DateTime? _day(DateTime? date) =>
      date == null ? null : DateUtils.dateOnly(date);

  bool _inRange(DateTime date) =>
      !date.isBefore(DateUtils.dateOnly(widget.firstDate)) &&
      !date.isAfter(DateUtils.dateOnly(widget.lastDate));

  String? get _problem {
    final date = _parseDate(_text.text);
    return _text.text.isEmpty
        ? null
        : date == null
        ? 'Use uma data válida, como 12/03/2026.'
        : _inRange(date)
        ? null
        : 'Escolha uma data entre ${_format(widget.firstDate)} e '
              '${_format(widget.lastDate)}.';
  }

  @override
  void didUpdateWidget(CntDateField old) {
    super.didUpdateWidget(old);
    final value = _day(widget.value);
    if (value != _day(old.value) && value != _parseDate(_text.text)) {
      _text.text = _format(value);
      _error = null;
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _typed(String text) {
    // Enquanto se digita, só some o erro já mostrado.
    if (_error != null && _problem == null) setState(() => _error = null);
    final date = _parseDate(text);
    if (date != null && _inRange(date)) {
      if (date != _day(widget.value)) widget.onChanged?.call(date);
    } else if (widget.value != null) {
      widget.onCleared?.call();
    }
  }

  Future<void> _pick() async {
    final picked = await showCntCalendar(
      context: context,
      initialDate: _parseDate(_text.text) ?? widget.value ?? DateTime.now(),
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      helpText: widget.label,
      useRootNavigator: false,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _text.text = _format(picked);
      _error = null;
    });
    widget.onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) => CntTextField(
    label: widget.label,
    controller: _text,
    hint: 'dd/mm/aaaa',
    helper: widget.helperText,
    error: widget.errorText ?? _error,
    enabled: widget.enabled,
    optional: widget.optional,
    readOnly: widget.onChanged == null,
    keyboardType: TextInputType.datetime,
    inputFormatters: const [_DateFormatter()],
    onChanged: _typed,
    onBlur: () {
      if (_problem != _error) setState(() => _error = _problem);
    },
    trailing: widget.onChanged == null || !widget.enabled
        ? null
        : _WellAction(
            LucideIcons.calendar,
            'Abrir calendário de ${widget.label}',
            _pick,
          ),
  );
}

/// Período. Nulo de um lado quer dizer sem limite daquele lado.
typedef CntDateSpan = ({DateTime? from, DateTime? to});

/// Atalhos de período e as duas datas, lado a lado a partir de 324 px.
class CntDateRange extends StatelessWidget {
  const CntDateRange({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.today,
  });

  final CntDateSpan value;
  final ValueChanged<CntDateSpan> onChanged;
  final DateTime firstDate, lastDate;

  /// Referência dos atalhos. Padrão: agora.
  final DateTime? today;

  /// O fim antes do início: quem usa também impede de aplicar.
  static bool isValid(CntDateSpan span) =>
      span.from == null || span.to == null || !span.to!.isBefore(span.from!);

  CntDateSpan _span(DateTime from, DateTime to) => (
    from: from.isBefore(firstDate) ? DateUtils.dateOnly(firstDate) : from,
    to: to.isAfter(lastDate) ? DateUtils.dateOnly(lastDate) : to,
  );

  @override
  Widget build(BuildContext context) {
    final now = today ?? DateTime.now();
    final presets = <String, CntDateSpan>{
      'Este mês': _span(
        DateTime(now.year, now.month),
        DateTime(now.year, now.month + 1, 0),
      ),
      'Mês anterior': _span(
        DateTime(now.year, now.month - 1),
        DateTime(now.year, now.month, 0),
      ),
      'Ano': _span(DateTime(now.year), DateTime(now.year, 12, 31)),
      'Tudo': (from: null, to: null),
    };
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: CntSpace.x3,
        children: [
          CntSegmentedTabs<String>(
            expand: box.maxWidth < MediaQuery.textScalerOf(context).scale(450),
            selected: presets.entries
                .where((entry) => entry.value == value)
                .firstOrNull
                ?.key,
            items: [for (final name in presets.keys) (id: name, label: name)],
            onChanged: (name) => onChanged(presets[name]!),
          ),
          CntFieldPair(
            minFieldWidth: 156,
            first: CntDateField(
              label: 'De',
              value: value.from,
              firstDate: firstDate,
              lastDate: lastDate,
              onChanged: (date) => onChanged((from: date, to: value.to)),
              onCleared: () => onChanged((from: null, to: value.to)),
            ),
            second: CntDateField(
              label: 'Até',
              value: value.to,
              firstDate: firstDate,
              lastDate: lastDate,
              errorText: isValid(value)
                  ? null
                  : 'Escolha uma data igual ou posterior à inicial.',
              onChanged: (date) => onChanged((from: value.from, to: date)),
              onCleared: () => onChanged((from: value.from, to: null)),
            ),
          ),
        ],
      ),
    );
  }
}
