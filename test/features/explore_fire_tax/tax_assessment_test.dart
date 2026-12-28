import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_assessment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<(String, double?)>? steps(Map<String, dynamic> balance) =>
      taxWaterfall(balance)?.map((step) => (step.label, step.value)).toList();

  const gain = <String, dynamic>{
    'sales': 1000,
    'cost': 700,
    'fees': 10,
    'result': 290,
    'exempt': 0,
    'used': 90,
    'base': 200,
  };

  test('Cascata vai das vendas à base e omite parcela zerada', () {
    expect(steps(gain), [
      ('Vendas', 1000.0),
      ('Custo', -700.0),
      ('Despesas', -10.0),
      ('Resultado', null),
      ('Prejuízo usado', -90.0),
      ('Base de cálculo', null),
    ]);
  });
  test('Com prejuízo, a cascata para no resultado', () {
    final loss = steps({
      ...gain,
      'cost': 1200,
      'result': -210,
      'used': 0,
      'base': 0,
    })!;
    expect(loss.last, ('Resultado', null));
  });
  test('Etapa que não fecha com a API não aparece', () {
    expect(steps({...gain, 'cost': 650})!.first, ('Resultado', 290.0));
    expect(steps({...gain, 'cost': null, 'base': null}), isNull);
    expect(steps({...gain, 'result': null}), isNull);
    expect(steps({...gain, 'sales': 0}), isNull);
  });

  String label(
    int sales, {
    num? principal = 0,
    num? outstanding,
    num deferred = 0,
    num exempt = 0,
    num? estimate = 0,
  }) => taxMonthStatus(
    {'sales': sales},
    {
      'estimate': estimate,
      'balances': [
        <String, dynamic>{'exempt': exempt},
      ],
      'settlement': <String, dynamic>{
        'principal': principal,
        'outstanding': outstanding,
        'deferred': deferred,
      },
    },
  ).label;

  test('Selo do mês segue o fechamento da API', () {
    expect(label(0), 'Sem vendas');
    expect(label(0, principal: null), 'Sem vendas');
    expect(label(0, principal: 12), 'DARF a pagar');
    expect(label(2, principal: 12, outstanding: 12), 'DARF a pagar');
    expect(label(2, principal: 12, outstanding: 0), 'DARF pago');
    expect(label(2, principal: 12, outstanding: -1), 'A conferir');
    expect(label(2, principal: null), 'A conferir');
    expect(label(2, deferred: 8, estimate: 8), 'Abaixo do mínimo');
    expect(label(2, exempt: 50), 'Isento');
    expect(label(2, exempt: 50, principal: null), 'Isento');
    expect(label(2, exempt: 50, estimate: 3), 'Sem DARF');
    expect(label(2), 'Sem DARF');
    expect(taxMonthStatus({'sales': 1}, null).label, '1 venda');
  });
}
