import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_settings.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/admin_setting_labels.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/models/setting_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/admin_fixtures.dart';

void main() {
  String? code(AdminSetting at, Object? value) =>
      settingProblem(at, value)?.code;

  test('Número: limites, inteiro e campo vazio', () {
    expect(code(openQuote, 60), isNull);
    expect(code(openQuote, 900), isNull);
    expect(code(openQuote, 59), 'below_min');
    expect(code(openQuote, 901), 'above_max');
    expect(code(openQuote, 60.5), 'wrong_type');
    expect(code(openQuote, null), 'wrong_type');
  });

  test('Zero desliga a recarga fora do pregão, abaixo do mínimo', () {
    final closed = setting(
      'refresh.closedSeconds',
      group: 'recarga',
      value: 0,
      min: 300,
      max: 3600,
    );
    expect(code(closed, 0), isNull);
    expect(code(closed, 299), 'below_min');
  });

  test('Horário, modelo, símbolo, busca e data', () {
    expect(code(openB3, '09:30'), isNull);
    for (final bad in ['9:30', '24:00', '10h']) {
      expect(code(openB3, bad), 'bad_format');
    }
    final model = setting(
      'ai.primaryModel',
      group: 'ia',
      type: SettingType.text,
      value: 'gemini-teste',
    );
    expect(code(model, 'gemini-outro.1'), isNull);
    expect(code(model, 'outro'), 'bad_format');
    AdminSetting list(String key) => setting(
      key,
      group: 'listas',
      type: SettingType.list,
      value: const <String>[],
      min: 1,
      max: 2,
    );
    expect(code(list('lists.highlights'), ['^ABC', 'X=X']), isNull);
    expect(code(list('lists.highlights'), ['com espaço']), 'bad_format');
    expect(code(list('lists.highlights'), <String>[]), 'below_min');
    expect(code(list('lists.highlights'), ['A', 'B', 'C']), 'too_many');
    // O servidor junta os repetidos antes de contar.
    expect(code(list('lists.highlights'), ['A', 'A', 'B']), isNull);
    expect(code(list('lists.newsQueries'), ['Inflação OR juros']), isNull);
    expect(code(list('lists.newsQueries'), ['a, b']), 'bad_format');
    expect(code(list('session.b3.extraClosedDates'), ['2027-02-28']), isNull);
    expect(
      code(list('session.b3.extraClosedDates'), ['2027-02-30']),
      'bad_format',
    );
  });

  test('Escolha fora da lista é recusada', () {
    final source = setting(
      'market.b3Primary',
      group: 'brapi',
      type: SettingType.choice,
      value: 'brapi',
      choices: const ['brapi', 'yahoo'],
    );
    expect(code(source, 'yahoo'), isNull);
    expect(code(source, 'outra'), 'bad_format');
  });

  test('Chave que o app não conhece só passa pelo tipo e pelos limites', () {
    expect(code(strange, 9), isNull);
    expect(code(strange, 10), 'above_max');
    final text = setting('novo.texto', type: SettingType.text, value: 'a');
    expect(code(text, 'qualquer coisa'), isNull);
  });

  group('Valores que dependem um do outro', () {
    Set<String> crossed(Map<String, Object?> pending) =>
        crossProblems(settings(), pending).keys.toSet();

    test('O fechamento vem depois da abertura', () {
      expect(crossed({'session.b3.close': '09:00'}), {'session.b3.close'});
      expect(
        crossed({'session.b3.open': '08:00', 'session.b3.close': '09:00'}),
        isEmpty,
      );
    });

    test('O teto das cotações cabe no teto do dia', () {
      expect(crossed({'brapi.dailyBudget': 5000}), {'brapi.dailyBudget'});
      expect(crossed({'brapi.quoteDailyBudget': 9001}), {
        'brapi.quoteDailyBudget',
      });
      expect(crossed({'brapi.quoteDailyBudget': 9000}), isEmpty);
    });

    test('Na volta ao padrão quem decide é o servidor', () {
      // O deploy pode ter outro valor, que a tela não conhece.
      expect(crossed({'brapi.dailyBudget': null}), isEmpty);
    });
  });

  test('O erro diz o limite com a unidade', () {
    expect(
      settingProblemText(openQuote, settingProblem(openQuote, 30)!),
      'Use no mínimo 60 s (1 min)',
    );
    expect(
      settingProblemText(openQuote, settingProblem(openQuote, 3000)!),
      'Use no máximo 900 s (15 min)',
    );
  });

  test('Valores na forma de leitura', () {
    expect(settingValueText(openQuote, 86400), '86.400 s (24 h)');
    expect(settingValueText(openQuote, 45), '45 s');
    expect(settingValueText(news, true), 'Ligado');
    expect(settingValueText(strange, 3), '3');
    expect(settingName('novidade.semNome'), 'novidade.semNome');
    expect(settingName('market.quote.openSeconds'), isNot(contains('market')));
  });
}
