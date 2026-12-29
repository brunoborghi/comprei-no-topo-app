import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CntFormat (pt-BR)', () {
    test('formata moedas BRL com prefixo R\$ e vírgula decimal', () {
      expect(CntFormat.brl(5.70).replaceAll('\u00A0', ' '), 'R\$ 5,70');
      expect(
        CntFormat.brl(98278.10).replaceAll('\u00A0', ' '),
        'R\$ 98.278,10',
      );
      String compact(double value) =>
          CntFormat.brlCompact(value).replaceAll('\u00A0', ' ');
      expect(compact(2400000), 'R\$ 2,4 mi');
      expect(compact(8000), 'R\$ 8 mil');
      expect(compact(-184213.56), '−R\$ 184,2 mil');
      expect(compact(999960), 'R\$ 1 mi');
      expect(compact(3400000000), 'R\$ 3,4 bi');
      expect(CntFormat.brlCompact(8000), isNot(contains(' ')));
    });

    test(
      'formata decimais, percentuais, múltiplos e pontos sem ponto decimal',
      () {
        expect(CntFormat.decimal(-0.02), '−0,02');
        expect(CntFormat.percent(15.2, decimals: 1), '15,2%');
        expect(CntFormat.percent(10.94, showPlusSign: true), '+10,94%');
        expect(CntFormat.multiple(1.03), '1,03x');
        expect(CntFormat.points(165061), '165.061 pts');
        expect(CntFormat.points(7301), '7.301 pts');
      },
    );

    test('formata datas ISO em dd/MM/yyyy e pluralização correta', () {
      expect(CntFormat.dateBr('2026-11-14'), '14/11/2026');
      expect(CntFormat.dateBr(DateTime(2026, 12, 19)), '19/12/2026');
      expect(
        CntFormat.plural(1, 'alerta monitorado', 'alertas monitorados'),
        '1 alerta monitorado',
      );
      expect(
        CntFormat.plural(3, 'alerta monitorado', 'alertas monitorados'),
        '3 alertas monitorados',
      );
      expect(CntFormat.plural(1, 'cota/ação', 'cotas/ações'), '1 cota/ação');
    });

    test('data curta e o que não se aplica', () {
      expect(CntFormat.dateShort(DateTime(2026, 3, 2)), '02 mar');
      expect(CntFormat.dateShort(DateTime(2026, 12, 19)), '19 dez');
      expect(CntFormat.month(DateTime(2026, 9)), 'set/2026');
      expect(CntFormat.notApplicable, isNot(CntFormat.missing));
    });

    test('rejeita IFIX com preço de ETF e aceita pontos do índice', () {
      expect(CntFormat.isPlausibleMarketPrice('IFIX.SA', 13), isFalse);
      expect(CntFormat.isPlausibleMarketPrice('IFIX', 3318), isTrue);
      expect(CntFormat.isPlausibleMarketPrice('PETR4', 13), isTrue);
    });

    test('traduz símbolos crus de índices para nomes legíveis', () {
      expect(CntFormat.friendlyTicker('^GSPC'), 'S&P 500');
      expect(CntFormat.friendlyTicker('^IXIC'), 'Nasdaq');
      expect(CntFormat.friendlyTicker('^BVSP'), 'Ibovespa');
      expect(CntFormat.friendlyTicker('NG=F'), 'Gás Natural');
      expect(CntFormat.friendlyTicker('ITUB4.SA'), 'ITUB4');
    });
  });
}
