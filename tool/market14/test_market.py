import json,tempfile,unittest,zipfile
from datetime import date
from pathlib import Path
from io import BytesIO
from pipeline import cycle,promote,pages,digest
from coverage_fii import evaluate

class Market(unittest.TestCase):
    def setUp(self):
        self.dir=tempfile.TemporaryDirectory()
        self.addCleanup(self.dir.cleanup)
        self.root=Path(self.dir.name)
        self.day=date(2026,12,1)
        self.row=dict(id=1,dataEntrega='01/12/2026 09:00',nomePregao='TEST',situacaoDocumento='A',status='AC',versao=1)
        self.xml=b'<root><InformeRendimentos/></root>'
    def fetch(self,url):
        if 'pesquisar' in url:return json.dumps(dict(recordsTotal=1,data=[self.row])).encode()
        if 'downloadDocumento' in url:return self.xml
        if 'zip' in url:
            buf=BytesIO()
            with zipfile.ZipFile(buf,'w') as f:
                info=zipfile.ZipInfo('ipe_cia_aberta_2026.csv')
                f.writestr(info,'Protocolo_Entrega;Assunto\n')
            return buf.getvalue()
        return b'<tr>PETR4</tr>'
    def run_cycle(self):
        return cycle(self.root,self.day,self.day,{'TEST'},self.fetch)
    def test_repeat(self):
        self.assertEqual(self.run_cycle()['hash'],self.run_cycle()['hash'])
    def test_partial(self):
        with self.assertRaises(ValueError):pages(self.day,self.day,lambda _:b'{"recordsTotal":1,"data":[]}')
    def test_duplicate(self):
        with self.assertRaises(ValueError):pages(self.day,self.day,lambda _:json.dumps(dict(recordsTotal=2,data=[self.row]*2)))
    def test_wrong_digest(self):
        self.run_cycle()
        with self.assertRaises(ValueError):promote(self.root,'wrong')
    def test_corrupted_object(self):
        first=self.run_cycle()
        (self.root/'objects'/digest(self.xml)).write_bytes(b'bad')
        with self.assertRaises(ValueError):promote(self.root,first['hash'])
    def test_rollback(self):
        first=self.run_cycle()
        promote(self.root,first['hash'])
        self.row.update(versao=2)
        self.assertEqual(self.run_cycle()['changed'],1)
        self.row.update(situacaoDocumento='C',status='CC')
        self.assertEqual(self.run_cycle()['cancelled'],1)
        self.assertEqual(digest((self.root/'approved-sources').read_bytes()),first['hash'])
        second=self.run_cycle()
        promote(self.root,second['hash'])
        promote(self.root,first['hash'],True)
        self.assertEqual(digest((self.root/'approved-sources').read_bytes()),first['hash'])
    def test_failed_source(self):
        first=self.run_cycle()
        self.xml=b'<error/>'
        with self.assertRaises(ValueError):self.run_cycle()
        self.assertEqual(digest((self.root/'candidate').read_bytes()),first['hash'])
    def test_no_proof(self):
        self.assertEqual(evaluate([],False,None),'unknown')
        self.assertEqual(evaluate(['x'],False,None),'observed')
    def test_attested(self):
        self.assertEqual(evaluate([],False,[]),'certified_empty')
        self.assertEqual(evaluate(['x'],False,['x']),'certified_paid')
    def test_review(self):
        self.assertEqual(evaluate(['x'],True,['x']),'review')
        self.assertEqual(evaluate([],False,['x']),'review')

if __name__=='__main__':unittest.main()
