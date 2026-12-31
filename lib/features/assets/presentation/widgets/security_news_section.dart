import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/security_news_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:comprei_no_topo_app/shared/news/news_labels.dart';
import 'package:comprei_no_topo_app/shared/news/news_views.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// O encaixe das notícias do ativo no Raio-X, abaixo das abas. O Raio-X só o
/// chama para ativo com cotação. Nulo, não ocupa espaço. O espaço acima é da
/// própria seção, para sumir com ela.
Widget? securityNewsSlot(String ticker) {
  final load = ScreenFactory.loadNewsFeed();
  return load == null ? null : SecurityNewsSection(ticker: ticker, load: load);
}

/// As notícias mais recentes que citam o ativo. Sem nenhuma, some.
class SecurityNewsSection extends StatelessWidget {
  SecurityNewsSection({required this.ticker, required this.load})
    : super(key: ValueKey(ticker));

  final String ticker;
  final LoadNewsFeed load;

  /// Fecha o Raio-X que estiver em painel ou em página por cima e vai à lista.
  void _all(BuildContext context) {
    final router = GoRouter.of(context);
    Navigator.of(context)
        .popUntil((route) => route.isFirst || route.settings is Page<Object?>);
    router.go(
      '${AppDestination.noticias.path}?ticker=${Uri.encodeComponent(ticker)}',
    );
  }

  @override
  Widget build(BuildContext context) => context.settings.newsEnabled
      ? _news()
      : Padding(
          padding: EdgeInsets.only(top: context.cntDensity.sectionGap),
          child: NewsGate(
            title: 'Notícias',
            builder: (_) => const SizedBox.shrink(),
          ),
        );

  Widget _news() => BlocProvider(
    create: (_) =>
        SecurityNewsBloc(load, ticker)..add(const SecurityNewsRequested()),
    child: BlocBuilder<SecurityNewsBloc, SecurityNewsState>(
      builder: (context, state) {
        final items = state.items;
        if (!state.loading && state.failure == null && items.isEmpty) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: EdgeInsets.only(top: context.cntDensity.sectionGap),
          child: CntSectionCard(
            embedded: true,
            title: 'Notícias',
            action: items.isEmpty
                ? null
                : CntActionLink(label: 'Ver todas', onTap: () => _all(context)),
            loadingPlaceholder: state.loading ? const _Waiting() : null,
            child: state.failure != null
                ? CntLoadFailure(
                    subject: 'as notícias',
                    onRetry: () => context.read<SecurityNewsBloc>().add(
                      const SecurityNewsRequested(),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.sourceDown)
                        const CntNotice(
                          type: CntNoticeType.warning,
                          message: newsSourceNotice,
                        ),
                      for (final (i, item) in items.indexed)
                        CntDataRow(
                          divider: i < items.length - 1,
                          onTap: () => showNewsDetails(context, item),
                          child: CntReadingWidth(child: NewsEntry(item)),
                        ),
                    ],
                  ),
          ),
        );
      },
    ),
  );
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: CntSpace.x4,
    children: [
      for (var i = 0; i < 3; i++)
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x2,
          children: [CntBone(.9, CntSpace.x4), CntBone(.4, CntSpace.x3)],
        ),
    ],
  );
}
