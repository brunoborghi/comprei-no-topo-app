import 'package:equatable/equatable.dart';

/// Assunto de uma notícia. [wire] é o valor da API; o nome na tela é da onda de
/// notícias.
enum NewsEventType {
  earnings('earnings'),
  dividends('dividends'),
  guidance('guidance'),
  mna('mna'),
  financing('financing'),
  buyback('buyback'),
  rating('rating'),
  analyst('analyst'),
  management('management'),
  legalRegulatory('legal_regulatory'),
  operations('operations'),
  marketMove('market_move'),
  macro('macro'),
  other('other');

  const NewsEventType(this.wire);
  final String wire;
}

enum NewsTone { positive, negative, neutral, mixed }

final class NewsSentiment extends Equatable {
  const NewsSentiment(this.tone, {this.score});
  final NewsTone tone;

  /// De -1 a 1. Nulo quando a fonte não informa.
  final double? score;

  @override
  List<Object?> get props => [tone, score];
}

final class NewsSource extends Equatable {
  const NewsSource(this.name, {this.url, this.publishedAt});
  final String name;
  final String? url;
  final DateTime? publishedAt;

  @override
  List<Object?> get props => [name, url, publishedAt];
}

/// O que a versão 3 do feed acrescenta a uma manchete. Cada campo pode faltar.
final class NewsInsight extends Equatable {
  const NewsInsight({
    this.eventType,
    this.sentiment,
    this.importance,
    this.summary,
    this.keyPoints = const [],
    this.sources = const [],
    this.generated = false,
  });

  /// Nulo também quando a API manda um tipo que este app ainda não conhece.
  final NewsEventType? eventType;
  final NewsSentiment? sentiment;

  /// De 1 a 5.
  final int? importance;
  final String? summary;
  final List<String> keyPoints;
  final List<NewsSource> sources;

  /// Resumo escrito por modelo de linguagem. A tela precisa dizer isso.
  final bool generated;

  @override
  List<Object?> get props => [
    eventType,
    sentiment,
    importance,
    summary,
    keyPoints,
    sources,
    generated,
  ];
}

/// Pedido da versão 3 do feed.
final class NewsFeedQuery extends Equatable {
  const NewsFeedQuery({
    this.tickers = const [],
    this.minImportance,
    this.eventTypes = const {},
    this.from,
    this.to,
    this.maxItems,
  });

  static const maxTickers = 105;

  final List<String> tickers;

  /// De 1 a 5. Com ele, item sem importância não vem.
  final int? minImportance;

  /// Com ele, item sem tipo não vem.
  final Set<NewsEventType> eventTypes;
  final DateTime? from, to;

  /// Para uma lista curta, como a do Raio-X. Nulo traz o feed inteiro.
  final int? maxItems;

  @override
  List<Object?> get props => [
    tickers,
    minImportance,
    eventTypes,
    from,
    to,
    maxItems,
  ];
}
