import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/features/street_mode/data/models/trusted_network_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, String> read(Object? labels, {bool present = true}) =>
      TrustedNetworkModel.fromFirestore('A', 'casa', {
        'ownerId': 'A',
        'label': 'Casa',
        'nameHash': 'n',
        'points': ['p1', 'p2'],
        if (present) 'pointLabels': labels,
      }).pointLabels;

  test('sem o campo, nenhum ponto tem nome', () {
    expect(read(null, present: false), isEmpty);
  });

  test('o nome de um ponto que não existe mais é ignorado', () {
    expect(read({'p1': 'Sala', 'antigo': 'Quarto'}), {'p1': 'Sala'});
  });

  test('um nome fora do contrato vale como nenhum', () {
    expect(read('Sala'), isEmpty);
    expect(read({'p1': '', 'p2': 7}), isEmpty);
    expect(read({'p1': 'a' * 41, 'p2': 'a' * 40}), {'p2': 'a' * 40});
  });

  test('a gravação só leva o campo quando os nomes mudam', () {
    expect(
      TrustedNetworkModel.changed(points: ['p1']).keys,
      isNot(contains('pointLabels')),
    );
    expect(TrustedNetworkModel.changed(labels: {'p1': 'Sala'})['pointLabels'], {
      'p1': 'Sala',
    });
    expect(
      TrustedNetworkModel.changed(labels: const {})['pointLabels'],
      FieldValue.delete(),
    );
  });
}
