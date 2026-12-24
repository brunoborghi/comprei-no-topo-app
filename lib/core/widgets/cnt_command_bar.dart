import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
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
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Global `⌘K` / `Ctrl+K` Command Palette matching `CommandBar.tsx` (Onda 5):
/// instant search across all 9 destinations, portfolio assets, and quick actions.
enum _CommandTransfer { record, importExport, account, products, calendar }

final class _MarketLookup {
  const _MarketLookup(this.query);
  final String query;
}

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
      await AuthControlSheet.show(context);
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
              title: Text(calendar ? 'Notícias' : 'Explorar Ativos'),
              leading: IconButton(
                tooltip: 'Voltar à origem',
                icon: const Icon(LucideIcons.arrowLeft),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ),
            body: SafeArea(
              child: calendar
                  ? const NewsFocusPage(openCalendar: true)
                  : ExplorePage(
                      initialTab: 'buscador',
                      initialTicker: (transfer as _MarketLookup).query,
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

class _CntCommandBarState extends State<CntCommandBar> {
  final TextEditingController _queryCtrl = TextEditingController();

  @override
  void dispose() {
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
                title: 'Novo lançamento (+ Lançar)',
                subtitle: 'Registrar compra, venda, aporte ou provento',
                onTap: () {
                  Navigator.of(context).pop(_CommandTransfer.record);
                },
              ),
              (
                icon: LucideIcons.fileSpreadsheet,
                title: 'Importar / Exportar Carteira',
                subtitle: 'Planilha XLSX, CSV PT-BR ou Backup JSON',
                onTap: () {
                  Navigator.of(context).pop(_CommandTransfer.importExport);
                },
              ),
              (
                icon: LucideIcons.calendar,
                title: 'Calendário de Mercado',
                subtitle: 'Abrir agenda de eventos, balanços e datas-com',
                onTap: () =>
                    Navigator.of(context).pop(_CommandTransfer.calendar),
              ),
              (
                icon: LucideIcons.landmark,
                title: 'Outros Ativos',
                subtitle: 'Previdência e curvas CDI, IPCA+ ou Prefixado',
                onTap: () {
                  Navigator.of(context).pop(_CommandTransfer.products);
                },
              ),
              (
                icon: LucideIcons.eyeOff,
                title: 'Alternar Modo Privacidade',
                subtitle: 'Ocultar ou revelar valores pessoais',
                onTap: () {
                  context.read<PrivacyCubit>().toggle();
                  Navigator.of(context).pop();
                },
              ),
              (
                icon: LucideIcons.sunMoon,
                title: 'Alternar Tema (Grafite sóbrio / Papel quente)',
                subtitle: Theme.of(context).brightness == Brightness.dark
                    ? 'Usar Papel quente em todas as telas'
                    : 'Usar Grafite sóbrio em todas as telas',
                onTap: () {
                  AuthControlSheet.toggleTheme(context);
                  Navigator.of(context).pop();
                },
              ),
              (
                icon: LucideIcons.settings,
                title: 'Abrir Conta, Nuvem & Preferências',
                subtitle: 'Ajustar tema, texto e sincronização da conta',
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

    final navigation = <Widget>[
      if (matchedSections.isNotEmpty) ...[
        _GroupLabel('NAVEGAÇÃO'),
        for (final dest in matchedSections)
          ListTile(
            dense: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            leading: Icon(dest.icon, size: 16, color: c.textSecondary),
            title: Text(dest.label, style: t.bodySemiBold),
            subtitle: Text(dest.subtitle, style: t.micro),
            onTap: () {
              Navigator.of(context).pop();
              context.go(dest.path);
            },
          ),
      ],
    ];
    return Dialog(
      backgroundColor: c.card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: c.borderStrong, width: 1),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
              child: Row(
                children: [
                  Icon(LucideIcons.search, size: 18, color: c.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _queryCtrl,
                      autofocus: true,
                      onChanged: (_) => setState(() {}),
                      style: t.body,
                      decoration: const InputDecoration(
                        hintText: 'Ativo, seção ou ação',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  if (MediaQuery.sizeOf(context).width >= 680)
                    Text('Esc', style: t.kbdShortcut),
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
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  if (exact == null && quickActions.isNotEmpty) ...[
                    _GroupLabel('AÇÕES RÁPIDAS'),
                    for (final act in quickActions)
                      ListTile(
                        dense: true,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        leading: Icon(act.icon, size: 16, color: c.primary),
                        title: Text(act.title, style: t.bodySemiBold),
                        subtitle: Text(act.subtitle, style: t.micro),
                        onTap: act.onTap,
                      ),
                    const SizedBox(height: 10),
                  ],
                  if (exact != null) ...navigation,
                  if (matchedAssets.isNotEmpty) ...[
                    _GroupLabel('MINHA CARTEIRA'),
                    for (final asset in matchedAssets)
                      ListTile(
                        dense: true,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        leading: CntAssetMonogram(
                          ticker: asset.ticker,
                          brandCode: asset.brandCode,
                          accentColor: CntColors
                              .assetClassColors[asset.assetClass.label],
                          size: 28,
                        ),
                        title: Text(
                          '${asset.ticker} · Minha posição',
                          style: t.bodySemiBold,
                        ),
                        subtitle: Text(
                          '${asset.name} · ${asset.assetClass.label}',
                          style: t.micro,
                        ),
                        onTap: () => Navigator.of(context).pop(asset),
                      ),
                    const SizedBox(height: 10),
                  ],
                  if (exact == null) ...navigation,
                  if (marketQuery.isNotEmpty &&
                      (matchedAssets.isNotEmpty ||
                          (quickActions.isEmpty && exact == null))) ...[
                    _GroupLabel('MERCADO'),
                    ListTile(
                      key: const Key('command_market_lookup'),
                      dense: true,
                      leading: Icon(
                        LucideIcons.search,
                        color: c.primary,
                        size: 18,
                      ),
                      title: Text(
                        'Buscar $marketQuery no mercado',
                        style: t.bodySemiBold,
                      ),
                      subtitle: Text(
                        'Explorar Ativos · consultar catálogo',
                        style: t.micro,
                      ),
                      onTap: () =>
                          Navigator.of(context).pop(_MarketLookup(marketQuery)),
                    ),
                  ],
                  if (marketQuery.isEmpty &&
                      quickActions.isEmpty &&
                      matchedAssets.isEmpty &&
                      matchedSections.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Text(
                        'Nenhum resultado encontrado para "${_queryCtrl.text}".',
                        textAlign: TextAlign.center,
                        style: t.label,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
      child: Text(
        text,
        style: context.cntText.micro.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.7,
        ),
      ),
    );
  }
}
