import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/ai_journey_note_check.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/ai_text_check.dart';
import 'package:flutter_test/flutter_test.dart';

/// Os mesmos casos de `AiTextRulesTests.cs`, na API.
void main() {
  const sent = [31.47, -25, .05, 1234.5];
  AiTextIssue? rule(String text, {int max = 280, Iterable<num>? allowed}) =>
      aiTextIssue(text, max: max, allowed: allowed ?? sent);

  void expectAll(Iterable<String> texts, AiTextIssue? issue) {
    for (final text in texts) {
      expect(rule(text), issue, reason: text);
    }
  }

  test('vazio e acima do tamanho do campo', () {
    expectAll(['', ' \n\t '], AiTextIssue.empty);
    expect(rule('a' * 120, max: 120), isNull);
    expect(rule('a' * 121, max: 120), AiTextIssue.tooLong);
  });

  test('valor em dinheiro', () {
    expectAll([
      r'Rendeu R$ 10.',
      'Foram dois mil reais.',
      r'Foram US$50',
      'Caiu 30 centavos.',
    ], AiTextIssue.money);
  });

  test('recomendação', () {
    expectAll([
      'Compre na queda.',
      'Recomendo paciência.',
      'Mantenha o ativo.',
      'Reduza o peso.',
      'Aumente a posição.',
      'AUMENTE  SUA POSIÇÃO.',
      'vale a pena vender parte',
      'vale vender parte',
      'Vale comprar mais.',
    ], AiTextIssue.advice);
  });

  test('texto parecido com o reprovado passa', () {
    expectAll([
      'A posição aumentou e o ganho foi real.',
      'O peso foi mantido. Vale a pena acompanhar.',
      'São 3 ativos em 12 meses, sem percentual.',
    ], null);
  });

  test('percentual enviado passa arredondado', () {
    expectAll([
      '31%',
      '31,5%',
      '31.5 %',
      '31,47%',
      '31,50%',
      'caiu 25%',
      'caiu -25 p.p.',
      'caiu 25,0 p. p.',
      '0,1%',
      '1.234,5%',
      '1.235%',
      'entre 31% e 25%',
    ], null);
  });

  test('percentual que não foi enviado reprova', () {
    expectAll([
      '40%',
      '31,4%',
      '32%',
      '31,471%',
      '31% e depois 40%',
      '40 p.p.',
      '40pp',
      '1.234%',
      '1.2.3%',
      '99999999999999999999999999999999999999%',
    ], AiTextIssue.percent);
  });

  test('o arredondamento é decimal, e não o do número binário', () {
    expect(rule('31,5%', allowed: [31.45]), isNull);
    expect(rule('1,01%', allowed: [1.005]), isNull);
    expect(rule('0,3%', allowed: [.1 + .2]), isNull);
    expect(rule('100%', allowed: [99.995]), isNull);
  });

  test('sem número enviado nenhum percentual passa', () {
    expect(rule('0%', allowed: []), AiTextIssue.percent);
    expect(
      rule('1%', allowed: [double.nan, double.infinity, double.maxFinite]),
      AiTextIssue.percent,
    );
    expect(rule('Sem número.', allowed: []), isNull);
  });

  test('sem os números do pedido, a regra do percentual não se aplica', () {
    expect(aiTextIssue('São 40%.', max: 280), isNull);
    expect(aiTextIssue('Reduza: são 40%.', max: 280), AiTextIssue.advice);
  });

  test('a nota da Travessia não ganha as regras novas', () {
    for (final text in [
      'Mantenha o ritmo, são 40%.',
      'Vale a pena vender parte.',
    ]) {
      expect(checkAiJourneyNote(text).note, text);
      expect(rule(text, allowed: []), isNotNull);
    }
  });
}
