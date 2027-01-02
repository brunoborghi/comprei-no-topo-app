import 'package:comprei_no_topo_app/core/analytics/cnt_event.dart';
import 'package:comprei_no_topo_app/core/analytics/cnt_screens.g.dart';
import 'package:flutter_test/flutter_test.dart';

// Os arquivos .g.dart ficam fora do `flutter analyze`: é este teste que prova
// que eles compilam.
void main() {
  test('o evento leva os identificadores do catálogo', () {
    final event = CntEvents.transactionSaved(
      op: TxOp.create,
      txType: TransactionTypeTag.compra,
      assetClass: AssetClassTag.acoesBr,
      ticker: 'petr4',
      surface: CntSurface.composer,
    );
    expect(event.name, 'transaction_saved');
    expect(event.params, {
      'op': 'create',
      'tx_type': 'compra',
      'asset_class': 'acoesBr',
      'ticker': 'PETR4',
      'surface': 'composer',
    });
    expect(event.mark, isNull);
  });

  test('o que não tem a forma do tipo não sai', () {
    expect(
      CntEvents.newsOpened(
        ticker: 'Previdência da Ana',
        domain: 'https://valor.globo.com/x?q=1',
      ).params,
      isEmpty,
    );
    expect(CntEvents.newsOpened(domain: 'Valor.Globo.com').params, {
      'domain': 'valor.globo.com',
    });
    expect(
      CntEvents.pathOpen(area: CntScreen.ativos, pathId: 'x' * 101).params,
      {'area': 'ativos', 'path_id': 'x' * 100},
    );
  });

  test('o controle só envia valor da lista', () {
    expect(CntEvents.optionChange(CntOption.fireHorizon, '20').params, {
      'value': '20',
    });
    expect(CntEvents.optionChange(CntOption.taxYear, '2026').params, {
      'value': '2026',
    });
    expect(
      () => CntEvents.optionChange(CntOption.fireHorizon, '21'),
      throwsAssertionError,
    );
  });

  test('a marca de tempo é interna', () {
    expect(CntEvents.markStart('import').mark, 'import');
  });

  test('o nome da tela só leva aba do catálogo', () {
    expect(CntScreen.travessia.named('topos'), 'travessia/topos');
    expect(CntScreen.travessia.named('outra'), 'travessia');
    expect(CntScreen.fire.unavailable, 'fire/indisponivel');
    expect(CntScreen.byRoute['visao-geral'], CntScreen.visaoGeral);
  });
}
