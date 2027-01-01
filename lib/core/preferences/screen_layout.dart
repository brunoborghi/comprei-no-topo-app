import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:equatable/equatable.dart';

/// Largura de um bloco na grade de 12 colunas.
enum CntSpan {
  third(4, 'third', 'Terço'),
  half(6, 'half', 'Meia'),
  twoThirds(8, 'two-thirds', 'Dois terços'),
  full(12, 'full', 'Inteira');

  const CntSpan(this.columns, this.value, this.label);
  final int columns;
  final String value, label;

  static CntSpan? fromStored(Object? raw) =>
      values.where((span) => span.value == raw).firstOrNull;
}

/// Onde o bloco fica quando a tela tem coluna lateral.
enum BlockRegion { main, side }

/// A forma de tela. Cada uma guarda o próprio arranjo. Quem decide é a largura
/// da janela, e não a do bloco.
enum CntLayoutForm {
  phone('Celular'),
  large('Tela larga');

  const CntLayoutForm(this.label);
  final String label;

  static const _largeMin = 768;

  static CntLayoutForm forWidth(double width) =>
      width < _largeMin ? phone : large;
}

/// O que um bloco permite. O [id] vai para a conta: não muda nem é reaproveitado.
final class BlockSpec extends Equatable {
  const BlockSpec({
    required this.id,
    required this.title,
    this.span = CntSpan.full,
    this.spans = const {CntSpan.full},
    this.minWidth = 0,
    this.hideable = true,
    this.region = BlockRegion.main,
    this.sideable = false,
  });

  final String id;

  /// Nome no menu, na lista de ocultos e na busca.
  final String title;
  final CntSpan span;

  /// Larguras permitidas. A padrão vale mesmo fora desta lista.
  final Set<CntSpan> spans;

  /// Menor largura útil, em pixels lógicos, com texto a 100%.
  final double minWidth;
  final bool hideable;
  final BlockRegion region;
  final bool sideable;

  bool allows(CntSpan value) => value == span || spans.contains(value);

  BlockSpec withSpan(CntSpan value) => value == span
      ? this
      : BlockSpec(
          id: id,
          title: title,
          span: value,
          spans: {...spans, span},
          minWidth: minWidth,
          hideable: hideable,
          region: region,
          sideable: sideable,
        );

  @override
  List<Object?> get props => [
    id,
    title,
    span,
    spans,
    minWidth,
    hideable,
    region,
    sideable,
  ];
}

/// Uma parte organizável de uma tela: os blocos, as abas ou os indicadores.
final class CntArrangeSurface {
  const CntArrangeSurface({
    required this.id,
    required this.title,
    required this.specs,
    required this.defaults,
    this.defaultSpans,
    this.byLens = false,
    this.beside,
  });

  final String id;

  /// Nome da tela, na barra do modo.
  final String title;
  final List<BlockSpec> specs;

  /// A ordem de hoje. [CntLens] é nula quando a superfície não muda com a visão.
  final List<String> Function(CntLens? lens, CntLayoutForm form) defaults;

  /// Larguras padrão que mudam com a visão ou com a forma.
  final Map<String, CntSpan> Function(CntLens? lens, CntLayoutForm form)?
  defaultSpans;

  /// Cada visão guarda o próprio arranjo.
  final bool byLens;

  /// Quantos blocos da área principal dividem a linha com a coluna lateral. Os
  /// demais vêm depois, na largura toda. Nulo, todos dividem.
  final int? beside;

  String keyFor(CntLens lens) => byLens ? '$id--${lens.value}' : id;

  CntLens? _variant(CntLens lens) => byLens ? lens : null;

  List<BlockSpec> specsFor(CntLens lens, CntLayoutForm form) {
    final own = defaultSpans?.call(_variant(lens), form);
    if (own == null || own.isEmpty) return specs;
    return [for (final spec in specs) spec.withSpan(own[spec.id] ?? spec.span)];
  }

  ScreenLayout resolve(
    CntLens lens,
    CntLayoutForm form,
    ScreenLayout? stored,
  ) => resolveLayout(
    specsFor(lens, form),
    defaults(_variant(lens), form),
    stored,
  );
}

/// Ordem, ocultos, larguras e coluna lateral de uma superfície.
final class ScreenLayout extends Equatable {
  ScreenLayout({
    required List<String> order,
    Set<String> hidden = const {},
    Map<String, CntSpan> spans = const {},
    Set<String>? side,
  }) : order = List.unmodifiable(order),
       hidden = Set.unmodifiable(hidden),
       spans = Map.unmodifiable(spans),
       side = side == null ? null : Set.unmodifiable(side);

  /// Ids, na ordem de leitura.
  final List<String> order;
  final Set<String> hidden;

  /// Só o que difere do padrão.
  final Map<String, CntSpan> spans;

  /// Ids na coluna lateral. Nulo num arranjo gravado, vale a região padrão.
  final Set<String>? side;

  static const maxBlocks = 40;

  ScreenLayout _with({
    List<String>? order,
    Set<String>? hidden,
    Map<String, CntSpan>? spans,
    Set<String>? side,
  }) => ScreenLayout(
    order: order ?? this.order,
    hidden: hidden ?? this.hidden,
    spans: spans ?? this.spans,
    side: side ?? this.side,
  );

  bool inSide(String id) => side?.contains(id) ?? false;

  /// O que aparece, entre os que a tela tem agora.
  List<String> visible(Set<String> present) => [
    for (final id in order)
      if (present.contains(id) && !hidden.contains(id)) id,
  ];

  /// O que a pessoa ocultou, entre os que a tela tem agora.
  List<String> hiddenIn(Set<String> present) => [
    for (final id in order)
      if (present.contains(id) && hidden.contains(id)) id,
  ];

  ScreenLayout hide(String id) => _with(hidden: {...hidden, id});

  ScreenLayout show(String id) => _with(hidden: {...hidden}..remove(id));

  /// Põe [id] antes de [next] ou, com [next] nulo, depois do último visível.
  ScreenLayout moveBefore(String id, String? next, Set<String> present) {
    if (id == next || !order.contains(id)) return this;
    final rest = [...order]..remove(id);
    final last = visible(present).where((other) => other != id).lastOrNull;
    final at = next != null
        ? rest.indexOf(next)
        : last == null
        ? 0
        : rest.indexOf(last) + 1;
    return at < 0 ? this : _with(order: rest..insert(at, id));
  }

  /// Põe [id] logo depois de [previous].
  ScreenLayout moveAfter(String id, String previous) {
    if (id == previous || !order.contains(id)) return this;
    final rest = [...order]..remove(id);
    final at = rest.indexOf(previous);
    return at < 0 ? this : _with(order: rest..insert(at + 1, id));
  }

  /// Anda [step] posições entre os visíveis da mesma região.
  ScreenLayout moveBy(String id, int step, Set<String> present) {
    final peers = visible(present)
        .where((other) => inSide(other) == inSide(id))
        .toList();
    final from = peers.indexOf(id), to = from + step;
    if (from < 0 || step == 0 || to < 0 || to >= peers.length) return this;
    return step < 0
        ? moveBefore(id, peers[to], present)
        : moveAfter(id, peers[to]);
  }

  ScreenLayout withSpan(BlockSpec spec, CntSpan span) => _with(
    spans: {...spans}
      ..remove(spec.id)
      ..addAll({if (span != spec.span) spec.id: span}),
  );

  ScreenLayout toRegion(String id, BlockRegion region) => _with(
    side: region == BlockRegion.side
        ? {...?side, id}
        : ({...?side}..remove(id)),
  );

  Map<String, Object?> toJson() {
    List<String> ids(Iterable<String> from) => from.take(maxBlocks).toList();
    return {
      'o': ids(order),
      if (hidden.isNotEmpty) 'h': ids(hidden),
      if (spans.isNotEmpty)
        's': {
          for (final MapEntry(:key, :value) in spans.entries.take(maxBlocks))
            key: value.value,
        },
      if (side case final side?) 'a': ids(side),
    };
  }

  /// Nulo quando não há uma ordem que se entenda. Um item de tipo errado é
  /// ignorado, e os demais valem.
  static ScreenLayout? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final order = _strings(raw['o']);
    if (order == null) return null;
    final spans = raw['s'];
    return ScreenLayout(
      order: order,
      hidden: {...?_strings(raw['h'])},
      spans: {
        if (spans is Map)
          for (final MapEntry(:key, :value) in spans.entries)
            if (key is String) key: ?CntSpan.fromStored(value),
      },
      side: _strings(raw['a'])?.toSet(),
    );
  }

  static List<String>? _strings(Object? raw) =>
      raw is List ? raw.whereType<String>().take(maxBlocks).toList() : null;

  @override
  List<Object?> get props => [order, hidden, spans, side];
}

/// O arranjo completo de uma superfície: o gravado, com o que ele não diz vindo
/// do padrão. Um bloco ausente da tela continua em [ScreenLayout.order]: quem
/// mostra filtra por [ScreenLayout.visible].
ScreenLayout resolveLayout(
  List<BlockSpec> specs,
  List<String> defaults,
  ScreenLayout? stored,
) {
  final known = {for (final spec in specs) spec.id: spec};
  assert(
    known.length == specs.length &&
        defaults.length == known.length &&
        defaults.every(known.containsKey),
    'A ordem padrão tem cada bloco uma vez',
  );
  final standardSide = {
    for (final spec in specs)
      if (spec.region == BlockRegion.side) spec.id,
  };
  if (stored == null) return ScreenLayout(order: defaults, side: standardSide);

  final order = stored.order.where(known.containsKey).toSet().toList();
  final placed = order.toSet();
  for (final (i, id) in defaults.indexed) {
    if (order.contains(id)) continue;
    final before = defaults
        .take(i)
        .toList()
        .reversed
        .where(order.contains)
        .firstOrNull;
    order.insert(before == null ? 0 : order.indexOf(before) + 1, id);
  }
  final side = stored.side;
  return ScreenLayout(
    order: order,
    hidden: {
      for (final id in stored.hidden)
        if (known[id]?.hideable ?? false) id,
    },
    spans: {
      for (final MapEntry(:key, :value) in stored.spans.entries)
        if (known[key] case final spec?
            when value != spec.span && spec.allows(value))
          key: value,
    },
    side: {
      for (final spec in specs)
        if (side == null || !placed.contains(spec.id)
            ? standardSide.contains(spec.id)
            : spec.sideable && side.contains(spec.id))
          spec.id,
    },
  );
}

/// O que vai para a conta. Igual ao padrão, nada: a chave é apagada.
ScreenLayout? storedLayout(ScreenLayout layout, ScreenLayout standard) =>
    layout == standard ? null : layout;

/// Ordem dos destinos e telas da barra inferior do celular.
final class NavLayout extends Equatable {
  const NavLayout({this.order, this.bar});

  final List<String>? order;
  final List<String>? bar;

  static const barLength = 4, maxOrder = 16;

  bool get isEmpty => order == null && bar == null;

  Map<String, Object?> toJson() => {'order': ?order, 'bar': ?bar};

  static NavLayout? fromJson(Object? raw) {
    if (raw is! Map) return null;
    List<String>? list(Object? value) =>
        value is List && value.every((item) => item is String)
        ? value.cast<String>().take(maxOrder).toList()
        : null;
    final bar = list(raw['bar']);
    return NavLayout(
      order: list(raw['order']),
      bar: bar?.length == barLength ? bar : null,
    );
  }

  @override
  List<Object?> get props => [order, bar];
}

/// O campo `layout` do perfil.
final class LayoutDocument extends Equatable {
  const LayoutDocument({
    this.forms = const {},
    this.nav = const NavLayout(),
    this.foreign = false,
  });

  static const version = 1, maxSurfaces = 64;

  final Map<CntLayoutForm, Map<String, ScreenLayout>> forms;
  final NavLayout nav;

  /// Há um arranjo de versão que este app não conhece. Vale o padrão, e o app
  /// não escreve por cima.
  final bool foreign;

  bool get isEmpty => forms.isEmpty && nav.isEmpty;

  ScreenLayout? read(String key, CntLayoutForm form) => forms[form]?[key];

  /// Nulo em [changes] volta a superfície ao padrão.
  LayoutDocument apply(CntLayoutForm form, Map<String, ScreenLayout?> changes) {
    final next = {...?forms[form]};
    for (final MapEntry(:key, :value) in changes.entries) {
      if (value == null) {
        next.remove(key);
      } else {
        next[key] = value;
      }
    }
    return LayoutDocument(
      forms: {...forms, form: next}..removeWhere((_, all) => all.isEmpty),
      nav: nav,
      foreign: foreign,
    );
  }

  LayoutDocument withNav(NavLayout nav) =>
      LayoutDocument(forms: forms, nav: nav, foreign: foreign);

  Map<String, Object?> toJson() => {
    'v': version,
    for (final MapEntry(key: form, value: all) in forms.entries)
      form.name: {
        for (final MapEntry(:key, :value) in all.entries) key: value.toJson(),
      },
    if (!nav.isEmpty) 'nav': nav.toJson(),
  };

  factory LayoutDocument.fromJson(Object? raw) {
    if (raw == null) return const LayoutDocument();
    if (raw is! Map || raw['v'] != version) {
      return const LayoutDocument(foreign: true);
    }
    Map<String, ScreenLayout> surfaces(Object? map) => {
      if (map is Map)
        for (final MapEntry(:key, :value) in map.entries.take(maxSurfaces))
          if (key is String) key: ?ScreenLayout.fromJson(value),
    };
    return LayoutDocument(
      forms: {
        for (final form in CntLayoutForm.values) form: surfaces(raw[form.name]),
      }..removeWhere((_, all) => all.isEmpty),
      nav: NavLayout.fromJson(raw['nav']) ?? const NavLayout(),
    );
  }

  @override
  List<Object?> get props => [forms, nav, foreign];
}

/// O formato de chave que as regras do Firestore aceitam.
bool validLayoutKey(String key) =>
    key.length <= 48 && RegExp(r'^[a-z0-9.-]+$').hasMatch(key);
