import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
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
class CntCommandBar extends StatefulWidget {
  const CntCommandBar({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => const CntCommandBar(),
    );
  }

  @override
  State<CntCommandBar> createState() => _CntCommandBarState();
}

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
    final q = _queryCtrl.text.trim().toLowerCase();
    final assets = context.read<PortfolioBloc>().state.snapshot.assets;

    final matchedSections = AppDestination.values.where((d) {
      if (q.isEmpty) return true;
      return d.label.toLowerCase().contains(q) ||
          d.subtitle.toLowerCase().contains(q) ||
          d.group.label.toLowerCase().contains(q);
    }).toList(growable: false);

    final matchedAssets = assets.where((a) {
      if (q.isEmpty) return true;
      return a.ticker.toLowerCase().contains(q) ||
          a.name.toLowerCase().contains(q) ||
          a.sector.toLowerCase().contains(q);
    }).take(6).toList(growable: false);

    final quickActions = <({
      IconData icon,
      String title,
      String subtitle,
      VoidCallback onTap,
    })>[
      (
        icon: LucideIcons.plus,
        title: 'Novo lançamento (+ Lançar)',
        subtitle: 'Registrar compra, venda, aporte ou provento',
        onTap: () {
          Navigator.of(context).pop();
          QuickComposerSheet.show(context);
        },
      ),
      (
        icon: LucideIcons.fileSpreadsheet,
        title: 'Importar / Exportar Carteira',
        subtitle: 'Planilha XLSX, CSV PT-BR ou Backup JSON',
        onTap: () {
          Navigator.of(context).pop();
          SmartImportExportSheet.show(context);
        },
      ),
      (
        icon: LucideIcons.landmark,
        title: 'Previdência / Produtos Customizados',
        subtitle: 'Cadastrar curvas CDI, IPCA+ ou Prefixado',
        onTap: () {
          Navigator.of(context).pop();
          CustomProductsOverlay.show(context);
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
        title: 'Alternar Tema (Obsidian Dark / Editorial Light)',
        subtitle: 'Mudar aparência global da interface',
        onTap: () {
          context.read<ThemeCubit>().toggleTheme();
          Navigator.of(context).pop();
        },
      ),
      (
        icon: LucideIcons.settings,
        title: 'Abrir Conta, Nuvem & Preferências',
        subtitle: 'ControlSheet (login Google, sincronização e status)',
        onTap: () {
          Navigator.of(context).pop();
          AuthControlSheet.show(context);
        },
      ),
    ].where((act) {
      if (q.isEmpty) return true;
      return act.title.toLowerCase().contains(q) ||
          act.subtitle.toLowerCase().contains(q);
    }).toList(growable: false);

    return Dialog(
      backgroundColor: c.card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 48),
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
                        hintText: 'Ir para seção, buscar ativo ou executar ação...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: c.elevated,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text('ESC', style: t.kbdShortcut),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: c.borderSubtle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  if (quickActions.isNotEmpty) ...[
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
                  if (matchedAssets.isNotEmpty) ...[
                    _GroupLabel('ATIVOS DA CARTEIRA'),
                    for (final asset in matchedAssets)
                      ListTile(
                        dense: true,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        leading: CntAssetMonogram(
                          ticker: asset.ticker,
                          brandCode: asset.brandCode,
                          accentColor:
                              CntColors.assetClassColors[asset.assetClass.label],
                          size: 28,
                        ),
                        title: Text(asset.ticker, style: t.bodySemiBold),
                        subtitle: Text(
                          '${asset.name} · ${asset.assetClass.label}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.micro,
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          context.go(
                            '${AppDestination.ativos.path}?ticker=${Uri.encodeComponent(asset.ticker)}',
                          );
                        },
                      ),
                    const SizedBox(height: 10),
                  ],
                  if (matchedSections.isNotEmpty) ...[
                    _GroupLabel('NAVEGAÇÃO'),
                    for (final dest in matchedSections)
                      ListTile(
                        dense: true,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        leading: Icon(
                          dest.icon,
                          size: 16,
                          color: c.textSecondary,
                        ),
                        title: Text(dest.label, style: t.bodySemiBold),
                        subtitle: Text(dest.subtitle, style: t.micro),
                        onTap: () {
                          Navigator.of(context).pop();
                          context.go(dest.path);
                        },
                      ),
                  ],
                  if (quickActions.isEmpty &&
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
