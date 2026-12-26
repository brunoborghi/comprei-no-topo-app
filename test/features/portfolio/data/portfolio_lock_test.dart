import 'dart:async';

import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_lock_native.dart'
    if (dart.library.js_interop) 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_lock_web.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:test/test.dart';

void main() {
  test(
    'a trava protege também a resolução de recibos e preserva erros',
    () async {
      final result = await withPortfolioLock('owner', () async => 42);
      expect(result, 42);
      await expectLater(
        withPortfolioLock('owner', () async => throw StateError('falha')),
        throwsStateError,
      );
      expect(await withPortfolioLock('owner', () async => true), isTrue);
    },
  );

  if (const bool.fromEnvironment('dart.library.js_interop')) {
    test(
      'filas independentes no mesmo navegador compartilham a trava por titular',
      () async {
        final one = PortfolioCommandCoordinator(null, withPortfolioLock);
        final two = PortfolioCommandCoordinator(null, withPortfolioLock);
        final started = Completer<void>();
        final release = Completer<void>();
        final order = <String>[];
        final first = one.run('a', () async {
          order.add('produto');
          started.complete();
          await release.future;
          order.add('recibo');
        });
        await started.future;
        final second = two.run('a', () async {
          order.add('compra');
        });
        await two.run('b', () async {
          order.add('outra conta');
        });
        expect(order, ['produto', 'outra conta']);
        release.complete();
        await Future.wait([first, second]);
        expect(order, ['produto', 'outra conta', 'recibo', 'compra']);
      },
    );
  }
}
