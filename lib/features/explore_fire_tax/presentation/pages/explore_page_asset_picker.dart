part of 'explore_page.dart';

extension _AssetPicker on _ExploreViewState {
  Future<void> _chooseAsset(List<Security> pool) async {
    var search = '';
    final ticker = await showDialog<String>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (ctx, update) {
          final results = pool
              .where(
                (s) => [
                  s.ticker,
                  s.name,
                  s.sector,
                ].any((v) => v.toLowerCase().contains(search)),
              )
              .toList();
          return Dialog(
            insetPadding: const EdgeInsets.all(16),
            backgroundColor: ctx.cnt.card,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520, maxHeight: 570),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Adicionar à comparação',
                            style: ctx.cntText.sectionTitle,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Fechar',
                          onPressed: () => Navigator.pop(dialog),
                          icon: const Icon(LucideIcons.x, size: 18),
                        ),
                      ],
                    ),
                    TextField(
                      autofocus: true,
                      onChanged: (v) =>
                          update(() => search = v.trim().toLowerCase()),
                      decoration: cntSearchDecoration(
                        ctx,
                        hintText: 'Ticker, nome ou setor',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${results.length} disponíveis no catálogo carregado',
                      style: ctx.cntText.label,
                    ),
                    if (results.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'Tente outro ticker ou pesquise em Explorar ativos.',
                        ),
                      ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: results.length,
                        itemBuilder: (_, i) {
                          final s = results[i];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(s.ticker),
                            subtitle: Text(
                              s.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(LucideIcons.plus, size: 18),
                            onTap: () => Navigator.pop(dialog, s.ticker),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    if (mounted && ticker != null) {
      _toggle(ticker);
    }
  }
}
