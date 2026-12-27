import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Terms from the language guide that must not come back to the interface.
/// Technical names stay available in the term help and in the global search.
final _forbidden = <String, RegExp>{
  'termo interno': RegExp(
    r'\b(API|HTTP|Cloud Run|Firestore|backend|allowlist|payload|snapshot|'
    r'failover|OHLCV|lotes?)\b|\.NET\b',
    caseSensitive: false,
  ),
  'sigla ou método sem explicação': RegExp(
    r'\b(TWR|Dietz|YoC|YoY|HHI|Sharpe|VaR|Beta|IBOV|PTAX|DY|Yield on Cost)\b'
    r'|\bn=',
  ),
  'nome antigo da ação': RegExp(
    r'\b(Lançar|Aportar|lançamentos?|Lançamentos?|Aplicado)\b',
  ),
  'grafia de pontos percentuais': RegExp(r'\bpp\b'),
  'instituição fixa no texto': RegExp(r'Nubank|Investidor ?10'),
  'maiúsculas no meio do nome': RegExp(
    r'Visão Geral|Meus Ativos|Risco e Metas|Mercado ao Vivo|'
    r'Panorama de Mercado|Explorar Ativos|Outros Ativos',
  ),
};

/// Where a listed term is data, a proper name or belongs to a later wave.
const _exceptions = <String, String>{
  'lib/core/copy/cnt_terms.dart': 'nomes técnicos exibidos na ajuda',
  'lib/core/navigation/app_destination.dart': 'termos aceitos pela busca',
  'lib/app/cnt_command_bar.dart': 'termos aceitos pela busca',
  'lib/features/admin/': 'tela técnica, só para administradores',
  'lib/app/pages/foundation_overview_page.dart': 'tela técnica de diagnóstico',
  'lib/features/ai_import_export/domain/services/investidor10_preset_detector.dart':
      'formato do arquivo reconhecido',
  'lib/features/ai_import_export/domain/services/portfolio_export_service.dart':
      'cabeçalho do arquivo exportado',
  'lib/features/dividends/domain/services/payment_reconciliation.dart':
      'observação interna, não exibida',
  'lib/features/dividends/domain/services/stock_income.dart':
      'observação interna, não exibida',
  'lib/features/explore_fire_tax/presentation/pages/explore_page':
      'Explorar muda na onda 5',
  'lib/features/explore_fire_tax/presentation/widgets/explore_':
      'Explorar muda na onda 5',
  'lib/core/widgets/cnt_analytical_charts.dart': 'código do índice',
  'lib/features/market_news/presentation/bloc/market_indices_bloc.dart':
      'código do índice',
  'lib/features/market_news/presentation/widgets/market_indices_and_news_row.dart':
      'código do índice',
  'lib/features/market_news/presentation/widgets/tradingview/':
      'código do índice',
  'lib/features/market_news/presentation/widgets/bcb_macro_section.dart':
      'Mercado muda na onda 5',
  'lib/features/market_news/presentation/widgets/dados_de_mercado_widgets.dart':
      'nome do serviço citado como fonte',
  'lib/core/contracts/api_health.dart': 'identificador do contrato',
  'lib/core/network/api_health_service.dart': 'identificador do contrato',
  'lib/widgetbook/': 'catálogo interno',
};

final _literal = RegExp(
  r"'((?:[^'\\\n]|\\.)*)'|"
  r'"((?:[^"\\\n]|\\.)*)"',
);
final _interpolation = RegExp(r'\$\{[^}]*\}|\$\w+');
// Keys, routes and field names are not shown.
final _identifier = RegExp(r'^[\w\-./:?=&]*$');

List<String> _violations(String path, String source) {
  final found = <String>[];
  final lines = source.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trimLeft();
    if (RegExp('^(//|import |export |part )').hasMatch(line)) continue;
    for (final match in _literal.allMatches(line)) {
      final raw = match[1] ?? match[2] ?? '';
      final text = raw.replaceAll(_interpolation, ' ');
      if (raw.startsWith('package:') || raw.contains('/api/')) continue;
      final word = _identifier.hasMatch(text);
      for (final MapEntry(:key, :value) in _forbidden.entries) {
        if (word && !RegExp('^[A-ZÀ-Ú]').hasMatch(text)) continue;
        if (value.hasMatch(text)) found.add('$path:${i + 1} · $key · "$raw"');
      }
    }
  }
  return found;
}

void main() {
  test('nenhum termo proibido volta aos textos exibidos', () {
    final found = <String>[];
    final used = <String>{};
    for (final file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      final path = file.path.replaceAll(r'\', '/');
      final violations = _violations(path, file.readAsStringSync());
      final exception = _exceptions.keys
          .where((prefix) => path.startsWith(prefix))
          .firstOrNull;
      if (exception == null) {
        found.addAll(violations);
      } else if (violations.isNotEmpty) {
        used.add(exception);
      }
    }
    expect(found, isEmpty, reason: found.join('\n'));
    expect(
      _exceptions.keys.toSet().difference(used),
      isEmpty,
      reason: 'Remova da lista as exceções que não são mais necessárias.',
    );
  });

  test('a verificação reconhece o texto e ignora chaves e comentários', () {
    expect(_violations('a.dart', "Text('Aportar em \$ticker')"), hasLength(1));
    expect(_violations('a.dart', "label: 'YoC'"), hasLength(1));
    expect(_violations('a.dart', "json['snapshot']"), isEmpty);
    expect(_violations('a.dart', "// 'Lançar'"), isEmpty);
  });
}
