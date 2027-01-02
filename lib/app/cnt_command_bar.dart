import 'dart:async';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/app/account_tools.dart';
import 'package:comprei_no_topo_app/app/arrange.dart';
import 'package:comprei_no_topo_app/features/notices/presentation/widgets/push_card.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_web_refresh.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_route.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/open_portfolio_position.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/explore_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/bench_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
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

enum _CommandTransfer {
  record,
  importExport,
  account,
  security,
  products,
  calendar,
}

final class _MarketLookup {
  const _MarketLookup(this.query);
  final String query;
}

/// Busca global, por ⌘K ou Ctrl K: ações, posições da carteira, seções e mercado.
/// Camada no alto da janela e, no celular, tela cheia.
class CntCommandBar extends StatefulWidget {
  const CntCommandBar({super.key, this.isAdmin = false});
  final bool isAdmin;

  static Future<void> show(BuildContext context, {bool isAdmin = false}) async {
    final transfer = await showCntDialog<Object>(
      context: context,
      safeArea: false,
      builder: (_) => CntCommandBar(isAdmin: isAdmin),
    );
    if (!context.mounted) return;
    // Open the next panel from the original, live route, not from the command
    // dialog that has already been popped and will soon be deactivated.
    if (transfer == _CommandTransfer.account) {
      await showAccountTools(context);
    } else if (transfer == _CommandTransfer.security) {
      await showAccountTools(context, security: true);
    } else if (transfer == _CommandTransfer.products) {
      await CustomProductsOverlay.show(context);
    } else if (transfer is PortfolioAssetEntity) {
      await openPortfolioPosition(context, transfer);
    } else if (transfer is _MarketLookup ||
        transfer == _CommandTransfer.calendar) {
      final calendar = transfer == _CommandTransfer.calendar;
      await Navigator.of(context, rootNavigator: true).push(
        CntPageRoute<void>(
          builder: (_) => _LayerPage(
            title: calendar
                ? AppDestination.noticias.label
                : AppDestination.explorar.label,
            child: calendar
                ? const NewsFocusPage(
                    initialSection: PanoramaSection.calendario,
                  )
                : ExplorePage(
                    initialTab: 'buscador',
                    initialTicker: (transfer as _MarketLookup).query,
                    alertsNotice: const PushCard(),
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

/// Página aberta por cima da moldura, com o nome e a volta à origem.
class _LayerPage extends StatelessWidget {
  const _LayerPage({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.cnt.canvas,
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: CntPageScaffold.marginFor(
                MediaQuery.sizeOf(context).width,
              ),
              vertical: CntSpace.x1_5,
            ),
            child: Row(
              spacing: CntSpace.x2,
              children: [
                CntIconButton(
                  tooltip: 'Voltar à origem',
                  icon: LucideIcons.arrowLeft,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    namesRoute: true,
                    child: Text(title, style: context.cntText.pageTitle),
                  ),
                ),
              ],
            ),
          ),
          const CntDivider(),
          Expanded(child: CntWebRefresh(child: child)),
        ],
      ),
    ),
  );
}

/// Nomes antigos dos comandos e outros termos que a busca aceita.
final _formerNames = {
  CntIcons.hideValues: _privacyNames,
  CntIcons.showValues: _privacyNames,
  LucideIcons.table2: 'Bancada',
  LucideIcons.chartCandlestick: 'Lente Preço',
  LucideIcons.building2: 'Lente Negócio',
  LucideIcons.shieldCheck:
      '${CntTerm.redeSegura.label}, redes seguras, '
      '${CntTerm.redeSegura.technical}, ponto de acesso, pontos de acesso, '
      'segurança',
};

final _privacyNames =
    'Ocultar ou mostrar valores ${CntTerm.ocultarValores.technical}';

String _searchKey(String value) => value
    .trim()
    .toLowerCase()
    .replaceAll(RegExp('[áàâã]'), 'a')
    .replaceAll(RegExp('[éê]'), 'e')
    .replaceAll('í', 'i')
    .replaceAll(RegExp('[óôõ]'), 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ç', 'c');

enum _Group {
  actions('Ações rápidas'),
  portfolio('Minha carteira'),
  sections('Ir para'),
  market('Mercado');

  const _Group(this.label);
  final String label;
}

typedef _Command = ({
  _Group group,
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

  /// Fecha a busca e vai a [path]. Com uma organização não concluída, a tela
  /// pergunta antes.
  Future<void> _go(String path) async {
    final router = GoRouter.of(context), hub = context.read<ArrangeHub?>();
    Navigator.of(context).pop();
    if (hub != null && hub.state.active && !await hub.leave()) return;
    router.go(path);
  }

  Future<void> _showBlock(HiddenBlock hidden) async {
    final hub = context.read<ArrangeHub>();
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    if (!await hub.leave()) return;
    hub.want(hidden.screen.surface.id, hidden.block.id);
    router.go(hidden.screen.path);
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

    final settings = context.settings;
    final sections = AppDestination.values
        .where((d) {
          if (d.adminOnly && !widget.isAdmin || !d.enabledIn(settings)) {
            return false;
          }
          if (q.isEmpty) return true;
          return _searchKey(d.label).contains(q) ||
              _searchKey(d.mobileLabel).contains(q) ||
              d.id == q ||
              _searchKey(d.subtitle).contains(q) ||
              d.searchNames.any((term) => _searchKey(term).contains(q)) ||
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
                for (final term in d.searchNames) _searchKey(term),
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

    // No catálogo a barra abre sem este cubit.
    final masked = context.read<PrivacyCubit?>()?.state ?? false;
    final quickActions =
        <({IconData icon, String title, String subtitle, VoidCallback onTap})>[
              (
                icon: LucideIcons.plus,
                title: 'Registrar movimentação',
                subtitle: 'Registrar compra, venda, aporte ou provento',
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
                icon: masked ? CntIcons.showValues : CntIcons.hideValues,
                title: masked
                    ? 'Mostrar valores'
                    : CntTerm.ocultarValores.label,
                subtitle: masked
                    ? 'Dinheiro e quantidades voltam à tela'
                    : 'Cobre dinheiro e quantidades na tela',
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
              if (context.read<ArrangeHub?>()?.state case ArrangeHubState(
                host: final host?,
                active: false,
              ))
                (
                  icon: LucideIcons.layoutDashboard,
                  title: 'Organizar esta tela',
                  subtitle: 'Mover, ocultar e mudar a largura dos blocos',
                  onTap: () {
                    Navigator.of(context).pop();
                    host.start();
                  },
                ),
              if (context.read<BenchCubit?>() case final bench?
                  when MediaQuery.sizeOf(context).width >=
                      CntBreakpoint.desktop.min)
                (
                  icon: LucideIcons.table2,
                  title: bench.state.enabled
                      ? 'Fechar a tabela'
                      : 'Abrir a tabela',
                  subtitle: 'Todas as colunas de Meus ativos, com atalhos',
                  onTap: () {
                    final open = !bench.state.enabled;
                    bench.setEnabled(open);
                    if (open) {
                      unawaited(_go(AppDestination.ativos.path));
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              if (context.read<LensCubit?>() case final lenses?)
                for (final lens in CntLens.values)
                  (
                    icon: lens == CntLens.price
                        ? LucideIcons.chartCandlestick
                        : LucideIcons.building2,
                    title: 'Visão ${lens.label}',
                    subtitle: lenses.state == lens
                        ? 'Em uso nas telas de análise'
                        : lens == CntLens.price
                        ? 'Preço, retorno e risco primeiro'
                        : 'Valor, resultados e proventos primeiro',
                    onTap: () {
                      lenses.setLens(lens);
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
              (
                icon: LucideIcons.shieldCheck,
                title: 'Modo rua',
                subtitle: 'Bloqueio por biometria fora das redes seguras',
                onTap: () =>
                    Navigator.of(context).pop(_CommandTransfer.security),
              ),
            ]
            .where((act) {
              if (q.isEmpty) return true;
              return _searchKey(act.title).contains(q) ||
                  _searchKey(act.subtitle).contains(q) ||
                  _searchKey(_formerNames[act.icon] ?? '').contains(q);
            })
            .toList(growable: false);

    Widget icon(IconData data) => Container(
      width: CntSize.controlSm,
      height: CntSize.controlSm,
      alignment: Alignment.center,
      decoration: CntShape.box(color: c.elevated, radius: CntRadius.controls),
      child: Icon(data, size: CntSize.iconMd, color: c.textSecondary),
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
    final hidden = [
      if (q.length >= 2 && context.read<ArrangeHub?>() != null)
        for (final found in hiddenBlocks(
          document:
              context.read<LayoutCubit?>()?.state.document ??
              const LayoutDocument(),
          lens: context.read<LensCubit?>()?.state ?? CntLens.business,
          form: CntLayoutForm.forWidth(MediaQuery.sizeOf(context).width),
          settings: settings,
        ))
          if (_searchKey('Mostrar bloco ${found.block.title}').contains(q))
            found,
    ];
    final navigation = <_Command>[
      for (final found in hidden)
        (
          group: _Group.sections,
          leading: icon(CntIcons.showValues),
          title: 'Mostrar bloco · ${found.block.title}',
          subtitle: 'Oculto em ${found.screen.surface.title}',
          onTap: () => _showBlock(found),
        ),
      for (final section in panoramaMatches)
        (
          group: _Group.sections,
          leading: icon(AppDestination.noticias.icon),
          title: section.label,
          subtitle: AppDestination.noticias.label,
          onTap: () => _go(section.path),
        ),
      for (final dest in matchedSections)
        (
          group: _Group.sections,
          leading: icon(dest.icon),
          title: dest.label,
          subtitle: dest.subtitle,
          onTap: () => _go(dest.path),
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
            group: _Group.actions,
            leading: icon(act.icon),
            title: act.title,
            subtitle: act.subtitle,
            onTap: act.onTap,
          ),
      if (exact != null) ...navigation,
      for (final asset in matchedAssets)
        (
          group: _Group.portfolio,
          leading: CntAssetLogo(
            ticker: asset.ticker,
            brandCode: asset.brandCode,
            accentColor: c.assetClassColor(asset.assetClass.label),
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
          group: _Group.market,
          leading: icon(LucideIcons.search),
          title: 'Buscar $marketQuery no mercado',
          subtitle: '${AppDestination.explorar.label} · consultar catálogo',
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
    final free = media.size.height - media.viewInsets.bottom;
    final full = media.size.width < CntBreakpoint.tablet.min;
    final hints = !full && free >= 450 && media.textScaler.scale(1) <= 1.3;
    final edge = full ? CntSpace.x4 : CntSpace.x5;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(edge, 0, CntSpace.x2, 0),
          child: _field(full: full, count: commands.length, choose: choose),
        ),
        const CntDivider(),
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(
              CntSpace.x2,
              CntSpace.x1,
              CntSpace.x2,
              CntSpace.x3,
            ),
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
                        padding: const EdgeInsets.fromLTRB(
                          CntSpace.x3,
                          CntSpace.x4,
                          CntSpace.x3,
                          CntSpace.x1,
                        ),
                        child: Text(
                          'Nada encontrado para “${_queryCtrl.text.trim()}”.',
                          style: t.body.copyWith(color: c.textSecondary),
                        ),
                      ),
                    ),
                  if (heading) _GroupLabel(command.group.label),
                  ListenableBuilder(
                    key: _rows.putIfAbsent(index, () => GlobalKey()),
                    listenable: Listenable.merge([_selected, _input]),
                    builder: (_, _) => _CommandRow(
                      key: command.group == _Group.market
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
        if (hints) ...[
          const CntDivider(),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: edge,
              vertical: CntSpace.x3,
            ),
            child: const Wrap(
              spacing: CntSpace.x5,
              runSpacing: CntSpace.x2,
              children: [
                CntKbdHint(['↑', '↓'], 'navegar'),
                CntKbdHint(['Enter'], 'abrir'),
                CntKbdHint(['Esc'], 'fechar'),
              ],
            ),
          ),
        ],
      ],
    );
    final surface = Semantics(
      namesRoute: true,
      label: 'Busca',
      explicitChildNodes: true,
      child: CntGround(
        CntGroundTone.surface,
        child: Material(type: MaterialType.transparency, child: content),
      ),
    );
    if (full) {
      return ColoredBox(
        color: CntElevation.floating.surface(c),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
            child: surface,
          ),
        ),
      );
    }
    // A barra fica no alto, para a lista crescer e encolher sem mover o campo.
    final top = math.max(media.padding.top, media.size.height * .12);
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.only(top: top),
        child: Container(
          width: CntSize.dialogWide,
          height: (free - top - CntSpace.x6).clamp(0.0, _maxHeight),
          decoration: CntElevation.floating.decoration(c, CntRadius.dialogs),
          child: ClipRSuperellipse(
            borderRadius: CntRadius.dialogs,
            child: surface,
          ),
        ),
      ),
    );
  }

  static const _maxHeight = 560.0;

  Widget _field({
    required bool full,
    required int count,
    required VoidCallback choose,
  }) {
    void close() => Navigator.of(context).pop();
    return Row(
      children: [
        Expanded(
          child: Focus(
            canRequestFocus: false,
            onKeyEvent: (_, event) => _onKey(event, count, choose),
            child: CntSearchField.command(
              hint: 'Ativo, seção ou ação',
              controller: _queryCtrl,
              focusNode: _input,
              autofocus: true,
              keepFocus: true,
              onChanged: (value) {
                _queryChanged(value);
                // O botão de limpar devolve o cursor ao campo.
                if (value.isEmpty) _input.requestFocus();
              },
              onSubmitted: (_) => choose(),
            ),
          ),
        ),
        if (full)
          CntIconButton(
            icon: CntIcons.close,
            tooltip: 'Fechar busca',
            onPressed: close,
          )
        else
          CntTooltip(
            message: 'Fechar busca',
            excludeFromSemantics: true,
            child: Semantics(
              button: true,
              label: 'Fechar busca',
              child: CntTapTarget(
                onTap: close,
                builder: (_, states) => CntFocusRing(
                  focused: states.contains(WidgetState.focused),
                  borderRadius: CntRadius.tags,
                  child: const ExcludeSemantics(child: CntKbd('Esc')),
                ),
              ),
            ),
          ),
      ],
    );
  }

  KeyEventResult _onKey(KeyEvent event, int count, VoidCallback choose) {
    // Let the clear button, IME and platform editing shortcuts handle their own
    // keys when the text field isn't active.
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
        _move(1, count);
      case LogicalKeyboardKey.arrowUp:
        _move(-1, count);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        if (event is KeyDownEvent) choose();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }
}

class _CommandRow extends StatelessWidget {
  const _CommandRow({super.key, required this.command, required this.selected});

  final _Command command;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final market = command.group == _Group.market;
    return Semantics(
      button: true,
      selected: selected,
      // O foco fica no campo. No alto contraste, a linha ativa ganha o anel.
      child: CntFocusRing(
        focused: selected && c.highContrast,
        borderRadius: CntRadius.controls,
        inset: true,
        child: DecoratedBox(
          decoration: CntShape.box(
            radius: CntRadius.controls,
            color: selected ? c.primarySoft : null,
          ),
          child: CntPressable(
            onTap: command.onTap,
            haptic: CntHapticLevel.selection,
            borderRadius: CntRadius.controls,
            focusInset: true,
            pressedScale: CntPressable.pressScale,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: CntSize.touch),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CntSpace.x3,
                  vertical: CntSpace.x2,
                ),
                child: Row(
                  spacing: CntSpace.x3,
                  children: [
                    command.leading,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            command.title,
                            maxLines: market ? 3 : null,
                            overflow: market ? TextOverflow.ellipsis : null,
                            style: t.bodyStrong,
                          ),
                          Text(
                            command.subtitle,
                            style: t.caption.copyWith(color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      Icon(
                        LucideIcons.cornerDownLeft,
                        size: CntSize.iconSm,
                        color: c.primary,
                      )
                    else
                      const SizedBox(width: CntSize.iconSm),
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

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        CntSpace.x3,
        CntSpace.x3,
        CntSpace.x3,
        CntSpace.x1_5,
      ),
      child: Text(text, style: context.cntText.overline),
    ),
  );
}
