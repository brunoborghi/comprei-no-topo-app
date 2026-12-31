import 'package:comprei_no_topo_app/core/copy/platform_copy.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/shared/news/news_labels.dart';
import 'package:material_ui/material_ui.dart';

/// As notícias ou, desligadas pelo administrador, o aviso. A lista só é montada
/// com elas ligadas.
class NewsGate extends StatelessWidget {
  const NewsGate({super.key, this.title, required this.builder});

  /// O título da seção, para o aviso não perder o lugar dela.
  final String? title;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => context.settings.newsEnabled
      ? builder(context)
      : CntSectionCard(
          embedded: true,
          title: title,
          child: const CntEmptyState(
            kind: CntEmptyKind.unavailable,
            title: PlatformCopy.newsOff,
          ),
        );
}

/// Uma notícia em lista: selos, título, duas linhas do resumo, veículo e hora.
/// O que a fonte não informa não ocupa espaço.
class NewsEntry extends StatelessWidget {
  const NewsEntry(
    this.item, {
    super.key,
    this.featured = false,
    this.titleLines,
    this.summary = true,
  });

  final NewsItemEntity item;

  /// Com título de página.
  final bool featured;
  final int? titleLines;

  /// Falso onde só cabe a manchete.
  final bool summary;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final topic = newsTopicOf(item);
    final text = summary ? item.insight?.summary : null;
    final title = Text(
      item.title,
      maxLines: titleLines,
      overflow: titleLines == null ? null : TextOverflow.ellipsis,
      style: featured ? t.pageTitle.atSize(CntSpace.x6) : t.bodyStrong,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x1,
      children: [
        ?_marks(item),
        featured
            ? MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: CntTextStyles.displayScaler(context)),
                child: title,
              )
            : title,
        if (text != null)
          Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: t.body.copyWith(color: c.textSecondary),
          ),
        Text(
          [
            item.publisher,
            item.publishedAt == null
                ? 'Data não informada'
                : CntFormat.dateTimeBr(item.publishedAt),
            if (topic == null && item.category.trim().isNotEmpty) item.category,
            if (item.insight?.generated ?? false) aiLeadLabel,
          ].join(' · '),
          style: t.caption.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

/// Destaque e tipo. Nulo sem nenhum dos dois.
Widget? _marks(NewsItemEntity item) {
  final topic = newsTopicOf(item), relevant = newsIsRelevant(item);
  if (topic == null && !relevant) return null;
  return Wrap(
    spacing: CntSpace.x2,
    runSpacing: CntSpace.x1,
    children: [
      if (relevant) CntBadge.status(CntStatus.highlight),
      if (topic != null) CntBadge(topic, variant: CntBadgeVariant.outline),
    ],
  );
}

/// Abre a notícia em painel, ou em folha no celular.
Future<void> showNewsDetails(
  BuildContext context,
  NewsItemEntity item, {
  bool useRootNavigator = true,
}) => showCntRightDrawer<void>(
  context: context,
  title: 'Detalhes',
  closeLabel: 'Fechar detalhes',
  useRootNavigator: useRootNavigator,
  body: NewsDetails(item),
);

/// O conteúdo do painel. O texto da matéria fica no veículo.
class NewsDetails extends StatelessWidget {
  const NewsDetails(this.item, {super.key});

  final NewsItemEntity item;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final insight = item.insight ?? const NewsInsight();
    final link = newsLink(item.link);
    final cited = insight.sources.any((s) => newsLink(s.url) != null);
    final topic = newsTopicOf(item);
    final rows = [
      ('Veículo', item.publisher),
      (
        'Publicação',
        item.publishedAt == null
            ? 'Publicação sem data informada'
            : CntFormat.dateTimeBr(item.publishedAt),
      ),
      if (topic == null && item.category.trim().isNotEmpty)
        ('Assunto', item.category),
      if (item.relatedTickers.isNotEmpty)
        (
          'Ativos relacionados',
          item.relatedTickers.map(CntFormat.friendlyTicker).join(', '),
        ),
      if (insight.sentiment case final sentiment?)
        ('Sentimento', newsToneLabel(sentiment.tone)),
      if (item.language case final language?) ('Idioma', language),
      if (item.collectedAt case final at?) ('Coleta', CntFormat.dateTimeBr(at)),
    ];
    Widget section(String title, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(title, style: t.labelStrong)),
        const SizedBox(height: CntSpace.x1),
        ...children,
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x2,
          children: [
            ?_marks(item),
            Text(item.title, style: t.sectionTitle),
          ],
        ),
        if (insight.generated)
          const CntNotice(
            type: CntNoticeType.info,
            size: CntNoticeSize.sm,
            message: 'Resumo gerado por IA a partir das fontes.',
          ),
        if (insight.summary case final summary?)
          CntReadingWidth(child: Text(summary, style: t.body)),
        if (insight.keyPoints.isNotEmpty)
          section('Pontos principais', [
            for (final point in insight.keyPoints)
              CntReadingWidth(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: CntSpace.x1),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: CntSpace.x2,
                    children: [
                      ExcludeSemantics(child: Text('•', style: t.body)),
                      Expanded(child: Text(point, style: t.body)),
                    ],
                  ),
                ),
              ),
          ]),
        if (insight.sources.isNotEmpty)
          section('Fontes', [
            for (final (i, source) in insight.sources.indexed)
              _Source(source, divider: i < insight.sources.length - 1),
          ]),
        CntKeyValueList(
          children: [
            for (final (name, value) in rows)
              CntKeyValue(label: name, value: Text(value)),
          ],
        ),
        // Com fontes, cada uma já leva à sua matéria.
        if (!cited)
          link == null
              ? CntReadingWidth(
                  child: Text(
                    'Link da publicação indisponível.',
                    style: t.body.copyWith(color: context.cnt.textSecondary),
                  ),
                )
              : CntButton(
                  label: 'Ler na fonte',
                  trailingIcon: CntIcons.openElsewhere,
                  expand: true,
                  onPressed: () => openExternalArticle(context, link),
                ),
      ],
    );
  }
}

/// Um veículo citado. Com endereço, a linha abre a matéria fora do app.
class _Source extends StatelessWidget {
  const _Source(this.source, {required this.divider});

  final NewsSource source;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final link = newsLink(source.url);
    final note = [
      if (source.publishedAt case final at?) CntFormat.dateTimeBr(at),
      if (link == null) 'Link indisponível',
    ].join(' · ');
    final row = CntDataRow(
      divider: divider,
      arrow: false,
      onTap: link == null ? null : () => openExternalArticle(context, link),
      child: Row(
        spacing: CntSpace.x2,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(source.name, style: t.bodyStrong),
                if (note.isNotEmpty)
                  Text(note, style: t.caption.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          if (link != null)
            Icon(
              CntIcons.openElsewhere,
              size: CntSize.iconSm,
              color: c.textSecondary,
              semanticLabel: 'Abre em outra janela',
            ),
        ],
      ),
    );
    return link == null
        ? MergeSemantics(child: row)
        : Semantics(link: true, child: row);
  }
}
