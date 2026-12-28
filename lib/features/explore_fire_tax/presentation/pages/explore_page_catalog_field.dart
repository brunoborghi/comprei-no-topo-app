part of 'explore_page.dart';

/// Busca de um ativo entre os que o catálogo já trouxe.
class _CatalogField extends StatefulWidget {
  const _CatalogField({
    required this.pool,
    required this.controller,
    required this.label,
    required this.hint,
    required this.emptyAction,
    required this.onEmptyAction,
    required this.onSelected,
    this.onSubmitted,
    this.focusNode,
    this.helper,
    this.error,
    this.enabled = true,
    this.suggestAlways = false,
  });

  final List<Security> pool;
  final TextEditingController controller;
  final String label, hint, emptyAction;
  final ValueChanged<String> onEmptyAction;
  final ValueChanged<Security> onSelected;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final String? helper, error;
  final bool enabled;

  /// Mostra os primeiros ativos antes de digitar.
  final bool suggestAlways;

  @override
  State<_CatalogField> createState() => _CatalogFieldState();
}

class _CatalogFieldState extends State<_CatalogField> {
  static const _most = 6;

  /// A mesma lista enquanto nada mudar: outra faria as setas recomeçarem.
  ({List<Security> pool, String query, List<CntSuggestion<Security>> found})?
  _last;

  List<CntSuggestion<Security>> _suggest(BuildContext context, String text) {
    final query = text.trim().toLowerCase();
    final last = _last;
    if (last != null &&
        identical(last.pool, widget.pool) &&
        last.query == query) {
      return last.found;
    }
    bool has(String value) => value.toLowerCase().contains(query);
    final matches = query.isEmpty && !widget.suggestAlways
        ? const <Security>[]
        : [
            // O código vem antes do nome e do setor.
            ...widget.pool.where((s) => has(s.ticker)),
            ...widget.pool.where(
              (s) => !has(s.ticker) && (has(s.name) || has(s.sector)),
            ),
          ];
    final found = [
      for (final s in matches.take(_most))
        CntSuggestion<Security>(
          value: s,
          title: s.ticker,
          subtitle: s.name == s.ticker ? s.assetClass.label : s.name,
          accentColor: context.cnt.assetClassColor(s.assetClass.label),
          trailing: s.metric(ScreenerMetric.price) == null
              ? null
              : MarketColumn.price.cell(s),
        ),
    ];
    _last = (pool: widget.pool, query: query, found: found);
    return found;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.controller,
    builder: (context, value, _) => CntCombobox<Security>(
      label: widget.label,
      hint: widget.hint,
      helper: widget.helper,
      error: widget.error,
      enabled: widget.enabled,
      controller: widget.controller,
      focusNode: widget.focusNode,
      suggestions: _suggest(context, value.text),
      // A lista já está na memória e acompanha cada tecla.
      onSearch: (_) {},
      onSelected: widget.onSelected,
      onSubmitted: widget.onSubmitted,
      emptyAction: widget.emptyAction,
      onEmptyAction: widget.onEmptyAction,
    ),
  );
}
