import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/nav_arrangement.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:flutter_test/flutter_test.dart';

const _investor = [
  AppNavGroup.carteira,
  AppNavGroup.mercadoENoticias,
  AppNavGroup.planejamento,
];

List<String> _ids(Iterable<AppDestination> items) => [
  for (final item in items) item.id,
];

void main() {
  const standard = NavArrangement();
  const off = RemoteSettings(riskEnabled: false, fireEnabled: false);

  test('sem arranjo, tudo na ordem de hoje', () {
    for (final settings in [RemoteSettings.defaults, off]) {
      for (final admin in [false, true]) {
        for (final group in AppNavGroup.values) {
          expect(
            standard.group(group, isAdmin: admin, settings: settings),
            AppDestination.byGroup(
              group,
              includeAdmin: admin,
              settings: settings,
            ),
          );
        }
        expect(
          standard.more(isAdmin: admin, settings: settings),
          AppDestination.mobileOverflowFor(isAdmin: admin, settings: settings),
        );
      }
      expect(standard.bar(settings: settings), AppDestination.mobilePrimary);
    }
  });

  test('a ordem vale dentro do grupo, na barra e em "Mais"', () {
    const nav = NavArrangement(
      NavLayout(order: ['proventos', 'visao-geral', 'extrato']),
    );
    final wallet = nav.group(AppNavGroup.carteira);
    expect(_ids(wallet).take(2), ['proventos', 'visao-geral']);
    expect(
      wallet.toSet(),
      AppDestination.byGroup(AppNavGroup.carteira).toSet(),
    );
    for (final group in _investor.skip(1)) {
      expect(nav.group(group), AppDestination.byGroup(group));
    }
    final more = nav.more();
    final listed = wallet.where((item) => !nav.bar().contains(item)).toList();
    expect(more.take(listed.length), listed);
  });

  test('um destino fora do grupo dele na lista não muda de grupo', () {
    const nav = NavArrangement(
      NavLayout(order: ['ir', 'extrato', 'mercado', 'visao-geral', 'fire']),
    );
    for (final group in _investor) {
      expect(nav.group(group).toSet(), AppDestination.byGroup(group).toSet());
    }
    expect(_ids(nav.group(AppNavGroup.planejamento)).first, 'ir');
  });

  test('mexer num grupo não muda os outros em "Mais"', () {
    final more = const NavArrangement(
      NavLayout(order: ['explorar', 'noticias', 'mercado']),
    ).more();
    expect(_ids(more), [
      'bussola',
      'extrato',
      'pendencias',
      'risco',
      'explorar',
      'noticias',
      'fire',
      'travessia',
      'ir',
    ]);
  });

  test('a barra troca um destino, e o que saiu aparece em "Mais"', () {
    const nav = NavArrangement(
      NavLayout(bar: ['visao-geral', 'ativos', 'proventos', 'travessia']),
    );
    expect(_ids(nav.bar()), [
      'visao-geral',
      'ativos',
      'proventos',
      'travessia',
    ]);
    final more = nav.more();
    expect(more, contains(AppDestination.mercado));
    expect(more, isNot(contains(AppDestination.travessia)));
    expect({...nav.bar(), ...more}.length, AppDestination.values.length - 1);
  });

  test('"Início" é sempre o primeiro da barra', () {
    for (final bar in [
      ['ativos', 'visao-geral', 'proventos', 'mercado'],
      ['ativos', 'proventos', 'mercado', 'ir'],
    ]) {
      final shown = NavArrangement(NavLayout(bar: bar)).bar();
      expect(shown.first, AppDestination.visaoGeral);
      expect(shown.toSet().length, NavLayout.barLength);
    }
  });

  test('a Administração fica por último e nunca entra na barra', () {
    const nav = NavArrangement(
      NavLayout(
        order: ['admin', 'ir', 'visao-geral'],
        bar: ['visao-geral', 'admin', 'proventos', 'mercado'],
      ),
    );
    expect(nav.more(isAdmin: true).last, AppDestination.administracao);
    expect(nav.more(), isNot(contains(AppDestination.administracao)));
    expect(_ids(nav.bar()), ['visao-geral', 'ativos', 'proventos', 'mercado']);
  });

  test('destino desconhecido ou repetido vale como ausente', () {
    const nav = NavArrangement(
      NavLayout(
        order: ['cofre', 'extrato', 'extrato'],
        bar: ['visao-geral', 'cofre', 'ir', 'ir'],
      ),
    );
    final wallet = nav.group(AppNavGroup.carteira);
    expect(wallet.length, AppDestination.byGroup(AppNavGroup.carteira).length);
    expect(wallet.toSet().length, wallet.length);
    expect(_ids(nav.bar()), ['visao-geral', 'ativos', 'ir', 'proventos']);
    expect(
      const NavArrangement(NavLayout(order: ['cofre'])).more(),
      standard.more(),
    );
  });

  test('tela desligada sai da barra, e a posição dela fica guardada', () {
    const nav = NavArrangement(
      NavLayout(
        order: ['risco', 'visao-geral'],
        bar: ['visao-geral', 'risco', 'proventos', 'mercado'],
      ),
    );
    expect(_ids(nav.bar(settings: off)), [
      'visao-geral',
      'ativos',
      'proventos',
      'mercado',
    ]);
    expect(nav.more(settings: off), isNot(contains(AppDestination.risco)));
    expect(nav.group(AppNavGroup.carteira).first, AppDestination.risco);
    expect(nav.bar()[1], AppDestination.risco);
  });

  test('só grava o que difere do padrão, no formato das regras', () {
    Map<AppNavGroup, List<String>> orders(NavArrangement from) => {
      for (final group in NavArrangement.groups) group: from.order(group),
    };
    expect(standard.toLayout(orders: orders(standard)), const NavLayout());

    final moved = orders(standard)
      ..[AppNavGroup.planejamento] = ['ir', 'fire', 'travessia'];
    expect(standard.toLayout(orders: moved).order, ['ir', 'fire', 'travessia']);

    final all = {
      for (final group in NavArrangement.groups)
        group: standard.order(group).reversed.toList(),
    };
    final full = standard.toLayout(
      orders: all,
      bar: ['visao-geral', 'ir', 'fire', 'travessia'],
    );
    expect(full.order!.length, lessThanOrEqualTo(NavLayout.maxOrder));
    expect(full.bar!.length, NavLayout.barLength);
    for (final id in [...full.order!, ...full.bar!]) {
      expect(id, matches(RegExp(r'^[a-z0-9-]+$')));
    }
    final back = NavArrangement(NavLayout.fromJson(full.toJson())!);
    for (final group in NavArrangement.groups) {
      expect(back.order(group), all[group]);
    }

    // Voltar a barra ao padrão apaga o campo, não grava lista menor.
    final nav = NavArrangement(full);
    expect(
      nav
          .toLayout(
            orders: orders(nav),
            bar: _ids(AppDestination.mobilePrimary),
          )
          .bar,
      isNull,
    );
    // Sem mexer na barra, ela fica como estava na conta.
    expect(nav.toLayout(orders: orders(nav)), full);
  });
}
