import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:equatable/equatable.dart';

/// A navegação na ordem da pessoa. Muda só a exibição: as rotas, os grupos e os
/// ramos do roteador são os de [AppDestination].
final class NavArrangement extends Equatable {
  const NavArrangement([this.stored = const NavLayout()]);

  /// O que está na conta. Um destino desconhecido vale como ausente.
  final NavLayout stored;

  /// Os grupos que se organizam. A Administração fica fora, e por último.
  static final groups = [
    for (final group in AppNavGroup.values)
      if (group != AppNavGroup.administracao) group,
  ];

  static const home = AppDestination.visaoGeral;

  static final _known = {
    for (final item in AppDestination.values)
      if (!item.adminOnly) item.id: item,
  };

  static AppDestination of(String id) => _known[id]!;

  static List<String> _ids(Iterable<AppDestination> items) => [
    for (final item in items) item.id,
  ];

  static List<String> standard(AppNavGroup group) =>
      _ids(AppDestination.byGroup(group));

  /// [first] na ordem dada, e o que falta logo depois do vizinho dele no padrão.
  static List<String> _complete(AppNavGroup group, List<String> first) {
    final defaults = standard(group);
    return resolveLayout(
      [
        for (final id in defaults)
          BlockSpec(id: id, title: of(id).label, hideable: false),
      ],
      defaults,
      ScreenLayout(order: first),
    ).order;
  }

  /// Nula num grupo que a pessoa não mexeu.
  List<String>? _own(AppNavGroup group) {
    final own = [
      for (final id in stored.order ?? const <String>[])
        if (_known[id]?.group == group) id,
    ];
    return own.isEmpty ? null : _complete(group, own);
  }

  /// Os ids de [group], inclusive os de telas desligadas na plataforma.
  List<String> order(AppNavGroup group) => _own(group) ?? standard(group);

  /// Na barra lateral e no trilho.
  List<AppDestination> group(
    AppNavGroup group, {
    bool isAdmin = false,
    RemoteSettings settings = RemoteSettings.defaults,
  }) => group == AppNavGroup.administracao
      ? AppDestination.byGroup(group, includeAdmin: isAdmin)
      : [
          for (final id in order(group))
            if (of(id).enabledIn(settings)) of(id),
        ];

  /// As quatro telas da barra inferior. A primeira é sempre "Início". No lugar
  /// de uma que não vale entra a primeira do padrão que estiver fora.
  List<AppDestination> bar({
    RemoteSettings settings = RemoteSettings.defaults,
  }) {
    final own = stored.bar;
    if (own == null) return AppDestination.mobilePrimary;
    final seen = {home};
    final slots = [
      for (final id in own.where((id) => id != home.id))
        if (_known[id] case final item?
            when item.enabledIn(settings) && seen.add(item))
          item
        else
          null,
    ];
    final spare = AppDestination.mobilePrimary
        .where((item) => !seen.contains(item))
        .iterator;
    return [
      home,
      for (final slot in slots.take(NavLayout.barLength - 1))
        slot ?? (spare..moveNext()).current,
    ];
  }

  /// Na folha "Mais": o que não está na barra.
  List<AppDestination> more({
    bool isAdmin = false,
    RemoteSettings settings = RemoteSettings.defaults,
  }) {
    final bar = this.bar(settings: settings);
    return [
      for (final group in groups)
        // Sem ordem própria, a da folha, que não é igual à da barra lateral.
        for (final id
            in _own(group) ??
                _complete(
                  group,
                  _ids(
                    AppDestination.mobileOverflow.where(
                      (item) => item.group == group,
                    ),
                  ),
                ))
          if (of(id).enabledIn(settings) && !bar.contains(of(id))) of(id),
      if (isAdmin) AppDestination.administracao,
    ];
  }

  /// O que gravar: só os grupos e a barra que diferem do padrão. Com [bar] nula,
  /// a barra fica como está na conta.
  NavLayout toLayout({
    required Map<AppNavGroup, List<String>> orders,
    List<String>? bar,
  }) {
    final order = [
      for (final group in groups)
        if (orders[group] case final ids? when !_same(ids, standard(group)))
          ...ids,
    ];
    return NavLayout(
      order: order.isEmpty ? null : order,
      bar: bar == null
          ? stored.bar
          : _same(bar, _ids(AppDestination.mobilePrimary))
          ? null
          : bar,
    );
  }

  static bool _same(List<String> a, List<String> b) =>
      a.length == b.length && a.indexed.every((at) => at.$2 == b[at.$1]);

  @override
  List<Object?> get props => [stored];
}
