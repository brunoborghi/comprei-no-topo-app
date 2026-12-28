import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_fixtures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

part 'direcao_cume_chart.dart';
part 'direcao_cume_theme.dart';

/// Portão de direção da mudança `ds-cume`: a primeira dobra da Visão geral
/// com a paleta, a tipografia e a moldura propostas.
///
/// É uma prova do catálogo. As cores, a tipografia e as medidas vêm do tema do
/// app.
class DirecaoCume extends StatefulWidget {
  const DirecaoCume({
    super.key,
    this.graphiteChrome = false,
    this.currentClasses = false,
    this.showControls = true,
  });

  /// Moldura grafite no tema claro, a alternativa comparada.
  final bool graphiteChrome;

  /// Cores de classe anteriores à onda 1, para comparar com as novas.
  final bool currentClasses;
  final bool showControls;

  @override
  State<DirecaoCume> createState() => _DirecaoCumeState();
}

class _DirecaoCumeState extends State<DirecaoCume> {
  late bool _graphite = widget.graphiteChrome;
  late bool _currentClasses = widget.currentClasses;
  AppDestination _active = AppDestination.visaoGeral;

  late _CumeColors _colors;
  late CntTextStyles _text;
  (bool, bool, bool, bool, bool)? _resolved;

  void _resolve(bool compact) {
    final current = context.cnt;
    final dark = current.isDarkPalette;
    final next = (
      dark,
      current.highContrast,
      _graphite,
      compact,
      context.cntDensity.compact,
    );
    // Estilos só são refeitos quando o tema ou a faixa de largura muda.
    if (next == _resolved) return;
    _resolved = next;
    _colors = _CumeColors(current, graphiteChrome: _graphite);
    _text = CntTheme.textStylesFor(
      current,
      isMobile: compact,
      compact: context.cntDensity.compact,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < 768;
      _resolve(compact);
      final c = _colors;
      final page = _Overview(compact: compact, currentClasses: _currentClasses);
      void select(AppDestination item) => setState(() => _active = item);
      return _CumeScope(
        colors: c,
        text: _text,
        masked: context.select((PrivacyCubit cubit) => cubit.state),
        child: Scaffold(
          backgroundColor: c.canvas,
          body: Column(
            children: [
              if (widget.showControls)
                _Controls(
                  graphite: _graphite,
                  currentClasses: _currentClasses,
                  onChrome: (v) => setState(() => _graphite = v),
                  onClasses: (v) => setState(() => _currentClasses = v),
                ),
              Expanded(
                child: compact
                    ? Column(
                        children: [
                          const _Header(compact: true),
                          Expanded(child: page),
                          _BottomBar(active: _active, onSelect: select),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Sidebar(
                            rail: box.maxWidth < 1200,
                            active: _active,
                            onSelect: select,
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                const _Header(compact: false),
                                Expanded(child: page),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.graphite,
    required this.currentClasses,
    required this.onChrome,
    required this.onClasses,
  });

  final bool graphite, currentClasses;
  final ValueChanged<bool> onChrome, onClasses;

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    Widget group(String label, Widget control) => Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(label, style: scope.text.label),
        control,
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scope.colors.card,
        border: Border(bottom: BorderSide(color: scope.colors.borderSubtle)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 24,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (scope.colors.dark)
                Text('Chrome: só muda no tema claro', style: scope.text.caption)
              else
                group(
                  'Chrome',
                  _Segmented(
                    options: const {false: 'Claro', true: 'Grafite'},
                    value: graphite,
                    onChanged: onChrome,
                  ),
                ),
              group(
                'Classes',
                _Segmented(
                  options: const {false: 'Nova', true: 'Atual'},
                  value: currentClasses,
                  onChanged: onClasses,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Segmented<T> extends StatelessWidget {
  const _Segmented({
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    final c = scope.colors;
    // Com texto ampliado o controle rola em vez de cortar.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Stack(
        children: [
          // Trilho de 36 dentro de um alvo de 44.
          Positioned.fill(
            top: 4,
            bottom: 4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.elevated,
                borderRadius: CntRadius.panels,
                border: Border.all(color: c.borderSubtle),
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final MapEntry(:key, value: label) in options.entries)
                Semantics(
                  button: true,
                  child: CntPressable(
                    selected: key == value,
                    focusColor: c.focus,
                    borderRadius: CntRadius.controls,
                    haptic: CntHapticLevel.selection,
                    onTap: () => onChanged(key),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 32),
                      margin: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 2,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: key == value
                          ? BoxDecoration(
                              color: c.card,
                              border: Border.all(color: c.borderSubtle),
                              borderRadius: CntRadius.controls,
                            )
                          : null,
                      child: Text(
                        label,
                        style: key == value
                            ? scope.text.labelStrong
                            : scope.text.label,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    final c = scope.colors;
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: compact ? 56 : 64),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 24),
        child: Row(
          children: [
            if (compact) ...[
              const CntBrandMark(size: 24),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  AppDestination.visaoGeral.label,
                  style: scope.text.pageTitle,
                ),
              ),
            ),
            IconButton(
              tooltip: scope.masked
                  ? 'Mostrar valores'
                  : 'Ocultar valores pessoais',
              onPressed: () => context.read<PrivacyCubit>().toggle(),
              icon: Icon(
                scope.masked ? LucideIcons.eyeOff : LucideIcons.eye,
                size: 18,
                color: c.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              button: true,
              label: 'Registrar movimentação',
              excludeSemantics: true,
              child: CntPressable(
                focusColor: c.focus,
                borderRadius: CntRadius.controls,
                onTap: () {},
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: 44,
                    minWidth: 44,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  color: c.primaryButton,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.plus,
                        size: 16,
                        color: Colors.white,
                      ),
                      if (!compact || !large) ...[
                        const SizedBox(width: 8),
                        Text(
                          'Registrar',
                          style: scope.text.labelStrong.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.rail,
    required this.active,
    required this.onSelect,
  });

  final bool rail;
  final AppDestination active;
  final ValueChanged<AppDestination> onSelect;

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    final chrome = scope.colors.chrome;
    final t = scope.text;
    return Container(
      width: rail ? 76 : 252,
      color: chrome.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: rail ? 12 : 20),
              child: Row(
                mainAxisAlignment: rail
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  const CntBrandMark(size: 28),
                  if (!rail) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Comprei no Topo',
                        style: t.sectionTitle.copyWith(color: chrome.text),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final group in AppNavGroup.values)
                  if (AppDestination.byGroup(group) case final items
                      when items.isNotEmpty) ...[
                    if (rail)
                      if (group == AppNavGroup.values.first)
                        const SizedBox(height: 8)
                      else
                        Divider(height: 20, color: chrome.border)
                    else
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 16, 12, 6),
                        child: Semantics(
                          header: true,
                          child: Text(
                            group.label,
                            style: t.overline.copyWith(color: chrome.faint),
                          ),
                        ),
                      ),
                    for (final item in items)
                      _SidebarItem(
                        item,
                        rail: rail,
                        active: item == active,
                        onTap: () => onSelect(item),
                      ),
                  ],
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: chrome.border),
              borderRadius: CntRadius.panels,
            ),
            child: Row(
              mainAxisAlignment: rail
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: chrome.activeBackground,
                  child: Text(
                    'BR',
                    textScaler: TextScaler.noScaling,
                    style: t.caption.copyWith(
                      color: chrome.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (!rail) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bruno',
                          style: t.labelStrong.copyWith(color: chrome.text),
                        ),
                        Text(
                          'Conta conectada',
                          style: t.caption.copyWith(color: chrome.faint),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem(
    this.item, {
    required this.rail,
    required this.active,
    required this.onTap,
  });

  final AppDestination item;
  final bool rail, active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    final chrome = scope.colors.chrome;
    final icon = Icon(
      item.icon,
      size: 18,
      color: active ? chrome.accent : chrome.muted,
    );
    final row = Semantics(
      button: true,
      label: rail ? item.label : null,
      child: CntPressable(
        selected: active,
        focusColor: chrome.accent,
        borderRadius: CntRadius.controls,
        haptic: CntHapticLevel.selection,
        onTap: onTap,
        child: ColoredBox(
          color: active ? chrome.activeBackground : Colors.transparent,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              if (active)
                Container(
                  width: 2,
                  height: 20,
                  decoration: BoxDecoration(
                    color: chrome.accent,
                    borderRadius: CntRadius.pills,
                  ),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: rail
                      ? Center(child: icon)
                      : Row(
                          children: [
                            icon,
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.label,
                                style: active
                                    ? scope.text.labelStrong.copyWith(
                                        color: chrome.text,
                                        fontSize: 14,
                                      )
                                    : scope.text.label.copyWith(
                                        color: chrome.muted,
                                      ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return rail
        ? Tooltip(message: item.label, excludeFromSemantics: true, child: row)
        : row;
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.active, required this.onSelect});

  final AppDestination active;
  final ValueChanged<AppDestination> onSelect;

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    final chrome = scope.colors.chrome;
    Widget tab(IconData icon, String label, bool selected, VoidCallback onTap) {
      final ink = selected ? chrome.text : chrome.muted;
      return Expanded(
        child: Semantics(
          button: true,
          child: CntPressable(
            selected: selected,
            focusColor: chrome.accent,
            borderRadius: CntRadius.controls,
            haptic: CntHapticLevel.selection,
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 16,
                  height: 2,
                  decoration: BoxDecoration(
                    color: selected ? chrome.accent : null,
                    borderRadius: CntRadius.pills,
                  ),
                ),
                const SizedBox(height: 6),
                Icon(icon, size: 22, color: ink),
                const SizedBox(height: 4),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: scope.text.caption.copyWith(
                        color: ink,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ColoredBox(
      color: chrome.background,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final item in AppDestination.mobilePrimary)
                tab(
                  item.icon,
                  item.mobileLabel,
                  item == active,
                  () => onSelect(item),
                ),
              tab(
                LucideIcons.menu,
                'Mais',
                !AppDestination.mobilePrimary.contains(active),
                () => onSelect(AppDestination.extrato),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Period {
  sixMonths('6M', 7),
  oneYear('1A', 13),
  twoYears('2A', 25),
  fiveYears('5A', 61),
  all('Tudo', null);

  const _Period(this.label, this.points);
  final String label;
  final int? points;
}

class _Overview extends StatefulWidget {
  const _Overview({required this.compact, required this.currentClasses});

  final bool compact, currentClasses;

  @override
  State<_Overview> createState() => _OverviewState();
}

class _OverviewState extends State<_Overview> {
  /// O topo do valor principal é o da série inteira.
  static final _whole = _Summit(catalogMonthlyWealth);
  _Period _period = _Period.all;
  _Summit _shown = _whole;

  void _select(_Period next) => setState(() {
    _period = next;
    final length = catalogMonthlyWealth.length;
    final points = next.points;
    _shown = points == null || points >= length
        ? _whole
        : _Summit(catalogMonthlyWealth.sublist(length - points));
  });

  @override
  Widget build(BuildContext context) {
    final compact = widget.compact;
    final period = _Segmented(
      options: {for (final p in _Period.values) p: p.label},
      value: _period,
      onChanged: _select,
    );
    final chart = _Card(
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('Evolução do patrimônio'),
          SizedBox(height: compact ? 8 : 12),
          if (compact) ...[period, const SizedBox(height: 8)],
          _SummitChart(summit: _shown, height: compact ? 210 : 300),
        ],
      ),
    );
    final allocation = _Allocation(currentClasses: widget.currentClasses);
    const links = [
      _NextIncomeCard(),
      _IndependenceCard(),
      _LinkCard(
        icon: LucideIcons.bell,
        title: 'Alertas',
        caption: 'Preço atingido hoje',
        value: _CountValue(),
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final split = box.maxWidth / scale >= 900;
        final gap = compact ? 16.0 : 24.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(
            compact ? 16 : 24,
            compact ? 12 : 8,
            compact ? 16 : 24,
            32,
          ),
          children: [
            if (split)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _Hero(_whole)),
                  const SizedBox(width: 24),
                  period,
                ],
              )
            else ...[
              _Hero(_whole),
              if (!compact) ...[const SizedBox(height: 12), period],
            ],
            SizedBox(height: gap),
            const _StatStrip(),
            SizedBox(height: gap),
            if (split)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 7,
                    child: Column(
                      children: [
                        chart,
                        SizedBox(height: gap),
                        allocation,
                      ],
                    ),
                  ),
                  SizedBox(width: gap),
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        for (final link in links) ...[
                          link,
                          if (link != links.last) const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                ],
              )
            else ...[
              chart,
              SizedBox(height: gap),
              for (final link in links) ...[link, const SizedBox(height: 12)],
              SizedBox(height: gap - 12),
              allocation,
            ],
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: _CumeScope.of(context).text.sectionTitle),
  );
}

/// Valor principal fora de card, com o dia e a distância do topo.
class _Hero extends StatelessWidget {
  const _Hero(this.summit);

  final _Summit summit;

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    final t = scope.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Patrimônio total', style: t.label),
        const SizedBox(height: 6),
        MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: CntTextStyles.displayScaler(context)),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: _Amount(catalogSummary.totalBalanceBrl, style: t.hero),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _Delta(
              catalogOverview.dayChangePct,
              money: catalogOverview.dayChangeBrl,
              period: 'hoje',
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.clock,
                  size: 14,
                  color: scope.colors.textTertiary,
                ),
                const SizedBox(width: 4),
                Text('Agora', style: t.caption),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(summit.reading(masked: scope.masked), style: t.label),
      ],
    );
  }
}

/// Símbolo e centavos a 62%, na mesma linha de base.
class _Amount extends StatelessWidget {
  const _Amount(this.value, {required this.style, this.signed = false});

  final double value;
  final TextStyle style;
  final bool signed;

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    final small = style.copyWith(
      fontSize: style.fontSize! * .62,
      letterSpacing: 0,
      color: scope.colors.textSecondary,
    );
    final [whole, cents] = CntFormat.decimal(value.abs()).split(',');
    final sign = value < 0
        ? '\u2212'
        : signed && value > 0
        ? '+'
        : '';
    return Text.rich(
      TextSpan(
        children: [
          if (sign.isNotEmpty && !scope.masked) TextSpan(text: sign),
          TextSpan(text: 'R\$\u00A0', style: small),
          TextSpan(text: scope.masked ? '•••••' : whole),
          if (!scope.masked) TextSpan(text: ',$cents', style: small),
        ],
      ),
      semanticsLabel: scope.masked ? 'valor oculto' : CntFormat.brl(value),
      maxLines: 1,
      softWrap: false,
      style: style,
    );
  }
}

/// Seta desenhada, sinal e número. Zero é neutro e não tem seta.
class _Delta extends StatelessWidget {
  const _Delta(this.percent, {this.money, this.period});

  final double percent;
  final double? money;
  final String? period;

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    final c = scope.colors;
    final up = percent > 0;
    final color = percent == 0
        ? c.textSecondary
        : up
        ? c.positive
        : c.negative;
    final sign = percent == 0
        ? ''
        : up
        ? '+'
        : '\u2212';
    final amount = money;
    final parts = [
      if (amount != null && !scope.masked)
        '$sign${CntFormat.brl(amount.abs())}',
      '$sign${CntFormat.percent(percent.abs())}',
    ];
    return Semantics(
      label: [
        if (percent != 0) up ? 'Alta de' : 'Queda de',
        CntFormat.percent(percent.abs()),
        ?period,
      ].join(' '),
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            if (percent != 0)
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: CustomPaint(
                    size: const Size(8, 7),
                    painter: _ArrowPainter(color, up: up),
                  ),
                ),
              ),
            TextSpan(
              text: parts.join(' · '),
              style: scope.text.labelStrong.copyWith(color: color),
            ),
            if (period != null)
              TextSpan(text: ' $period', style: scope.text.caption),
          ],
        ),
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.color, {required this.up});

  final Color color;
  final bool up;

  @override
  void paint(Canvas canvas, Size size) {
    final base = up ? size.height : 0.0;
    canvas.drawPath(
      Path()
        ..moveTo(0, base)
        ..lineTo(size.width, base)
        ..lineTo(size.width / 2, size.height - base)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => color != old.color || up != old.up;
}

class _StatStrip extends StatelessWidget {
  const _StatStrip();

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    final t = scope.text;
    final c = scope.colors;
    Widget metric(String label, Widget value, Widget caption) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: t.label),
        const SizedBox(height: 6),
        FittedBox(fit: BoxFit.scaleDown, child: value),
        const SizedBox(height: 4),
        caption,
      ],
    );
    final monthly = catalogOverview.income12mBrl / 12;
    final metrics = [
      metric(
        'Investido',
        _Amount(catalogSummary.totalInvestedBrl, style: t.kpi),
        Text('Total aplicado', style: t.caption),
      ),
      metric(
        'Resultado',
        _Amount(catalogSummary.totalProfitBrl, style: t.kpi, signed: true),
        _Delta(catalogSummary.totalProfitPct),
      ),
      metric(
        'Proventos em 12 meses',
        _Amount(catalogOverview.income12mBrl, style: t.kpi),
        Text(
          scope.masked
              ? 'Média mensal oculta'
              : '${CntFormat.brl(monthly, decimals: 0)} por mês',
          style: t.caption,
        ),
      ),
      metric(
        'Rentabilidade',
        Text(
          CntFormat.percent(
            catalogOverview.returnPct,
            decimals: 1,
            showPlusSign: true,
          ),
          style: t.kpi,
        ),
        Text(
          '${CntFormat.decimal(catalogOverview.returnAboveCdiPp, decimals: 1)} '
          'p.p. acima do CDI',
          style: t.caption,
        ),
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final columns = width >= 720
            ? 4
            : width >= 300
            ? 2
            : 1;
        final line = BorderSide(color: c.borderFaint);
        return DecoratedBox(
          decoration: BoxDecoration(border: Border(bottom: line)),
          child: Column(
            children: [
              for (var row = 0; row < metrics.length; row += columns)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = row; i < row + columns; i++)
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border(
                                top: row > 0 ? line : BorderSide.none,
                                left: i > row ? line : BorderSide.none,
                              ),
                            ),
                            padding: EdgeInsets.fromLTRB(
                              i > row ? (columns == 4 ? 20 : 12) : 0,
                              row > 0 ? 12 : 0,
                              columns == 4 ? 20 : 8,
                              columns == 4 ? 20 : 12,
                            ),
                            child: metrics[i],
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Canto superelíptico, fio de 1 px e, no cartão principal do tema escuro,
/// realce no topo.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.highlight = false, this.padding});

  final Widget child;
  final bool highlight;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final c = _CumeScope.of(context).colors;
    return Container(
      width: double.infinity,
      decoration: ShapeDecoration(
        color: c.card,
        shape: RoundedSuperellipseBorder(
          borderRadius: CntRadius.cards,
          side: BorderSide(color: c.borderSubtle),
        ),
      ),
      child: CustomPaint(
        foregroundPainter: highlight && c.dark ? const _TopLight() : null,
        child: Padding(
          padding: padding ?? const EdgeInsets.all(20),
          child: child,
        ),
      ),
    );
  }
}

class _TopLight extends CustomPainter {
  const _TopLight();

  @override
  void paint(Canvas canvas, Size size) {
    const clear = Color(0x00FFFFFF);
    canvas.drawLine(
      const Offset(16, .5),
      Offset(size.width - 16, .5),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(size.width, 0),
          const [clear, Color(0x24FFFFFF), clear],
          const [0, .5, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_TopLight old) => false;
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.icon,
    required this.title,
    required this.caption,
    required this.value,
    this.footer,
  });

  final IconData icon;
  final String title, caption;
  final Widget value;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    final c = scope.colors;
    return _Card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: c.elevated,
                  borderRadius: CntRadius.controls,
                ),
                child: Icon(icon, size: 16, color: c.textSecondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: scope.text.bodyStrong),
                    Text(caption, style: scope.text.caption),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(fit: BoxFit.scaleDown, child: value),
          if (footer case final footer?) ...[
            const SizedBox(height: 10),
            footer,
          ],
        ],
      ),
    );
  }
}

class _NextIncomeCard extends StatelessWidget {
  const _NextIncomeCard();

  @override
  Widget build(BuildContext context) => _LinkCard(
    icon: LucideIcons.coins,
    title: 'Próximos proventos',
    caption: 'Previstos para janeiro',
    value: _Amount(
      catalogOverview.nextIncomeBrl,
      style: _CumeScope.of(context).text.kpiSm,
    ),
  );
}

class _CountValue extends StatelessWidget {
  const _CountValue();

  @override
  Widget build(BuildContext context) => Text(
    CntFormat.plural(catalogOverview.triggeredAlerts, 'ativo', 'ativos'),
    style: _CumeScope.of(context).text.kpiSm,
  );
}

class _IndependenceCard extends StatelessWidget {
  const _IndependenceCard();

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    final share = catalogOverview.independencePct / 100;
    return _LinkCard(
      icon: LucideIcons.flame,
      title: 'Independência',
      caption: 'Da meta de patrimônio',
      value: Text(
        CntFormat.percent(catalogOverview.independencePct, decimals: 0),
        style: scope.text.kpiSm,
      ),
      footer: ExcludeSemantics(
        child: Container(
          height: 6,
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: scope.colors.elevated,
            borderRadius: CntRadius.pills,
          ),
          child: FractionallySizedBox(
            widthFactor: share,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scope.colors.primary,
                borderRadius: CntRadius.pills,
              ),
              child: const SizedBox(height: 6, width: double.infinity),
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra de 100% por classe. É aqui que a troca de paleta se vê.
class _Allocation extends StatelessWidget {
  const _Allocation({required this.currentClasses});

  final bool currentClasses;

  @override
  Widget build(BuildContext context) {
    final scope = _CumeScope.of(context);
    Color color(String label) => currentClasses
        ? scope.colors.previousClasses[label]!
        : scope.colors.classes[label]!;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('Alocação por classe'),
          const SizedBox(height: 16),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: CntRadius.pills,
              child: SizedBox(
                height: 12,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 2,
                  children: [
                    for (final MapEntry(:key, :value)
                        in catalogAllocation.entries)
                      Expanded(
                        flex: (value * 10).round(),
                        child: ColoredBox(color: color(key)),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 20,
            runSpacing: 8,
            children: [
              for (final MapEntry(:key, :value) in catalogAllocation.entries)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: color(key),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(child: Text(key, style: scope.text.label)),
                    const SizedBox(width: 6),
                    Text(
                      CntFormat.percent(value, decimals: 0),
                      style: scope.text.labelStrong,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
