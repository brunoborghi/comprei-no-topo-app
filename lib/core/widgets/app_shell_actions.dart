part of 'app_shell.dart';

/// Entrada da busca no cabeçalho. Com espaço, tem o texto e o atalho.
class _SearchTrigger extends StatefulWidget {
  const _SearchTrigger({required this.wide, required this.onTap});

  final bool wide;
  final VoidCallback? onTap;

  @override
  State<_SearchTrigger> createState() => _SearchTriggerState();
}

class _SearchTriggerState extends State<_SearchTrigger> {
  static const _label = 'Buscar ativo ou seção';
  final _focus = FocusNode(debugLabel: 'Header action');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _open() {
    // O clique não dá foco ao controle. Sem isto, ao fechar a busca o foco não
    // teria para onde voltar.
    _focus.requestFocus();
    Future.microtask(() {
      if (mounted) widget.onTap?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap == null ? null : _open;
    if (!widget.wide) {
      return CntIconButton(
        icon: CntIcons.search,
        tooltip: _label,
        focusNode: _focus,
        onPressed: onTap,
      );
    }
    final c = context.cnt;
    return Semantics(
      button: true,
      label: _label,
      child: CntTapTarget(
        focusNode: _focus,
        haptic: CntHapticLevel.light,
        onTap: onTap,
        builder: (context, states) => CntFocusRing(
          focused: states.contains(WidgetState.focused),
          borderRadius: CntRadius.controls,
          child: cntHoverVeil(
            context,
            states,
            (veil, _) => Container(
              constraints: const BoxConstraints(minHeight: CntSize.controlMd),
              padding: const EdgeInsets.symmetric(horizontal: CntSpace.x3),
              decoration: CntShape.box(
                color: c.elevated,
                radius: CntRadius.controls,
                side: c.highContrast
                    ? BorderSide(color: c.borderControl)
                    : BorderSide.none,
              ),
              foregroundDecoration: CntShape.box(
                radius: CntRadius.controls,
                color: veil,
              ),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CntIcons.search,
                      size: CntSize.iconMd,
                      color: c.textSecondary,
                    ),
                    const SizedBox(width: CntSpace.x2),
                    Text(
                      _label,
                      style: context.cntText.label.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(width: CntSpace.x6),
                    const CntKbd.command('K'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Folha do celular com as demais seções, a conta e as ações rápidas.
class _MoreSections extends StatelessWidget {
  const _MoreSections({
    required this.shell,
    required this.active,
    this.onArrange,
    this.onArrangeMenu,
  });

  final AppShell shell;
  final AppDestination active;

  /// Abre o modo Organizar da tela em exibição. Nulo se ela não se organiza.
  final VoidCallback? onArrange;
  final VoidCallback? onArrangeMenu;

  @override
  Widget build(BuildContext context) {
    final dark = context.cnt.isDarkPalette;
    final sections = _navOf(context)
        .more(isAdmin: shell.isAdmin, settings: context.settings);
    VoidCallback? closing(VoidCallback? action) => action == null
        ? null
        : () {
            Navigator.of(context).pop();
            action();
          };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntActionGroup(
          primary: CntButton.secondary(
            label: 'Conta e preferências',
            size: CntControlSize.sm,
            icon: shell.isAccountConnected
                ? LucideIcons.userCheck
                : LucideIcons.settings,
            onPressed: closing(shell.onOpenAccountSheet),
          ),
          secondary: [
            CntButton.quiet(
              label: dark ? 'Tema claro' : 'Tema escuro',
              size: CntControlSize.sm,
              icon: dark ? LucideIcons.sun : LucideIcons.moon,
              onPressed: closing(
                shell.onToggleTheme ?? context.read<ThemeCubit>().toggleTheme,
              ),
            ),
          ],
        ),
        if (onArrange != null || onArrangeMenu != null)
          Padding(
            padding: const EdgeInsets.only(top: CntSpace.x2),
            child: Wrap(
              spacing: CntSpace.x2,
              runSpacing: CntSpace.x2,
              children: [
                if (onArrange != null)
                  CntButton.quiet(
                    label: 'Organizar esta tela',
                    size: CntControlSize.sm,
                    icon: LucideIcons.layoutDashboard,
                    onPressed: closing(onArrange),
                  ),
                if (onArrangeMenu != null)
                  CntButton.quiet(
                    label: _arrangeMenuLabel,
                    size: CntControlSize.sm,
                    icon: LucideIcons.arrowUpDown,
                    onPressed: closing(onArrangeMenu),
                  ),
              ],
            ),
          ),
        for (final (i, item) in sections.indexed) ...[
          if (i == 0 || sections[i - 1].group != item.group)
            _SheetHeading(
              item.adminOnly ? 'Acesso restrito' : item.group.label,
            ),
          CntLinkCard(
            flat: true,
            icon: item.icon,
            title: item.label,
            subtitle: item.subtitle,
            selected: item == active,
            value: switch (item) {
              AppDestination.explorar when shell.triggeredAlertsCount > 0 =>
                Semantics(
                  label: _alertLabel(shell.triggeredAlertsCount),
                  excludeSemantics: true,
                  child: CntCount(
                    shell.triggeredAlertsCount,
                    tone: CntCountTone.alert,
                  ),
                ),
              AppDestination.bussola when shell.hasNewFindings => Semantics(
                label: _MenuMark.findings.label,
                child: CntCount.dot(tone: _MenuMark.findings.tone),
              ),
              _ => null,
            },
            onTap: closing(() => shell.onSelectDestination(item.index)),
          ),
        ],
        const _SheetHeading('Ações rápidas'),
        const SizedBox(height: CntSpace.x1),
        CntActionGroup(
          primary: CntButton(
            label: 'Registrar movimentação',
            icon: CntIcons.register,
            onPressed: closing(shell.onOpenComposer),
          ),
          secondary: [
            CntButton.quiet(
              label: shell.quotesLoading
                  ? 'Atualizando preços…'
                  : 'Atualizar preços',
              icon: CntIcons.refresh,
              onPressed: shell.quotesLoading
                  ? null
                  : closing(shell.onRefreshQuotes),
            ),
          ],
        ),
      ],
    );
  }
}

class _SheetHeading extends StatelessWidget {
  const _SheetHeading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: CntSpace.x4, bottom: CntSpace.x1),
    child: Semantics(
      header: true,
      child: Text(label, style: context.cntText.overline),
    ),
  );
}
