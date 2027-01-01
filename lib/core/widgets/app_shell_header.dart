part of 'app_shell.dart';

/// Título da página e ações globais, na mesma superfície da página.
class CntTopHeader extends StatelessWidget {
  const CntTopHeader({
    super.key,
    required this.destination,
    required this.isMobile,
    required this.liveQuotesCount,
    required this.quotesLoading,
    this.unreadNotices = 0,
    this.onOpenNotices,
    this.onRefreshQuotes,
    this.onOpenComposer,
    this.onOpenCommandSearch,
    this.onToggleTheme,
    this.onArrange,
  });

  final AppDestination destination;
  final bool isMobile;
  final int liveQuotesCount;
  final bool quotesLoading;
  final int unreadNotices;
  final VoidCallback? onOpenNotices;
  final VoidCallback? onRefreshQuotes;
  final VoidCallback? onOpenComposer;
  final VoidCallback? onOpenCommandSearch;
  final VoidCallback? onToggleTheme;

  /// Abre o modo Organizar. Nulo numa tela que não se organiza e enquanto o modo
  /// dura.
  final VoidCallback? onArrange;

  /// O que sobra para o título na menor largura em que ele fica na linha dos
  /// botões.
  static const _titleRoom = 96.0;

  double _longestWord(BuildContext context) {
    final words = TextPainter(
      text: TextSpan(
        text: destination.titleFor(compact: isMobile).replaceAll(' ', '\n'),
        style: context.cntText.pageTitle,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = words.maxIntrinsicWidth;
    words.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final isMasked = context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final height = isMobile
        ? AppLayoutTokens.headerHeightMobile
        : AppLayoutTokens.headerHeightDesktop;
    final title = Semantics(
      header: true,
      child: Text(
        destination.titleFor(compact: isMobile),
        maxLines: isMobile || textScale > 1.3 ? null : 1,
        overflow: isMobile || textScale > 1.3
            ? TextOverflow.clip
            : TextOverflow.ellipsis,
        // Duas linhas de 22 px cabem na barra de 56.
        style: context.cntText.pageTitle.copyWith(height: 1.08),
      ),
    );

    return LayoutBuilder(
      builder: (context, box) {
        // Use the actual space after the rail, including its animation.
        final space = box.maxWidth / textScale.clamp(1, 3);
        final showSearchText = !isMobile && space >= 820;
        final showQuotesText = !isMobile && space >= 1080;
        // O sino tira do título a largura de um botão.
        final titled = onOpenNotices == null ? 300 : 300 + CntSize.touch;
        final stacked =
            isMobile &&
            (textScale > 1.3 ||
                space < titled ||
                // O botão de organizar não parte uma palavra do título.
                onArrange != null &&
                    !destination.titleInPage &&
                    _longestWord(context) >
                        space - titled - CntSize.touch + _titleRoom);

        // Discreto: o título continua sendo o destaque da linha.
        final arrange = CntIconButton(
          icon: LucideIcons.layoutDashboard,
          tooltip: 'Organizar esta tela',
          onPressed: onArrange,
        );

        final controls = Row(
          children: [
            if (isMobile) ...[
              const _ShellBrand(24),
              const SizedBox(width: CntSpace.x2),
            ],
            if (stacked || destination.titleInPage)
              const Spacer()
            else
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title,
                    if (!isMobile && textScale <= 1.3)
                      Text(
                        destination.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.cntText.caption,
                      ),
                  ],
                ),
              ),
            if (onArrange != null && !stacked) arrange,
            SizedBox(width: isMobile ? CntSpace.x1 : CntSpace.x4),
            _SearchTrigger(wide: showSearchText, onTap: onOpenCommandSearch),
            if (!isMobile) ...[
              SizedBox(width: showSearchText ? CntSpace.x2 : 0),
              _quotes(showText: showQuotesText),
            ],
            if (onOpenNotices != null)
              CntIconButton(
                icon: LucideIcons.bell,
                tooltip: unreadNotices == 0
                    ? 'Avisos'
                    : 'Avisos, ${CntFormat.plural(unreadNotices, 'não lido', 'não lidos')}',
                badge: unreadNotices == 0
                    ? null
                    : CntCount(unreadNotices, tone: CntCountTone.alert),
                onPressed: onOpenNotices,
              ),
            CntIconButton(
              icon: isMasked ? CntIcons.hideValues : CntIcons.showValues,
              tooltip: isMasked
                  ? 'Mostrar valores'
                  : CntTerm.ocultarValores.label,
              selected: isMasked,
              onPressed: () => context.read<PrivacyCubit>().toggle(),
            ),
            if (!isMobile && onToggleTheme != null)
              CntIconButton(
                icon: c.isDarkPalette ? LucideIcons.sun : LucideIcons.moon,
                tooltip: c.isDarkPalette ? 'Tema claro' : 'Tema escuro',
                onPressed: onToggleTheme,
              ),
            SizedBox(width: isMobile ? CntSpace.x1 : CntSpace.x3),
            if (isMobile)
              CntIconButton(
                icon: CntIcons.register,
                tooltip: 'Registrar',
                kind: CntIconButtonKind.primary,
                onPressed: onOpenComposer,
              )
            else
              CntTooltip(
                message: 'Registrar movimentação',
                excludeFromSemantics: true,
                child: CntButton(
                  label: 'Registrar',
                  icon: CntIcons.register,
                  onPressed: onOpenComposer,
                ),
              ),
          ],
        );
        return Container(
          constraints: BoxConstraints(minHeight: height),
          padding: EdgeInsets.symmetric(
            // A mesma margem da página, que olha a janela.
            horizontal: CntPageScaffold.marginFor(
              MediaQuery.sizeOf(context).width,
            ),
            vertical: CntSpace.x1,
          ),
          decoration: BoxDecoration(color: c.canvas),
          child: stacked && !destination.titleInPage
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    controls,
                    const SizedBox(height: CntSpace.x1_5),
                    if (onArrange == null)
                      title
                    else
                      Row(
                        children: [
                          Expanded(child: title),
                          arrange,
                        ],
                      ),
                  ],
                )
              : controls,
        );
      },
    );
  }

  Widget _quotes({required bool showText}) {
    final help = quotesLoading
        ? 'Atualizando cotações'
        : liveQuotesCount > 0
        ? '$liveQuotesCount cotações disponíveis. Atualizar cotações.'
        : 'Atualizar cotações de mercado';
    if (!showText) {
      return CntIconButton(
        icon: CntIcons.refresh,
        tooltip: help,
        onPressed: quotesLoading ? null : onRefreshQuotes,
      );
    }
    return CntTooltip(
      message: help,
      child: CntButton.quiet(
        label: liveQuotesCount > 0 ? 'Cotações ($liveQuotesCount)' : 'Cotações',
        icon: CntIcons.refresh,
        loading: quotesLoading,
        loadingLabel: 'Atualizando…',
        onPressed: onRefreshQuotes,
      ),
    );
  }
}

/// Barra inferior do celular. Com letra grande, passa a duas linhas.
class CntMobileBottomBar extends StatefulWidget {
  const CntMobileBottomBar({
    super.key,
    required this.activeDestination,
    required this.triggeredAlertsCount,
    this.hasNewFindings = false,
    required this.onSelectDestination,
    required this.onOpenMoreSheet,
  });

  final AppDestination activeDestination;
  final int triggeredAlertsCount;
  final bool hasNewFindings;
  final ValueChanged<int> onSelectDestination;
  final VoidCallback onOpenMoreSheet;

  @override
  State<CntMobileBottomBar> createState() => _CntMobileBottomBarState();
}

class _CntMobileBottomBarState extends State<CntMobileBottomBar> {
  static final _primary = AppDestination.mobilePrimary;

  /// Uma por destino e a última de "Mais".
  final _icons = [
    for (var i = 0; i <= AppDestination.mobilePrimary.length; i++) GlobalKey(),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final mq = MediaQuery.of(context);
    final bottomInset = mq.viewPadding.bottom > mq.padding.bottom
        ? mq.viewPadding.bottom
        : mq.padding.bottom;
    final active = _primary.indexOf(widget.activeDestination);
    final textScale = mq.textScaler.scale(1);
    final split = mq.size.width < 310 * textScale;
    final height =
        (split ? CntSize.headerMobile : CntSize.bottomBar) *
        (textScale > 1.15 ? textScale.clamp(1.0, 1.4) : 1.0);

    final tabs = <Widget>[
      for (final (i, tab) in _primary.indexed)
        Expanded(
          child: _MobileBarTab(
            iconKey: _icons[i],
            icon: tab.icon,
            label: tab.mobileLabel,
            active: i == active,
            height: height,
            onTap: () => widget.onSelectDestination(tab.index),
          ),
        ),
      Expanded(
        child: _MobileBarTab(
          iconKey: _icons.last,
          icon: LucideIcons.menu,
          label: 'Mais',
          mark: _MenuMark.more(
            alerts: widget.triggeredAlertsCount,
            findings: widget.hasNewFindings,
          ),
          active: active < 0,
          height: height,
          onTap: widget.onOpenMoreSheet,
        ),
      ),
    ];
    return Container(
      padding: EdgeInsets.only(
        left: CntSpace.x1,
        right: CntSpace.x1,
        bottom: bottomInset,
      ),
      decoration: BoxDecoration(color: c.chrome),
      child: CntSlidingMark(
        selected: active < 0 ? _icons.last : _icons[active],
        paint: (canvas, icon, _) =>
            _MobileMark.paint(canvas, icon, c.chromeActiveBar),
        child: split
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(children: tabs.take(3).toList()),
                  Row(children: tabs.skip(3).toList()),
                ],
              )
            : Row(children: tabs),
      ),
    );
  }
}
