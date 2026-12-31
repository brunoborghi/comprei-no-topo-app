import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_menu.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Escolha de um dia, sem hora. Nulo ao cancelar.
///
/// Um [initialDate] fora do período abre no limite mais próximo, e o valor de
/// quem chama só muda se a pessoa confirmar.
Future<DateTime?> showCntCalendar({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  required String helpText,
  String confirmText = 'Selecionar',
  bool useRootNavigator = true,
}) {
  // Sem espera: os nomes em português já estão no app.
  initializeDateFormatting(_locale);
  final first = DateUtils.dateOnly(firstDate);
  final last = DateUtils.dateOnly(lastDate);
  assert(!last.isBefore(first), 'O período termina antes de começar.');
  return showCntDialog<DateTime>(
    context: context,
    useRootNavigator: useRootNavigator,
    builder: (_) => _Calendar(
      initial: _within(DateUtils.dateOnly(initialDate), first, last),
      first: first,
      last: last,
      title: helpText,
      confirmLabel: confirmText,
    ),
  );
}

const _locale = 'pt_BR';
const _weekDays = DateTime.daysPerWeek;

/// Semanas que um mês pode tocar. A grade tem sempre a altura delas, para o
/// diálogo não mudar de tamanho ao passar de mês.
const _weeks = 6;
const _yearColumns = 3;

DateTime _within(DateTime day, DateTime first, DateTime last) =>
    day.isBefore(first)
    ? first
    : day.isAfter(last)
    ? last
    : day;

/// Meses contados desde o ano zero: a posição de um mês na fila que desliza.
int _monthOf(DateTime day) => day.year * 12 + day.month - 1;
DateTime _firstOf(int month) => DateTime(month ~/ 12, month % 12 + 1);

/// O dia [day] do mês, ou o último, se o mês for mais curto.
DateTime _dayIn(int month, int day) {
  final DateTime(:year, month: number) = _firstOf(month);
  return DateTime(
    year,
    number,
    math.min(day, DateUtils.getDaysInMonth(year, number)),
  );
}

/// Os nós de foco de uma grade que o Tab visita uma vez só. As setas andam por
/// dentro, e [at] é onde ele para.
class _Stops<T> {
  _Stops(this._at);

  T _at;
  final _nodes = <T, FocusNode>{};

  T get at => _at;
  set at(T next) {
    node(_at).skipTraversal = true;
    _at = next;
    node(next).skipTraversal = false;
  }

  FocusNode node(T item) =>
      _nodes.putIfAbsent(item, () => FocusNode(skipTraversal: item != _at));

  /// Vale também para um item que só será montado no próximo quadro.
  void focus() => node(_at).requestFocus();

  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
  }
}

class _Calendar extends StatefulWidget {
  const _Calendar({
    required this.initial,
    required this.first,
    required this.last,
    required this.title,
    required this.confirmLabel,
  });

  final DateTime initial, first, last;
  final String title, confirmLabel;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar>
    with SingleTickerProviderStateMixin {
  final _today = DateUtils.dateOnly(DateTime.now());
  final _title = DateFormat.yMMMM(_locale);
  final _long = DateFormat.yMMMMd(_locale);
  final _spoken = DateFormat.yMMMMEEEEd(_locale);

  late DateTime _day = widget.initial;
  late int _month = _monthOf(_day);
  late final _days = _Stops(_day);

  /// Mês no meio da grade. Entre dois números, os dois aparecem.
  late final _place = AnimationController.unbounded(
    vsync: this,
    value: _month.toDouble(),
  );
  final _gridFocus = FocusNode(canRequestFocus: false, skipTraversal: true);
  final _back = FocusNode(), _forth = FocusNode();
  final _slider = GlobalKey();

  /// Nulos fora da lista de anos.
  _Stops<int>? _years;
  ScrollController? _yearScroll;

  int get _firstMonth => _monthOf(widget.first);
  int get _lastMonth => _monthOf(widget.last);

  @override
  void initState() {
    super.initState();
    _days.focus();
  }

  @override
  void dispose() {
    _place.dispose();
    _days.dispose();
    _gridFocus.dispose();
    _back.dispose();
    _forth.dispose();
    _years?.dispose();
    _yearScroll?.dispose();
    super.dispose();
  }

  /// Onde a plataforma não aceita o aviso, o título do mês é uma região viva.
  void _announce(String message) {
    if (!MediaQuery.supportsAnnounceOf(context)) return;
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
  }

  /// Mostra [month] com o foco parado em [day], ou no dia mais próximo do de
  /// antes. O foco só vai junto se já estava na grade, ou na seta que acabou de
  /// parar no limite: ali ele se perderia.
  void _show(int month, {DateTime? day}) {
    final moved = month != _month;
    setState(() {
      _month = month;
      _days.at =
          day ??
          (_monthOf(_day) == month
              ? _day
              : _within(
                  _dayIn(month, _days.at.day),
                  widget.first,
                  widget.last,
                ));
    });
    if (_gridFocus.hasFocus ||
        month == _firstMonth && _back.hasFocus ||
        month == _lastMonth && _forth.hasFocus) {
      _days.focus();
    }
    _settle();
    if (moved) _announce(_title.format(_firstOf(month)));
  }

  void _settle() {
    final CntMotion(:base) = CntMotion.of(context);
    if (base == Duration.zero) {
      _place.value = _month.toDouble();
    } else {
      _place.animateTo(
        _month.toDouble(),
        duration: base,
        curve: CntMotion.standard,
      );
    }
  }

  void _dragged(DragUpdateDetails drag) {
    final width = _slider.currentContext!.size!.width;
    _place.value = (_place.value - drag.primaryDelta! / width).clamp(
      math.max(_firstMonth, _month - 1).toDouble(),
      math.min(_lastMonth, _month + 1).toDouble(),
    );
  }

  void _released(DragEndDetails drag) {
    final speed = drag.primaryVelocity ?? 0;
    final month = speed.abs() < kMinFlingVelocity
        ? _place.value.round()
        : speed < 0
        ? _place.value.ceil()
        : _place.value.floor();
    month == _month ? _settle() : _show(month);
  }

  void _choose(DateTime day) {
    setState(() => _day = _days.at = day);
    // No toque, o próprio leitor diz que o item foi escolhido.
    if (!cntTouch(context)) _announce('Selecionada ${_spoken.format(day)}');
  }

  void _stepDays(int count) {
    final DateTime(:year, :month, :day) = _days.at;
    final next = DateTime(year, month, day + count);
    if (next == _within(next, widget.first, widget.last)) {
      _show(_monthOf(next), day: next);
    }
  }

  void _stepMonth(int count) {
    final month = _month + count;
    if (month >= _firstMonth && month <= _lastMonth) _show(month);
  }

  /// Primeiro ou último dia da semana, entre os que a grade mostra.
  void _weekEdge({required bool end}) {
    final DateTime(:year, :month, :day, :weekday) = _days.at;
    final sunday = day - weekday % _weekDays;
    final edge = DateTime(
      year,
      month,
      (end ? sunday + _weekDays - 1 : sunday).clamp(
        1,
        DateUtils.getDaysInMonth(year, month),
      ),
    );
    _show(_month, day: _within(edge, widget.first, widget.last));
  }

  void _toggleYears(_Measures size) {
    if (_years != null) return _closeYears();
    final year = _firstOf(_month).year;
    final row = (year - widget.first.year) ~/ _yearColumns;
    final rows = (widget.last.year - widget.first.year) ~/ _yearColumns + 1;
    final held = _gridFocus.hasFocus;
    setState(() {
      _years = _Stops(year);
      // Duas linhas acima do ano à vista, para ele ficar perto do meio.
      _yearScroll = ScrollController(
        initialScrollOffset: size
            .yearTop(math.max(0, row - 2))
            .clamp(0, math.max(0, size.yearTop(rows) - size.body)),
      );
    });
    if (held) _years!.focus();
  }

  void _closeYears() {
    final years = _years!, scroll = _yearScroll!;
    final held = _gridFocus.hasFocus;
    setState(() => _years = _yearScroll = null);
    if (held) _days.focus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      years.dispose();
      scroll.dispose();
    });
  }

  void _chooseYear(int year) {
    _day = _within(
      _dayIn(year * 12 + _month % 12, _day.day),
      widget.first,
      widget.last,
    );
    _place.value = _monthOf(_day).toDouble();
    _show(_monthOf(_day), day: _day);
    _closeYears();
  }

  void _stepYears(int count, _Measures size) {
    final year = _years!.at + count;
    if (year < widget.first.year || year > widget.last.year) return;
    final top = size.yearTop((year - widget.first.year) ~/ _yearColumns);
    final scroll = _yearScroll!;
    scroll.jumpTo(
      scroll.offset.clamp(
        math.max(0, top + size.cell + 2 * CntSpace.x1 - size.body),
        top,
      ),
    );
    setState(() => _years!.at = year);
    _years!.focus();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final size = _Measures.of(context);
    final years = _years != null;
    Widget inset(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: size.inset),
      child: child,
    );
    return CntDialog(
      width: size.width + 2 * size.margin,
      padding: EdgeInsets.symmetric(
        horizontal: size.margin,
        vertical: size.margin + size.inset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          inset(
            Semantics(
              header: true,
              namesRoute: true,
              child: Text(widget.title, style: t.pageTitle),
            ),
          ),
          const SizedBox(height: CntSpace.x1),
          inset(Text(_long.format(_day), style: t.bodyStrong)),
          const SizedBox(height: CntSpace.x3),
          _heading(context, size),
          const SizedBox(height: CntSpace.x1),
          Focus(
            focusNode: _gridFocus,
            includeSemantics: false,
            child: SizedBox(
              height: size.body,
              child: years ? _yearList(size) : _grid(context, size),
            ),
          ),
          const SizedBox(height: CntSpace.x4),
          inset(
            OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: CntSpace.x2,
              overflowSpacing: CntSpace.x2,
              children: [
                CntButton.quiet(
                  label: 'Cancelar',
                  onPressed: () => Navigator.pop(context),
                ),
                CntButton(
                  label: widget.confirmLabel,
                  onPressed: () => Navigator.pop(context, _day),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heading(BuildContext context, _Measures size) {
    final years = _years != null;
    return Row(
      children: [
        SizedBox(width: size.inset),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: MergeSemantics(
              child: Semantics(
                button: true,
                expanded: years,
                liveRegion: !MediaQuery.supportsAnnounceOf(context),
                child: CntTooltip(
                  message: 'Escolher ano',
                  child: CntPressable(
                    onTap: () => _toggleYears(size),
                    borderRadius: CntRadius.controls,
                    bleed: const EdgeInsets.only(
                      left: CntSpace.x2,
                      right: CntSpace.x3,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: CntSize.touch,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: CntSpace.x2,
                        children: [
                          Flexible(
                            child: Text(
                              _title.format(_firstOf(_month)),
                              style: context.cntText.sectionTitle,
                            ),
                          ),
                          Icon(
                            years
                                ? LucideIcons.chevronUp
                                : LucideIcons.chevronDown,
                            size: CntSize.iconSm,
                            color: context.cnt.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (!years) ...[
          const SizedBox(width: CntSpace.x3),
          CntIconButton(
            icon: LucideIcons.chevronLeft,
            tooltip: 'Mês anterior',
            focusNode: _back,
            onPressed: _month == _firstMonth ? null : () => _stepMonth(-1),
          ),
          CntIconButton(
            icon: LucideIcons.chevronRight,
            tooltip: 'Próximo mês',
            focusNode: _forth,
            onPressed: _month == _lastMonth ? null : () => _stepMonth(1),
          ),
        ],
      ],
    );
  }

  Widget _grid(BuildContext context, _Measures size) {
    // Cada mês é montado uma vez por mudança, e não a cada quadro do deslize.
    final pages = <int, Widget>{};
    Widget page(int month) => pages[month] ??= ExcludeSemantics(
      excluding: month != _month,
      child: IgnorePointer(
        ignoring: month != _month,
        child: RepaintBoundary(child: _monthPage(month, size)),
      ),
    );
    return Column(
      children: [
        ExcludeSemantics(
          child: SizedBox(
            height: size.names,
            child: Row(
              spacing: size.gap,
              children: [
                // O domingo é o primeiro.
                for (final name in _title.dateSymbols.STANDALONENARROWWEEKDAYS)
                  Expanded(
                    child: Center(
                      child: Text(name, style: context.cntText.label),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: CallbackShortcuts(
            bindings: {
              for (final (key, days) in const [
                (LogicalKeyboardKey.arrowLeft, -1),
                (LogicalKeyboardKey.arrowRight, 1),
                (LogicalKeyboardKey.arrowUp, -_weekDays),
                (LogicalKeyboardKey.arrowDown, _weekDays),
              ])
                SingleActivator(key): () => _stepDays(days),
              const SingleActivator(LogicalKeyboardKey.pageUp): () =>
                  _stepMonth(-1),
              const SingleActivator(LogicalKeyboardKey.pageDown): () =>
                  _stepMonth(1),
              const SingleActivator(LogicalKeyboardKey.home): () =>
                  _weekEdge(end: false),
              const SingleActivator(LogicalKeyboardKey.end): () =>
                  _weekEdge(end: true),
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              // Com o mouse, arrastar não rola, como no resto do app.
              supportedDevices: PointerDeviceKind.values.toSet()
                ..remove(PointerDeviceKind.mouse),
              onHorizontalDragStart: (_) => _place.stop(),
              onHorizontalDragUpdate: _dragged,
              onHorizontalDragEnd: _released,
              onHorizontalDragCancel: _settle,
              child: ClipRect(
                clipper: const _RingRoom(),
                child: AnimatedBuilder(
                  key: _slider,
                  animation: _place,
                  builder: (_, _) => Stack(
                    clipBehavior: Clip.none,
                    fit: StackFit.expand,
                    children: [
                      for (final month in {
                        _place.value.floor(),
                        _place.value.ceil(),
                      })
                        FractionalTranslation(
                          key: ValueKey(month),
                          translation: Offset(month - _place.value, 0),
                          child: page(month),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _monthPage(int month, _Measures size) {
    final start = _firstOf(month);
    final blank = start.weekday % _weekDays;
    final count = DateUtils.getDaysInMonth(start.year, start.month);
    return Column(
      spacing: size.gap,
      children: [
        for (var week = 0; week * _weekDays < blank + count; week++)
          SizedBox(
            height: size.cell,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: size.gap,
              children: [
                for (var column = 1; column <= _weekDays; column++)
                  Expanded(
                    child: switch (week * _weekDays + column - blank) {
                      < 1 => const SizedBox.shrink(),
                      final day when day > count => const SizedBox.shrink(),
                      final day => _dayCell(
                        DateTime(start.year, start.month, day),
                      ),
                    },
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _dayCell(DateTime day) {
    final enabled = day == _within(day, widget.first, widget.last);
    final today = day == _today;
    return _Cell(
      key: ValueKey(day),
      label: '${day.day}',
      semanticsLabel: [
        _spoken.format(day),
        if (today) 'hoje',
        if (!enabled) 'indisponível',
      ].join(', '),
      selected: day == _day,
      current: today,
      focusNode: enabled ? _days.node(day) : null,
      onTap: enabled ? () => _choose(day) : null,
    );
  }

  Widget _yearList(_Measures size) => CallbackShortcuts(
    bindings: {
      for (final (key, years) in const [
        (LogicalKeyboardKey.arrowLeft, -1),
        (LogicalKeyboardKey.arrowRight, 1),
        (LogicalKeyboardKey.arrowUp, -_yearColumns),
        (LogicalKeyboardKey.arrowDown, _yearColumns),
      ])
        SingleActivator(key): () => _stepYears(years, size),
    },
    child: GridView.builder(
      controller: _yearScroll,
      // O anel de foco passa da célula.
      padding: const EdgeInsets.all(CntSpace.x1),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _yearColumns,
        mainAxisExtent: size.cell,
        mainAxisSpacing: CntSpace.x2,
        crossAxisSpacing: CntSpace.x2,
      ),
      itemCount: widget.last.year - widget.first.year + 1,
      itemBuilder: (_, index) {
        final year = widget.first.year + index;
        return _Cell(
          key: ValueKey(year),
          label: '$year',
          selected: year == _firstOf(_month).year,
          current: year == _today.year,
          focusNode: _years!.node(year),
          onTap: () => _chooseYear(year),
        );
      },
    ),
  );
}

/// As medidas do calendário, em `C-02` de `calendario-proprio`.
class _Measures {
  const _Measures._(this.cell, this.names, this.gap, this.margin, this.inset);

  factory _Measures.of(BuildContext context) {
    final touch = cntTouch(context);
    final text = context.cntText.label;
    // O texto ampliado aumenta a célula.
    final line = MediaQuery.textScalerOf(context)
        .scale(text.fontSize! * text.height!);
    final narrow = MediaQuery.sizeOf(context).width < CntBreakpoint.tablet.min;
    final inset = touch ? CntSpace.x3 : CntSpace.x2;
    return _Measures._(
      math.max(
        // No ponteiro, a altura do controle compacto: 36.
        touch ? CntSize.touch : const CntDensity(compact: true).controlHeight,
        line + 2 * CntSpace.x2,
      ),
      line + CntSpace.x2,
      touch ? 0 : CntSpace.x1_5,
      (narrow ? CntSpace.x5 : CntSpace.x6) - inset,
      inset,
    );
  }

  /// Lado da célula, altura dos dias da semana e vão entre as células.
  final double cell, names, gap;

  /// Da borda do diálogo à grade, e da grade aos textos. O número fica no meio
  /// da célula: com [inset], os textos se alinham à primeira coluna.
  final double margin, inset;

  double get width => _weekDays * cell + (_weekDays - 1) * gap;

  /// Altura da grade com os dias da semana, a mesma da lista de anos.
  double get body => names + _weeks * cell + (_weeks - 1) * gap;

  /// Começo de uma linha da lista de anos.
  double yearTop(int row) => row * (cell + CntSpace.x2);
}

/// Um dia ou um ano.
class _Cell extends StatelessWidget {
  const _Cell({
    super.key,
    required this.label,
    this.semanticsLabel,
    required this.selected,
    required this.current,
    required this.focusNode,
    required this.onTap,
  });

  final String label;

  /// No lugar de [label], para o leitor de tela.
  final String? semanticsLabel;

  /// Escolhido, e hoje ou este ano.
  final bool selected, current;
  final FocusNode? focusNode;

  /// Nulo, está fora do período.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: CntPressable(
          onTap: onTap,
          enabled: onTap != null,
          selected: selected,
          focusNode: focusNode,
          borderRadius: CntRadius.controls,
          child: DecoratedBox(
            decoration: CntShape.box(
              color: selected ? c.primaryButtonBg : null,
              radius: CntRadius.controls,
              side: current
                  ? BorderSide(color: c.primary, width: CntStroke.emphasis)
                  : BorderSide.none,
            ),
            child: Center(
              child: Text(
                label,
                semanticsLabel: semanticsLabel,
                maxLines: 1,
                softWrap: false,
                style: (selected ? t.labelStrong : t.label).copyWith(
                  color: selected
                      ? c.textOnPrimary
                      : current
                      ? c.primary
                      : c.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// O recorte do mês que desliza, com lugar para o anel de foco dos dias da
/// borda.
class _RingRoom extends CustomClipper<Rect> {
  const _RingRoom();

  @override
  Rect getClip(Size size) =>
      (Offset.zero & size).inflate(CntStroke.focusOffset + CntStroke.focus);

  @override
  bool shouldReclip(_RingRoom old) => false;
}
