import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/shared/portfolio/news_topics.dart';

/// Importância a partir da qual a notícia é "Relevante" e leva o destaque.
const newsRelevance = 4;

bool newsIsRelevant(NewsItemEntity item) =>
    (item.insight?.importance ?? 0) >= newsRelevance;

/// O nome do tipo no selo. "Outros" não diz nada e fica sem selo.
String? newsTopicOf(NewsItemEntity item) => switch (item.insight?.eventType) {
  null || NewsEventType.other => null,
  final type => newsTopics[type.wire],
};

String newsToneLabel(NewsTone tone) => switch (tone) {
  NewsTone.positive => 'Positivo',
  NewsTone.negative => 'Negativo',
  NewsTone.neutral => 'Neutro',
  NewsTone.mixed => 'Misto',
};

/// O endereço, se dá para abrir.
String? newsLink(String? raw) {
  final link = raw?.trim() ?? '';
  return link.startsWith('http://') || link.startsWith('https://')
      ? link
      : null;
}

/// A fonte dos resumos falhou, no todo ou em parte dos ativos: a API não separa
/// os dois casos, e o texto vale para ambos.
bool newsSourceDown(List<NewsItemEntity> items) =>
    items is FeedItems<NewsItemEntity> && items.unavailable.contains('brapi');

const newsSourceNotice =
    'A fonte dos resumos não respondeu por completo. Podem faltar notícias, '
    'tipos e resumos.';
