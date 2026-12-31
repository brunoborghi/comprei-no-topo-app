import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_news_section.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama_noticias.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Notícias do ativo no Raio-X. Da Onda 1 de `brapi-acompanhamento`.
const raioXNoticiasScreens = <ScreenStory>[
  ScreenStory('Raio-X, Notícias', [
    ScreenState('Pronto', _ready),
    ScreenState('Fonte dos resumos indisponível', _sourceDown),
    ScreenState('Carregando', _loading),
    ScreenState('Falha', _failed),
    ScreenState('Sem notícias do ativo', _none),
  ]),
];

Widget _ready(BuildContext _) =>
    const SecurityNewsPreview(SecurityNewsKind.ready, key: ValueKey('pronto'));
Widget _sourceDown(BuildContext _) => const SecurityNewsPreview(
  SecurityNewsKind.sourceDown,
  key: ValueKey('sem-fonte'),
);
Widget _loading(BuildContext _) => const SecurityNewsPreview(
  SecurityNewsKind.loading,
  key: ValueKey('carregando'),
);
Widget _failed(BuildContext _) =>
    const SecurityNewsPreview(SecurityNewsKind.failed, key: ValueKey('falha'));
Widget _none(BuildContext _) =>
    const SecurityNewsPreview(SecurityNewsKind.none, key: ValueKey('vazio'));

enum SecurityNewsKind { ready, sourceDown, loading, failed, none }

/// A seção com um ativo fictício, sem rede, na largura do Raio-X.
class SecurityNewsPreview extends StatelessWidget {
  const SecurityNewsPreview(this.kind, {super.key});

  final SecurityNewsKind kind;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SingleChildScrollView(
      padding: EdgeInsets.all(CntPageScaffold.marginFor(width)),
      child: Align(
        alignment: Alignment.topRight,
        child: SizedBox(
          width: width < CntBreakpoint.tablet.min
              ? null
              : AppLayoutTokens.drawerWidth(
                  width,
                  minimum: CntPanelSize.lg.width,
                ),
          child: SecurityNewsSection(
            ticker: 'CNTA3',
            load: LoadNewsFeed(_Feed(kind)),
          ),
        ),
      ),
    );
  }
}

class _Feed implements LiveMarketRepository {
  const _Feed(this.kind);
  final SecurityNewsKind kind;

  @override
  Future<Result<FeedItems<NewsItemEntity>>> fetchNewsFeed(
    NewsFeedQuery query, {
    MarketRead? read,
  }) => switch (kind) {
    SecurityNewsKind.loading =>
      Completer<Result<FeedItems<NewsItemEntity>>>().future,
    SecurityNewsKind.failed => Future.value(const Err(NetworkFailure())),
    SecurityNewsKind.none => Future.value(
      Success(FeedItems([newsStoryPlain], partial: true)),
    ),
    SecurityNewsKind.ready => Future.value(
      Success(FeedItems(catalogSecurityNews(), partial: true)),
    ),
    SecurityNewsKind.sourceDown => Future.value(
      Success(
        FeedItems(
          catalogSecurityNews().where((item) => item.insight == null),
          partial: true,
          unavailable: const ['brapi'],
        ),
      ),
    ),
  };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Como a API responde a um ativo: as dele e, no meio, as gerais do mercado.
List<NewsItemEntity> catalogSecurityNews() => [
  for (var i = 1; i <= 6; i++) _general(i),
  newsStoryFull,
  for (var i = 1; i <= 6; i++)
    NewsItemEntity(
      id: 'ativo-$i',
      title: 'Companhia Fictícia em pauta, parte $i',
      publisher: 'Portal de Exemplo',
      link: 'https://example.com/ativo-$i',
      publishedAt: DateTime.utc(2026, 12, 30 - i, 12),
      category: 'Carteira',
      relatedTickers: const ['CNTA3'],
      source: 'yahoo',
    ),
];

NewsItemEntity _general(int i) => NewsItemEntity(
  id: 'geral-$i',
  title: 'Assunto geral do mercado $i',
  publisher: 'Portal de Exemplo',
  link: 'https://example.com/geral-$i',
  publishedAt: DateTime.utc(2026, 12, 30, 23 - i),
  category: 'Brasil / B3',
  relatedTickers: const [],
  source: 'rss',
);
