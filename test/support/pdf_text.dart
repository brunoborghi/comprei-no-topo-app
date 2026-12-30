import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// O texto de cada página do PDF, na ordem em que foi escrito, com um espaço
/// entre as palavras. Serve só para os PDFs do app, com fontes embarcadas.
List<String> pdfPages(Uint8List bytes) {
  final source = latin1.decode(bytes);
  final objects = <int, ({String head, String body})>{};
  for (final match in RegExp(
    r'(\d+) 0 obj\s(.*?)endobj',
    dotAll: true,
  ).allMatches(source)) {
    final text = match[2]!;
    final start = RegExp(r'stream\r?\n').firstMatch(text);
    var body = '';
    if (start != null) {
      final data = latin1.encode(
        text.substring(start.end, text.lastIndexOf('endstream')),
      );
      final head = text.substring(0, start.start);
      body = head.contains('/FlateDecode')
          ? latin1.decode(_inflate(data))
          : latin1.decode(data);
    }
    objects[int.parse(match[1]!)] = (
      head: start == null ? text : text.substring(0, start.start),
      body: body,
    );
  }

  final fonts = <String, Map<int, String>>{};
  for (final MapEntry(:key, :value) in objects.entries) {
    final map = RegExp(r'/ToUnicode\s*(\d+) 0 R').firstMatch(value.head);
    if (map == null) continue;
    fonts['/F$key'] = {
      for (final pair in RegExp(
        r'^<([0-9A-F]{4})> <([0-9A-F]{4})>$',
        multiLine: true,
      ).allMatches(objects[int.parse(map[1]!)]!.body))
        // O primeiro par é o intervalo dos códigos, não uma letra.
        if (pair[2] != 'FFFF')
          int.parse(pair[1]!, radix: 16): String.fromCharCode(
            int.parse(pair[2]!, radix: 16),
          ),
    };
  }

  final pages = <String>[];
  for (final object in objects.values) {
    if (!object.body.contains(']TJ')) continue;
    var font = const <int, String>{};
    final words = <String>[];
    for (final token in RegExp(
      r'(/F\d+) [\d.]+ Tf|\[<([0-9a-f]*)>\]TJ',
    ).allMatches(object.body)) {
      if (token[1] case final name?) {
        font = fonts[name]!;
        continue;
      }
      final hex = token[2]!;
      words.add(
        [
          for (var i = 0; i < hex.length; i += 4)
            font[int.parse(hex.substring(i, i + 4), radix: 16)]!,
        ].join(),
      );
    }
    pages.add(words.join(' '));
  }
  return pages;
}

/// O fim do bloco pode trazer uma quebra de linha que não é do fluxo.
List<int> _inflate(List<int> data) {
  final filter = RawZLibFilter.inflateFilter()..process(data, 0, data.length);
  return [
    for (var part = filter.processed(); part != null; part = filter.processed())
      ...part,
  ];
}
