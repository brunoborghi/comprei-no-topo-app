part of 'auth_account_button.dart';

class _Appearance extends StatelessWidget {
  const _Appearance({required this.ownerId, required this.measured});
  final String ownerId;

  /// A chave de medição. Nula sem conta: ela não tem onde ser gravada.
  final bool? measured;

  @override
  Widget build(BuildContext context) {
    final dark = context.select((ThemeCubit c) => c.isDark);
    final privacy = context.read<PrivacyCubit>();
    final masked = context.select((PrivacyCubit c) => c.state);
    final a11y = context.read<A11yCubit>();
    final prefs = context.select((A11yCubit c) => c.state);
    final auth = context.read<AuthBloc>();
    final bench = context.read<BenchCubit?>();
    final desktop =
        bench != null &&
        MediaQuery.sizeOf(context).width >= CntBreakpoint.desktop.min;
    final benchOpen =
        desktop &&
        context.select<BenchCubit?, bool>((c) => c?.state.enabled ?? false);
    Widget group(String title, Widget control) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        Text(title, style: context.cntText.bodyStrong),
        control,
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.cntDensity.compact ? CntSpace.x3 : CntSpace.x4,
      children: [
        group(
          'Tema',
          CntEqualHeightRow(
            gap: CntSpace.x3,
            children: [
              _ThemeTile(dark: true, selected: dark),
              _ThemeTile(dark: false, selected: !dark),
            ],
          ),
        ),
        group(
          'Tamanho do texto',
          CntSegmentedTabs<int>(
            expand: true,
            selected: prefs.textScale,
            items: [
              for (final scale in A11yState.textScaleSteps)
                (id: scale, label: '$scale%'),
            ],
            onChanged: (scale) {
              if (scale == prefs.textScale) return;
              a11y.setTextScale(scale);
              auth.add(
                AuthPreferencesRequested(ownerId: ownerId, textScale: scale),
              );
            },
          ),
        ),
        group(
          'Densidade',
          // O contrato do perfil só conhece as duas primeiras. A tabela fica
          // neste aparelho, e o resto do app segue a densidade escolhida antes.
          CntSegmentedTabs<AppDensityPreference?>(
            expand: true,
            selected: benchOpen ? null : prefs.density,
            items: [
              (id: AppDensityPreference.confortavel, label: 'Confortável'),
              (id: AppDensityPreference.compacta, label: 'Compacta'),
              if (desktop) (id: null, label: 'Tabela'),
            ],
            onChanged: (density) {
              bench?.setEnabled(density == null);
              if (density == null || density == prefs.density) return;
              a11y.setDensity(density);
              auth.add(
                AuthPreferencesRequested(ownerId: ownerId, density: density),
              );
            },
          ),
        ),
        if (benchOpen)
          Text(
            'Tabela vale para Meus ativos, neste aparelho.',
            style: context.cntText.caption,
          ),
        if (context.read<LensCubit?>() != null)
          group(
            'Visão das análises',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x2,
              children: [
                const CntLensSwitch(expand: true),
                Text('Só neste aparelho.', style: context.cntText.caption),
              ],
            ),
          ),
        const CntDivider(),
        Column(
          children: [
            CntPreferenceSwitch(
              icon: LucideIcons.contrast,
              title: 'Alto contraste',
              value: prefs.highContrast,
              onChanged: (enabled) {
                a11y.setHighContrast(enabled);
                auth.add(
                  AuthPreferencesRequested(
                    ownerId: ownerId,
                    highContrast: enabled,
                  ),
                );
              },
            ),
            CntPreferenceSwitch(
              icon: LucideIcons.sparkles,
              title: 'Reduzir movimento',
              value: prefs.reduceMotion,
              onChanged: (enabled) {
                a11y.setReduceMotion(enabled);
                auth.add(
                  AuthPreferencesRequested(
                    ownerId: ownerId,
                    reduceMotion: enabled,
                  ),
                );
              },
            ),
            CntPreferenceSwitch(
              icon: CntIcons.hideValues,
              title: CntTerm.ocultarValores.label,
              subtitle: 'Oculta seus dados pessoais e saldos.',
              value: masked,
              onChanged: privacy.setMasked,
            ),
            CntPreferenceSwitch(
              icon: LucideIcons.captions,
              title: 'Mostrar leitura dos gráficos',
              subtitle:
                  'O resumo de cada gráfico em uma frase. Só neste aparelho.',
              value: prefs.chartReadings,
              onChanged: a11y.setChartReadings,
            ),
            CntPreferenceSwitch(
              icon: LucideIcons.smile,
              title: 'Tom descontraído',
              subtitle: 'Humor em poucos textos, como o do novo topo. Só neste aparelho.',
              value: prefs.playfulTone,
              onChanged: a11y.setPlayfulTone,
            ),
            if (measured case final measured?)
              CntPreferenceSwitch(
                icon: LucideIcons.chartNoAxesColumn,
                title: MeasurementCopy.title,
                subtitle: MeasurementCopy.detail,
                value: measured,
                onChanged: (enabled) => auth.add(
                  AuthMeasurementChosen(ownerId: ownerId, enabled: enabled),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Preview the real palettes without switching the active theme on hover.
class _ThemeTile extends StatelessWidget {
  const _ThemeTile({required this.dark, required this.selected});
  final bool dark, selected;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      inMutuallyExclusiveGroup: true,
      child: CntCardSurface(
        selected: selected,
        padding: const EdgeInsets.all(CntSpace.x2),
        onTap: () {
          if (context.read<ThemeCubit>().isDark != dark) {
            AuthControlSheet.toggleTheme(context);
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: CntSpace.x2,
          children: [
            ClipRRect(
              borderRadius: CntRadius.controls,
              child: CustomPaint(
                size: Size(
                  double.infinity,
                  context.cntDensity.compact ? CntSpace.x12 : CntSpace.x16,
                ),
                painter: _ThemePreview(dark ? CntColors.dark : CntColors.light),
              ),
            ),
            Row(
              spacing: CntSpace.x1_5,
              children: [
                Expanded(
                  child: Text(
                    dark ? 'Escuro' : 'Claro',
                    style: context.cntText.labelStrong,
                  ),
                ),
                CntIcon(
                  selected ? CntIcons.success : LucideIcons.circle,
                  size: CntIconSize.sm,
                  tone: selected ? CntTone.brand : CntTone.neutral,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// A moldura, a linha e o ponto de chegada na paleta do tema.
class _ThemePreview extends CustomPainter {
  const _ThemePreview(this.palette);
  final CntColors palette;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final brush = Paint();
    void bar(double left, double top, double width, Color color) {
      canvas.drawRRect(
        CntRadius.tags.toRRect(
          Rect.fromLTWH(w * left, h * top, w * width, CntSpace.x1),
        ),
        brush..color = color,
      );
    }

    canvas.drawRect(Offset.zero & size, brush..color = palette.canvas);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w * .23, h),
      brush..color = palette.chrome,
    );
    bar(.05, .20, .13, palette.chromeActiveBar);
    bar(.05, .41, .09, palette.chromeMuted);
    bar(.05, .61, .11, palette.chromeMuted);
    bar(.30, .18, .22, palette.textPrimary);
    bar(.30, .33, .12, palette.textSecondary);
    final arrival = Offset(w * .92, h * .34);
    final line = Path()
      ..moveTo(w * .30, h * .80)
      ..cubicTo(w * .42, h * .77, w * .47, h * .48, w * .60, h * .62)
      ..cubicTo(w * .73, h * .76, w * .76, h * .30, arrival.dx, arrival.dy);
    final area = Path.from(line)
      ..lineTo(arrival.dx, h)
      ..lineTo(w * .30, h)
      ..close();
    canvas
      ..drawPath(
        area,
        Paint()
          ..color = fadedInk(
            palette.primary,
            palette.isDarkPalette
                ? CntOpacity.areaTop
                : CntOpacity.areaTopLight,
          ),
      )
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = palette.primary
          ..strokeCap = StrokeCap.round
          ..strokeWidth = CntStroke.focus,
      );
    paintEndDot(canvas, arrival, palette.primary, surface: palette.canvas);
  }

  @override
  bool shouldRepaint(_ThemePreview oldDelegate) =>
      oldDelegate.palette != palette;
}
