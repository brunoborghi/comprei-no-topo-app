import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/shared/news/news_views.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Notícias com resumo e filtros. Da Onda 1 de `brapi-acompanhamento`.
const panoramaNoticiasScreens = <ScreenStory>[
  ScreenStory('Panorama, Notícias com resumo', [
    ScreenState('Pronto', _ready),
    ScreenState('Fonte dos resumos indisponível', _sourceDown),
    ScreenState('Painel com fontes', _panel),
    ScreenState('Painel de manchete sem resumo', _plainPanel),
  ]),
];

Widget _ready(BuildContext _) =>
    const NewsStory(NewsStoryKind.ready, key: ValueKey('pronto'));
Widget _sourceDown(BuildContext _) =>
    const NewsStory(NewsStoryKind.sourceDown, key: ValueKey('sem-fonte'));
Widget _panel(BuildContext _) =>
    const NewsStory(NewsStoryKind.panel, key: ValueKey('painel'));
Widget _plainPanel(BuildContext _) =>
    const NewsStory(NewsStoryKind.plainPanel, key: ValueKey('painel-simples'));

enum NewsStoryKind {
  ready,

  /// Só manchetes do feed de reserva.
  sourceDown,
  panel,
  plainPanel,
}

class NewsStory extends StatelessWidget {
  const NewsStory(this.kind, {super.key});

  final NewsStoryKind kind;

  @override
  Widget build(BuildContext context) => switch (kind) {
    NewsStoryKind.ready => PanoramaPreview(
      PanoramaSection.noticias,
      news: FeedItems(catalogNews, partial: true),
    ),
    NewsStoryKind.sourceDown => PanoramaPreview(
      PanoramaSection.noticias,
      news: FeedItems(
        catalogNews.where((item) => item.insight == null),
        partial: true,
        unavailable: const ['brapi'],
      ),
    ),
    NewsStoryKind.panel => _Panel(newsStoryFull),
    NewsStoryKind.plainPanel => _Panel(newsStoryPlain),
  };
}

/// O conteúdo do painel lateral, na largura dele.
class _Panel extends StatelessWidget {
  const _Panel(this.item);

  final NewsItemEntity item;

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
              : AppLayoutTokens.drawerWidth(width),
          child: CntCardSurface(child: NewsDetails(item)),
        ),
      ),
    );
  }
}

/// Tudo fictício. Do item completo ao que só tem manchete.
final newsStoryFull = NewsItemEntity(
  id: 'completa',
  title: 'Companhia Fictícia supera a própria projeção no trimestre',
  publisher: 'Veículo Um',
  link: 'https://example.com/fonte-1',
  publishedAt: DateTime.utc(2026, 12, 30, 14),
  collectedAt: DateTime.utc(2026, 12, 30, 15),
  category: 'Carteira',
  relatedTickers: const ['CNTA3', 'CNTA4'],
  source: 'brapi',
  insight: NewsInsight(
    eventType: NewsEventType.earnings,
    sentiment: const NewsSentiment(NewsTone.positive, score: .6),
    importance: 5,
    summary:
        'A companhia fictícia divulgou lucro maior que o do ano anterior, com '
        'receita em alta nas duas divisões. A administração manteve a projeção '
        'para 2027 e disse que o investimento em novas fábricas segue no ritmo '
        'previsto, sem emissão de ações.',
    keyPoints: const [
      'Receita cresceu nas duas divisões.',
      'A projeção para 2027 não mudou.',
      'O investimento segue sem emissão de ações.',
    ],
    sources: [
      NewsSource(
        'Veículo Um',
        url: 'https://example.com/fonte-1',
        publishedAt: DateTime.utc(2026, 12, 30, 14),
      ),
      NewsSource(
        'Veículo Dois',
        url: 'https://example.com/fonte-2',
        publishedAt: DateTime.utc(2026, 12, 30, 13, 20),
      ),
      const NewsSource('Veículo Três'),
    ],
    generated: true,
  ),
);

final newsStoryPlain = NewsItemEntity(
  id: 'reserva',
  title: 'Bolsa fecha estável em dia de poucos negócios',
  publisher: 'Portal de Exemplo',
  link: 'https://example.com/reserva',
  publishedAt: DateTime.utc(2026, 12, 30, 12),
  collectedAt: DateTime.utc(2026, 12, 30, 15),
  category: 'Brasil / B3',
  relatedTickers: const [],
  source: 'rss',
);

final catalogNews = [
  newsStoryFull,
  NewsItemEntity(
    id: 'regulacao',
    title: 'Regulador abre consulta sobre tarifas de energia',
    publisher: 'Veículo Dois',
    link: 'https://example.com/regulacao',
    publishedAt: DateTime.utc(2026, 12, 30, 13),
    category: 'Brasil / B3',
    relatedTickers: const ['CNTB3'],
    source: 'brapi',
    insight: const NewsInsight(
      eventType: NewsEventType.legalRegulatory,
      sentiment: NewsSentiment(NewsTone.mixed),
      importance: 4,
      summary: 'A consulta vai até março e pode mudar o cálculo do reajuste.',
      sources: [
        NewsSource('Veículo Dois', url: 'https://example.com/regulacao'),
      ],
      generated: true,
    ),
  ),
  newsStoryPlain,
  NewsItemEntity(
    id: 'proventos',
    title: 'Fundo Fictício anuncia o rendimento de dezembro',
    publisher: 'Veículo Um',
    link: 'https://example.com/proventos',
    publishedAt: DateTime.utc(2026, 12, 30, 11),
    category: 'Carteira',
    relatedTickers: const ['CNTF11'],
    source: 'brapi',
    insight: const NewsInsight(
      eventType: NewsEventType.dividends,
      importance: 2,
      summary: 'O pagamento será em janeiro, para quem tinha cotas no dia 30.',
      sources: [NewsSource('Veículo Um', url: 'https://example.com/proventos')],
    ),
  ),
];
