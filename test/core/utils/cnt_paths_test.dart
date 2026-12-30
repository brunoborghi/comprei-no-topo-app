import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void open() {}

  test('os endereços', () {
    String location(CntPathTarget target) =>
        (target as CntDestinationTarget).location;
    expect(location(CntPathTarget.tops), '/travessia?tab=topos');
    expect(location(CntPathTarget.income), '/travessia?tab=renda');
    expect(location(CntPathTarget.goals), '/risco?tab=metas');
    expect(location(CntPathTarget.receivables), '/extrato?tab=a-receber');
    expect(
      location(const CntPathTarget.destination(AppDestination.ir)),
      AppDestination.ir.path,
    );
  });

  test('compras em travessia', () {
    expect(crossingsPath(2), (
      text: '2 compras em travessia',
      target: CntPathTarget.tops,
    ));
    expect(crossingsPath(1)?.text, '1 compra em travessia');
    expect(crossingsPath(0), isNull);
    expect(crossingsPath(null), isNull);
  });

  test('a maior posição, a partir de 25%', () {
    CntPath? path(double weight) => topPositionPath([
      (ticker: 'WEGE3', weightPct: 20),
      (ticker: 'ITSA4', weightPct: weight),
    ]);
    expect(path(34), (
      text: 'ITSA4 é 34% da carteira',
      target: const CntPathTarget.asset('ITSA4'),
    ));
    expect(path(25)?.text, 'ITSA4 é 25% da carteira');
    expect(path(24.99), isNull);
    expect(topPositionPath(const []), isNull);
  });

  test('próximo pagamento', () {
    expect(nextPaymentPath(DateTime(2027, 1, 5)), (
      text: 'Próximo pagamento em 05/01/2027',
      target: CntPathTarget.receivables,
    ));
    expect(nextPaymentPath(null), isNull);
  });

  test('a classe que mais paga, a partir de 50%', () {
    CntPath? path(String name, double share) => topPayingClassPath([
      (name: 'Outra', sharePct: 10),
      (name: name, sharePct: share),
    ], onOpen: open);
    expect(path('FIIs', 58), (
      text: 'FIIs pagam 58% da renda',
      target: CntPathTarget.here(open),
    ));
    expect(path('Tesouro', 50)?.text, 'Tesouro paga 50% da renda');
    expect(path('FIIs', 49.99), isNull);
    expect(topPayingClassPath(const [], onOpen: open), isNull);
  });

  test('pagamentos a receber', () {
    expect(receivablesPath(3, onOpen: open)?.text, '3 pagamentos a receber');
    expect(receivablesPath(1, onOpen: open)?.text, '1 pagamento a receber');
    expect(receivablesPath(0, onOpen: open), isNull);
  });

  test('o maior desvio da meta, a partir de 5 p.p.', () {
    CntPath? path(double drift) => goalDriftPath([
      (name: 'FIIs', driftPp: 2),
      (name: 'Ações BR', driftPp: drift),
    ]);
    expect(path(9), (
      text: 'Ações BR está 9 p.p. acima da meta',
      target: CntPathTarget.goals,
    ));
    expect(path(-12)?.text, 'Ações BR está 12 p.p. abaixo da meta');
    expect(path(5)?.text, 'Ações BR está 5 p.p. acima da meta');
    expect(path(4.99), isNull);
    expect(path(-4.99), isNull);
    expect(goalDriftPath(const []), isNull);
  });

  test('ativo da carteira', () {
    expect(ownedAssetPath('VALE3'), (
      text: 'VALE3 está na sua carteira',
      target: const CntPathTarget.asset('VALE3'),
    ));
    expect(ownedAssetPath(null), isNull);
  });

  test('próximo degrau', () {
    expect(incomeStepPath(20), (
      text: 'Faltam 20% para o próximo degrau',
      target: CntPathTarget.income,
    ));
    expect(incomeStepPath(1)?.text, 'Falta 1% para o próximo degrau');
    expect(incomeStepPath(0), isNull);
    expect(incomeStepPath(null), isNull);
  });

  test('DARF a pagar, no mês mais antigo', () {
    int? opened;
    final path = taxDuePath([12, 3], onOpen: (month) => opened = month)!;
    expect(path.text, 'Março tem DARF a pagar');
    (path.target as CntHereTarget).onOpen();
    expect(opened, 3);
    expect(taxDuePath(const [], onOpen: (_) {}), isNull);
  });
}
