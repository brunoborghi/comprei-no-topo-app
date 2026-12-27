part of 'auth_account_button.dart';

class _Appearance extends StatelessWidget {
  const _Appearance({required this.ownerId});
  final String ownerId;

  @override
  Widget build(BuildContext context) {
    final dark = context.select((ThemeCubit c) => c.isDark);
    final privacy = context.read<PrivacyCubit>();
    final masked = context.select((PrivacyCubit c) => c.state);
    final a11y = context.read<A11yCubit>();
    final prefs = context.select((A11yCubit c) => c.state);
    final auth = context.read<AuthBloc>();
    final title = context.cntText.bodySemiBold;
    final compact = context.cntDensity.compact;
    final gap = SizedBox(height: compact ? 12 : 16);
    final c = context.cnt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Tema', style: title),
        const SizedBox(height: 8),
        CntEqualHeightRow(
          gap: 12,
          children: [
            _ThemeTile(dark: false, selected: !dark),
            _ThemeTile(dark: true, selected: dark),
          ],
        ),
        gap,
        Text('Tamanho do texto', style: title),
        const SizedBox(height: 8),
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
        gap,
        Text('Densidade', style: title),
        const SizedBox(height: 8),
        CntSegmentedTabs<AppDensityPreference>(
          expand: true,
          selected: prefs.density,
          items: const [
            (id: AppDensityPreference.confortavel, label: 'Confortável'),
            (id: AppDensityPreference.compacta, label: 'Compacta'),
          ],
          onChanged: (density) {
            if (density == prefs.density) return;
            a11y.setDensity(density);
            auth.add(
              AuthPreferencesRequested(ownerId: ownerId, density: density),
            );
          },
        ),
        Divider(
          height: compact ? 20 : 28,
          color: c.highContrast ? c.borderStrong : c.borderSubtle,
        ),
        CntPreferenceSwitch(
          icon: LucideIcons.contrast,
          title: 'Alto contraste',
          value: prefs.highContrast,
          onChanged: (enabled) {
            a11y.setHighContrast(enabled);
            auth.add(
              AuthPreferencesRequested(ownerId: ownerId, highContrast: enabled),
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
              AuthPreferencesRequested(ownerId: ownerId, reduceMotion: enabled),
            );
          },
        ),
        CntPreferenceSwitch(
          icon: LucideIcons.eyeOff,
          title: 'Modo de privacidade',
          subtitle: 'Oculta seus dados pessoais e saldos.',
          value: masked,
          onChanged: privacy.setMasked,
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
  Widget build(BuildContext context) {
    final c = context.cnt;
    final ink = selected ? c.primary : c.textSecondary;
    final label = dark ? 'Escuro' : 'Claro';
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      child: CntPressable(
        selected: selected,
        haptic: CntHapticLevel.selection,
        borderRadius: CntRadius.panels,
        onTap: () {
          if (context.read<ThemeCubit>().isDark != dark) {
            AuthControlSheet.toggleTheme(context);
          }
        },
        child: Container(
          decoration: BoxDecoration(
            color: selected ? c.primarySoft : c.card,
            borderRadius: CntRadius.panels,
            border: Border.all(
              color: selected
                  ? c.primary
                  : c.highContrast
                  ? c.borderStrong
                  : c.borderSubtle,
              width: selected ? 2 : 1,
            ),
          ),
          padding: EdgeInsets.all(selected ? 6 : 7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: CntRadius.smallCorners,
                child: CustomPaint(
                  size: Size(
                    double.infinity,
                    context.cntDensity.compact ? 46 : 58,
                  ),
                  painter: _ThemePreview(
                    dark ? CntColors.dark : CntColors.light,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 2),
                child: Row(
                  spacing: 6,
                  children: [
                    if (MediaQuery.textScalerOf(context).scale(16) <= 24)
                      Icon(
                        dark ? LucideIcons.moon : LucideIcons.sun,
                        color: ink,
                        size: 16,
                      ),
                    Expanded(
                      child: Text(
                        label,
                        style: context.cntText.labelSemiBold.copyWith(
                          color: selected ? c.primary : c.textPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      selected ? LucideIcons.circleCheck : LucideIcons.circle,
                      size: 16,
                      color: ink,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * left, h * top, w * width, 3),
          const Radius.circular(2),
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
    final curve = Path()
      ..moveTo(w * .30, h * .78)
      ..cubicTo(w * .42, h * .75, w * .47, h * .43, w * .60, h * .59)
      ..cubicTo(w * .73, h * .75, w * .76, h * .22, w * .93, h * .31);
    final fill = Path.from(curve)
      ..lineTo(w * .93, h)
      ..lineTo(w * .30, h)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            palette.primary.withValues(alpha: .34),
            palette.primary.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      curve,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = palette.primary
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_ThemePreview oldDelegate) =>
      oldDelegate.palette != palette;
}
