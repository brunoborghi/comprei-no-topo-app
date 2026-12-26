import 'dart:async';

import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'ordena intenções distintas por conta e libera a fila mesmo após erro',
    () async {
      final queue = PortfolioCommandCoordinator();
      final log = <String>[];
      final release = Completer<void>();
      final first = queue.run('a', () async {
        log.add('import');
        await release.future;
        throw StateError('falha');
      });
      final failed = expectLater(first, throwsStateError);
      final second = queue.run('a', () async {
        log.add('valuation');
      });
      final third = queue.run('a', () async {
        log.add('reset');
      });
      await queue.run('b', () async {
        log.add('other');
      });
      expect(log, ['import', 'other']);
      release.complete();
      await Future.wait([failed, second, third]);
      expect(log, ['import', 'other', 'valuation', 'reset']);
    },
  );
}
