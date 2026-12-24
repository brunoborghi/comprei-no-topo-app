import unittest
from evidence14 import parse_xml,valid,position,rights

class Evidence(unittest.TestCase):
    def test_blocks(self):
        body='<Documento><DadosGerais><CNPJFundo>1</CNPJFundo></DadosGerais><InformeRendimentos>'
        for i in range(2):
            body+=f'<Provento><CodISIN>BRIRIMR05M1{i}</CodISIN><CodNegociacao>X{i}</CodNegociacao>'
            for k in ('Rendimento','Amortizacao'):
                body+=f'<{k}><DataBase>2025-01-01</DataBase><DataPagamento>2025-01-02</DataPagamento><ValorProvento>1</ValorProvento></{k}>'
            body+='</Provento>'
        events=list(parse_xml((body+'</InformeRendimentos></Documento>').encode(),dict(id=1,versao=2)))
        self.assertEqual(4,len(set(r['id'] for r in events)))
        self.assertTrue(all(map(valid,events)))
        self.assertFalse(valid(dict(events[0],rate='NaN')))
        self.assertEqual(events[-1]['ticker'],'X1')

    def test_ex_date_and_split(self):
        t=dict(date='2024-01-01',quantity=2,type='Compra',group='Negociação')
        self.assertEqual(position([t,dict(t,date='2024-01-02')],'2024-01-02'),2)
        self.assertIsNone(position([dict(t,type='Desdobramento')],'2024-01-02'))

    def test_divergent_sources(self):
        s=dict(symbol='ABC',payment='2025-02-01',ex='2025-01-01',currency='USD',gross='1')
        e=dict(category='issuer',ticker='ABC',payment=s['payment'],sources=[s,dict(s,ex=None,gross='2')])
        self.assertEqual(rights([],e)[0],'conflict')
