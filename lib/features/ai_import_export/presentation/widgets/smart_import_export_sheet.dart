import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/file_drop.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_choice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_file_drop.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'transfer_examples.dart';

part 'portfolio_reset_card.dart';
part 'smart_import_tab.dart';
part 'transfer_export_tab.dart';

/// Central de Importação Inteligente (JSON/CSV/XLSX com revisão Novo/Duplicado/Conflito)
/// e Exportação Multi-Formato (XLSX 5 abas, CSV PT-BR, Backup JSON).
class SmartImportExportSheet extends StatelessWidget {
  const SmartImportExportSheet({
    super.key,
    this.importFactory,
    this.exportFactory,
    this.framed = false,
  });

  static const _title = 'Arquivos da carteira';

  final FileExportBloc Function()? exportFactory;

  final SmartImportBloc Function()? importFactory;

  /// A camada em volta já traz o título e o botão de fechar.
  final bool framed;

  static Future<void> show(BuildContext context) {
    final mobile =
        MediaQuery.sizeOf(context).width < AppLayoutTokens.tabletMinWidth;
    final content = SmartImportExportSheet(
      importFactory: ScreenFactory.smartImportBloc,
      framed: mobile,
    );
    if (mobile) {
      return showCntSheet<void>(
        context: context,
        title: _title,
        scrollBody: false,
        body: content,
      );
    }
    return showCntDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(CntSpace.x6),
        constraints: const BoxConstraints(maxWidth: 920, maxHeight: 740),
        // O botão focado some quando a etapa muda. Com o foco neste escopo, Esc
        // continua a fechar.
        child: FocusScope(
          autofocus: true,
          child: CntGround(
            CntGroundTone.surface,
            child: ClipRRect(borderRadius: CntRadius.dialogs, child: content),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = context.select<PortfolioFeed, (String, bool)>(
      (b) => (b.state.ownerId, b.state.isAuthenticated),
    );
    return DefaultTabController(
      key: ValueKey(account),
      length: 2,
      child: _TransferPanel(
        factory: importFactory,
        exportFactory: exportFactory ?? ScreenFactory.fileExportBloc,
        framed: framed,
      ),
    );
  }
}

class _TransferPanel extends StatefulWidget {
  const _TransferPanel({
    required this.factory,
    required this.exportFactory,
    required this.framed,
  });
  final bool framed;
  final FileExportBloc Function() exportFactory;
  final SmartImportBloc Function()? factory;
  @override
  State<_TransferPanel> createState() => _TransferPanelState();
}

class _TransferPanelState extends State<_TransferPanel> {
  SmartImportBloc? _owned;
  late final FileExportBloc _exports;
  bool _ended = false;

  @override
  void initState() {
    super.initState();
    _exports = widget.exportFactory();
    _initialize();
  }

  // A failed import dependency must not block the independent export tab.
  void _initialize() {
    try {
      _owned = widget.factory?.call();
    } catch (_) {
      _owned = null;
    }
  }

  void _end() {
    if (_ended) return;
    _ended = true;
    _owned?.close();
    _exports.close();
  }

  @override
  void dispose() {
    _end();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = DefaultTabController.of(context);
    // A folha já traz a margem dos lados. No diálogo, é a mesma do título.
    final inset = EdgeInsets.symmetric(
      vertical: CntSpace.x4,
      horizontal: widget.framed ? 0 : CntSpace.x6,
    );
    final bloc = widget.factory == null
        ? context.read<SmartImportBloc>()
        : _owned;
    return BlocProvider.value(
      value: _exports,
      child: BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (before, after) =>
            before.ownerId != after.ownerId ||
            before.isAuthenticated != after.isAuthenticated,
        listener: (_, _) => _end(),
        child: PopScope(
          onPopInvokedWithResult: (popped, _) {
            if (popped) _end();
          },
          child: Column(
            children: [
              _TransferProgress(bloc: bloc),
              if (!widget.framed)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    CntSpace.x6,
                    CntSpace.x4,
                    CntSpace.x3,
                    0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          namesRoute: true,
                          child: Text(
                            SmartImportExportSheet._title,
                            style: context.cntText.pageTitle,
                          ),
                        ),
                      ),
                      CntIconButton(
                        icon: CntIcons.close,
                        tooltip: 'Fechar',
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                ),
              ListenableBuilder(
                listenable: tabs,
                builder: (context, _) => CntUnderlineTabs<int>.labels(
                  expand: true,
                  items: const [
                    (id: 0, label: 'Importar'),
                    (id: 1, label: 'Exportar'),
                  ],
                  selected: tabs.index,
                  onChanged: tabs.animateTo,
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    if (bloc != null)
                      BlocProvider.value(
                        value: bloc,
                        child: _SmartImportTab(inset: inset),
                      )
                    else
                      SingleChildScrollView(
                        child: CntLoadFailure(
                          subject: 'a importação',
                          cause: 'Nenhum arquivo foi enviado.',
                          onRetry: () => setState(_initialize),
                        ),
                      ),
                    _MultiFormatExportTab(inset: inset),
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

/// Trabalho que não tem andamento próprio na aba à vista.
class _TransferProgress extends StatelessWidget {
  const _TransferProgress({required this.bloc});
  final SmartImportBloc? bloc;
  @override
  Widget build(BuildContext context) {
    final exporting = context.select<FileExportBloc, bool>((b) => b.state.busy);
    final tabs = DefaultTabController.of(context);
    final reading = context.select<PortfolioFeed, bool>(
      (b) => b.state.readInProgress,
    );
    Widget indicator(SmartImportState? state) => ListenableBuilder(
      listenable: tabs,
      builder: (context, _) {
        if (tabs.index == 1 && state is SmartImportApplyingBatch) {
          return CntTopProgress(
            label:
                'Gravando parte ${state.currentChunk} de ${state.totalChunks}',
          );
        }
        if (exporting) {
          return const CntTopProgress(label: 'Preparando exportação');
        }
        if (tabs.index == 1 && reading) {
          return const CntTopProgress(label: 'Carregando carteira');
        }
        return const SizedBox.shrink();
      },
    );
    if (bloc == null) return indicator(null);
    return BlocBuilder<SmartImportBloc, SmartImportState>(
      bloc: bloc,
      builder: (_, state) => indicator(state),
    );
  }
}
