import 'package:comprei_no_topo_app/app/account_tools.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_web_refresh.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/open_portfolio_position.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/explore_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/custom_products_overlay.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/auth_account_button.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _CommandTransfer { record, importExport, account, products, calendar }

final class _MarketLookup {
  const _MarketLookup(this.query);
  final String query;
}

/// Global ⌘K / Ctrl+K search across destinations, portfolio and quick actions.
class CntCommandBar extends StatefulWidget {
  const CntCommandBar({super.key, this.isAdmin = false});
  final bool isAdmin;

  static Future<void> show(BuildContext context, {bool isAdmin = false}) async {
    final transfer = await showDialog<Object>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => CntCommandBar(isAdmin: isAdmin),
    );
    if (!context.mounted) return;
    // Open the next panel from the original, live route, not from the command
    // dialog that has already been popped and will soon be deactivated.
    if (transfer == _CommandTransfer.account) {
      await showAccountTools(context);
    } else if (transfer == _CommandTransfer.products) {
      await CustomProductsOverlay.show(context);
    } else if (transfer is PortfolioAssetEntity) {
      await openPortfolioPosition(context, transfer);
    } else if (transfer is _MarketLookup ||
        transfer == _CommandTransfer.calendar) {
      final calendar = transfer == _CommandTransfer.calendar;
      await Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (ctx) => Scaffold(
            backgroundColor: ctx.cnt.canvas,
            appBar: AppBar(
              title: Text(
                calendar ? AppDestination.noticias.label : 'Explorar ativos',
              ),
              leading: IconButton(
                tooltip: 'Voltar à origem',
                icon: const Icon(LucideIcons.arrowLeft),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ),
            body: SafeArea(
              child: CntWebRefresh(
                child: calendar
                    ? const NewsFocusPage(
                        initialSection: PanoramaSection.calendario,
                      )
                    : ExplorePage(
                        initialTab: 'buscador',
                        initialTicker: (transfer as _MarketLookup).query,
                      ),
              ),
            ),
          ),
        ),
      );
    } else if (transfer == _CommandTransfer.record) {
      await QuickComposerSheet.show(context);
    } else if (transfer == _CommandTransfer.importExport) {
      await SmartImportExportSheet.show(context);
    }
  }

  @override
  State<CntCommandBar> createState() => _CntCommandBarState();
}

String _searchKey(String value) => value
    .trim()
    .toLowerCase()
    .replaceAll(RegExp('[áàâã]'), 'a')
    .replaceAll(RegExp('[éê]'), 'e')
    .replaceAll('í', 'i')
    .replaceAll(RegExp('[óôõ]'), 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ç', 'c');

typedef _Command = ({
  String group,
  Widget leading,
  String title,
  String subtitle,
  VoidCallback onTap,
});

class _CntCommandBarState extends State<CntCommandBar> {
  final TextEditingController _queryCtrl = TextEditingController();
  final _input = FocusNode(debugLabel: 'Busca global');
  final _scroll = ScrollController();
  final _selected = ValueNotifier<int>(-1);
  // The command set is bounded by the destinations, quick actions and six assets.
  final _rows = <int, GlobalKey>{};

  void _queryChanged(String value) {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _selected.value = value.trim().isEmpty ? -1 : 0;
    setState(() {});
  }

  void _move(int delta, int count) {
    if (count == 0 || !_queryCtrl.value.composing.isCollapsed) return;
    final next = (_selected.value + delta).clamp(0, count - 1);
    final row = _rows[next]?.currentContext;
    if (row == null) {
      // A mouse wheel gesture may have taken the active result out of cache.
      if (_scroll.hasClients) _scroll.jumpTo(0);
      _selected.value = 0;
      return;
    }
    _selected.value = next;
    Scrollable.ensureVisible(
      row,
      alignmentPolicy: delta > 0
          ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
          : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _selected.dispose();
    _queryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final q = _searchKey(_queryCtrl.text);
    final assets = context.select(
      (PortfolioBloc bloc) => bloc.state.snapshot.assets,
    );
    final marketQuery = _queryCtrl.text.trim().toUpperCase();

    final sections = AppDestination.values
        .where((d) {
          if (d.adminOnly && !widget.isAdmin) return false;
          if (q.isEmpty) return true;
          return _searchKey(d.label).contains(q) ||
              _searchKey(d.mobileLabel).contains(q) ||
              d.id == q ||
              _searchKey(d.subtitle).contains(q) ||
              d.searchTerms.any((term) => _searchKey(term).contains(q)) ||
              _searchKey(d.group.label).contains(q);
        })
        .toList(growable: false);

    final exact = sections
        .where(
          (d) =>
              q.isNotEmpty &&
              [
                d.id,
                _searchKey(d.label),
                _searchKey(d.mobileLabel),
                for (final term in d.searchTerms) _searchKey(term),
              ].contains(q),
        )
        .firstOrNull;
    final matchedSections = exact == null ? sections : [exact];

    final matchedAssets = assets
        .where((a) {
          if (q.isEmpty) return true;
          return _searchKey(a.ticker).contains(q) ||
              _searchKey(a.name).contains(q) ||
              _searchKey(a.sector).contains(q);
        })
        .take(6)
        .toList(growable: false);

    final quickActions =
        <({IconData icon, String title, String subtitle, VoidCallback onTap})>[
              (
                icon: LucideIcons.plus,
                title: 'Registrar movimentação',
                subtitle: 'Lançar compra, venda, aporte ou provento',
                onTap: () {
                  Navigator.of(context).pop(_CommandTransfer.record);
                },
              ),
              (
                icon: LucideIcons.fileSpreadsheet,
                title: 'Importar ou exportar carteira',
                subtitle: 'Planilha ou cópia de segurança',
                onTap: () {
                  Navigator.of(context).pop(_CommandTransfer.importExport);
                },
              ),
              (
                icon: LucideIcons.calendar,
                title: 'Calendário de mercado',
                subtitle: 'Agenda de resultados, proventos e economia',
                onTap: () =>
                    Navigator.of(context).pop(_CommandTransfer.calendar),
              ),
              (
                icon: LucideIcons.landmark,
                title: 'Outros ativos',
                subtitle: 'Previdência e curvas CDI, IPCA+ ou prefixado',
                onTap: () {
                  Navigator.of(context).pop(_CommandTransfer.products);
                },
              ),
              (
                icon: LucideIcons.eyeOff,
                title: 'Ocultar ou mostrar valores',
                subtitle: 'Esconde saldos e resultados na tela',
                onTap: () {
                  context.read<PrivacyCubit>().toggle();
                  Navigator.of(context).pop();
                },
              ),
              (
                icon: LucideIcons.sunMoon,
                title: 'Alternar tema (claro ou escuro)',
                subtitle: Theme.of(context).brightness == Brightness.dark
                    ? 'Usar tema claro'
                    : 'Usar tema escuro',
                onTap: () {
                  AuthControlSheet.toggleTheme(context);
                  Navigator.of(context).pop();
                },
              ),
              (
                icon: LucideIcons.settings,
                title: 'Conta e preferências',
                subtitle: 'Aparência, acessibilidade, privacidade e carteira',
                onTap: () {
                  Navigator.of(context).pop(_CommandTransfer.account);
                },
              ),
            ]
            .where((act) {
              if (q.isEmpty) return true;
              return _searchKey(act.title).contains(q) ||
                  _searchKey(act.subtitle).contains(q);
            })
            .toList(growable: false);

    Widget icon(IconData data, {bool action = false}) => DecoratedBox(
      decoration: BoxDecoration(
        color: action ? c.primarySoft : c.elevated,
        borderRadius: CntRadius.panels,
      ),
      child: SizedBox.square(
        dimension: 34,
        child: Icon(
          data,
          size: 17,
          color: action ? c.primary : c.textSecondary,
        ),
      ),
    );
    final panoramaMatches = [
      if (q.length >= 2 && exact == null)
        for (final section in PanoramaSection.values)
          if (section != PanoramaSection.noticias &&
              section != PanoramaSection.calendario &&
              _searchKey(section.label).contains(q))
            section,
    ];
    final exactPanorama = panoramaMatches.any(
      (section) => section.name == q || _searchKey(section.label) == q,
    );
    final navigation = <_Command>[
      for (final section in panoramaMatches)
        (
          group: 'NAVEGAÇÃO',
          leading: icon(AppDestination.noticias.icon),
          title: section.label,
          subtitle: AppDestination.noticias.label,
          onTap: () {
            Navigator.of(context).pop();
            context.go(section.path);
          },
        ),
      for (final dest in matchedSections)
        (
          group: 'NAVEGAÇÃO',
          leading: icon(dest.icon),
          title: dest.label,
          subtitle: dest.subtitle,
          onTap: () {
            Navigator.of(context).pop();
            context.go(dest.path);
          },
        ),
    ];
    final noLocalResults =
        q.isNotEmpty &&
        quickActions.isEmpty &&
        matchedAssets.isEmpty &&
        navigation.isEmpty;
    final commands = <_Command>[
      if (exact == null)
        for (final act in quickActions)
          (
            group: 'AÇÕES RÁPIDAS',
            leading: icon(act.icon, action: true),
            title: act.title,
            subtitle: act.subtitle,
            onTap: act.onTap,
          ),
      if (exact != null) ...navigation,
      for (final asset in matchedAssets)
        (
          group: 'MINHA CARTEIRA',
          leading: CntAssetMonogram(
            ticker: asset.ticker,
            brandCode: asset.brandCode,
            accentColor: c.assetClassColor(asset.assetClass.label),
            size: 34,
          ),
          title: '${asset.ticker} · Minha posição',
          subtitle: '${asset.name} · ${asset.assetClass.label}',
          onTap: () => Navigator.of(context).pop(asset),
        ),
      if (exact == null) ...navigation,
      if (marketQuery.isNotEmpty &&
          (matchedAssets.isNotEmpty ||
              (quickActions.isEmpty && exact == null && !exactPanorama)))
        (
          group: 'MERCADO',
          leading: icon(LucideIcons.search),
          title: 'Buscar $marketQuery no mercado',
          subtitle: 'Explorar ativos · consultar catálogo',
          onTap: () => Navigator.of(context).pop(_MarketLookup(marketQuery)),
        ),
    ];

    void choose() {
      final index = _selected.value;
      if (index >= 0 &&
          index < commands.length &&
          _queryCtrl.value.composing.isCollapsed &&
          ModalRoute.isCurrentOf(context) != false) {
        commands[index].onTap();
      }
    }

    final media = MediaQuery.of(context);
    final desktop =
        media.size.width >= 680 &&
        media.size.height - media.viewInsets.bottom >= 450 &&
        media.textScaler.scale(1) <= 1.3;
    return Dialog(
      backgroundColor: c.card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(
        borderRadius: CntRadius.dialogs,
        side: BorderSide(color: c.borderStrong),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 560),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                desktop ? 16 : 10,
                desktop ? 16 : 10,
                8,
                desktop ? 14 : 10,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Focus(
                      canRequestFocus: false,
                      onKeyEvent: (_, event) {
                        // Let the clear button, IME and platform editing shortcuts
                        // handle their own keys when the text field isn't active.
                        if (!_input.hasPrimaryFocus ||
                            !_queryCtrl.value.composing.isCollapsed ||
                            event is KeyUpEvent ||
                            HardwareKeyboard.instance.isShiftPressed ||
                            HardwareKeyboard.instance.isControlPressed ||
                            HardwareKeyboard.instance.isAltPressed ||
                            HardwareKeyboard.instance.isMetaPressed) {
                          return KeyEventResult.ignored;
                        }
                        switch (event.logicalKey) {
                          case LogicalKeyboardKey.arrowDown:
                            _move(1, commands.length);
                          case LogicalKeyboardKey.arrowUp:
                            _move(-1, commands.length);
                          case LogicalKeyboardKey.enter ||
                              LogicalKeyboardKey.numpadEnter:
                            if (event is KeyDownEvent) choose();
                          default:
                            return KeyEventResult.ignored;
                        }
                        return KeyEventResult.handled;
                      },
                      child: TextField(
                        controller: _queryCtrl,
                        autofocus: true,
                        focusNode: _input,
                        onChanged: _queryChanged,
                        onEditingComplete: () {},
                        onSubmitted: (_) => choose(),
                        style: t.body,
                        textInputAction: TextInputAction.search,
                        decoration: cntSearchDecoration(
                          context,
                          hintText: 'Ativo, seção ou ação',
                          suffixIcon: _queryCtrl.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Limpar busca',
                                  icon: const Icon(
                                    LucideIcons.circleX,
                                    size: 17,
                                  ),
                                  onPressed: () {
                                    _queryCtrl.clear();
                                    _queryChanged('');
                                    _input.requestFocus();
                                  },
                                ),
                        ).copyWith(hintMaxLines: 1),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Fechar busca',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: c.borderSubtle),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
                itemCount: commands.length,
                itemBuilder: (context, index) {
                  final command = commands[index];
                  final heading =
                      index == 0 || commands[index - 1].group != command.group;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (index == 0 && noLocalResults)
                        Semantics(
                          liveRegion: true,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(10, 14, 10, 2),
                            child: Text(
                              'Nenhuma correspondência local.',
                              style: t.label,
                            ),
                          ),
                        ),
                      if (heading) _GroupLabel(command.group),
                      ListenableBuilder(
                        key: _rows.putIfAbsent(index, () => GlobalKey()),
                        listenable: Listenable.merge([_selected, _input]),
                        builder: (_, _) => _CommandRow(
                          key: command.group == 'MERCADO'
                              ? const Key('command_market_lookup')
                              : null,
                          command: command,
                          selected: _input.hasFocus && _selected.value == index,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            if (desktop) ...[
              Divider(height: 1, color: c.borderSubtle),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Wrap(
                  spacing: 20,
                  runSpacing: 8,
                  children: [
                    _ShortcutHint('↑ ↓', 'Navegar'),
                    _ShortcutHint('Enter', 'Abrir'),
                    _ShortcutHint('Esc', 'Fechar'),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CommandRow extends StatelessWidget {
  const _CommandRow({super.key, required this.command, required this.selected});

  final _Command command;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final compact =
        MediaQuery.sizeOf(context).width < 380 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.5;
    return Semantics(
      button: true,
      selected: selected,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: CntRadius.panels,
          color: selected ? c.primarySoft : Colors.transparent,
          border: selected && c.highContrast
              ? Border.all(color: c.focus)
              : null,
        ),
        child: CntPressable(
          onTap: command.onTap,
          haptic: CntHapticLevel.selection,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 6 : 10,
              vertical: 9,
            ),
            child: Row(
              children: [
                command.leading,
                SizedBox(width: compact ? 8 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        command.title,
                        maxLines: command.group == 'MERCADO' ? 3 : null,
                        overflow: command.group == 'MERCADO'
                            ? TextOverflow.ellipsis
                            : null,
                        style: t.bodySemiBold,
                      ),
                      const SizedBox(height: 2),
                      Text(command.subtitle, style: t.label),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? LucideIcons.cornerDownLeft
                      : LucideIcons.chevronRight,
                  size: 16,
                  color: selected ? c.primary : c.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 5),
      child: Text(
        text,
        style: context.cntText.micro.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: .7,
        ),
      ),
    ),
  );
}

class _ShortcutHint extends StatelessWidget {
  const _ShortcutHint(this.keys, this.label);
  final String keys;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.surface,
              border: Border.all(color: c.borderStrong),
              borderRadius: CntRadius.smallCorners,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(keys, style: t.labelSemiBold),
            ),
          ),
          const SizedBox(width: 6),
          Text(label, style: t.label),
        ],
      ),
    );
  }
}
