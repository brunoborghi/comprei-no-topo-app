import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_insight_signals.dart';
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
    // O mês à vista não leva a lugar nenhum. Outro, sim.
    expect(taxDuePath([12, 3], shown: 3, onOpen: (_) {}), isNull);
    expect(taxDuePath([12, 3], shown: 12, onOpen: (_) {}), isNotNull);
  });

  test('o achado da área, na aba Achados', () {
    CntInsightSignal finding(String path, CntInsightArea? area) =>
        CntInsightSignal(
          id: path,
          path: path,
          text: path,
          playfulText: path,
          area: area,
        );
    final findings = [
      finding('VALE3 é 31% da carteira', null),
      finding('ITUB4 e BBDC4 andam juntos', CntInsightArea.risk),
      finding('TAEE11 paga 35% menos', CntInsightArea.income),
      finding('ITUB4 paga 22% mais', CntInsightArea.income),
    ];
    const compass = CntPathTarget.destination(
      AppDestination.bussola,
      tab: 'achados',
    );
    expect(incomeInsightPath(findings), (
      text: 'TAEE11 paga 35% menos',
      target: compass,
    ));
    expect(riskInsightPath(findings), (
      text: 'ITUB4 e BBDC4 andam juntos',
      target: compass,
    ));
    expect(incomeInsightPath(const []), isNull);
    expect(riskInsightPath([findings.first]), isNull);
  });
}
