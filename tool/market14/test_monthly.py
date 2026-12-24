import tempfile,unittest
from pathlib import Path
from monthly import classify,attested,digest,write,encode

class Coverage(unittest.TestCase):
    def test_empty_month_without_event_index(self):
        from monthly import monthly_proof
        k=('BRTESTCTF000','2021-01')
        def check(proofs,issues=None):
            return classify(k[1],'2021-02-01',[],issues or [],monthly_proof(k,{},proofs,'FIIs'))
        self.assertEqual(check({}),'unknown')
        self.assertEqual(check({k:[]}), 'certified_empty')
        self.assertEqual(check({k:['unexpected']}),'review')
        self.assertEqual(check({k:[]},['identity']),'review')
        self.assertEqual(check({k:[]},['right_review']),'review')

    def test_closed_month(self):
        def check(e,p):return classify('2024-02','2024-02-29',e,[],p)
        self.assertEqual(check([],None),'unknown')
        self.assertEqual(check(['a'],None),'observed')
        self.assertEqual(check([],[]),'certified_empty')
        self.assertEqual(check(['a'],['a']),'certified_paid')
        for x,y in [(['a'],[]),([],['a']),(['a','b'],['a']),(['a'],['a','a']),(['a','a'],['a'])]:
            self.assertEqual(check(x,y),'review')
    def test_cut_and_issue(self):
        self.assertEqual(classify('2026-12','2026-12-20',[],[],[]),'partial')
        self.assertEqual(classify('2024-02','2026-12-20',[],['identity'],[]),'review')
    def test_attestations(self):
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp)
            doc=b'independent';pin=digest(doc)
            write(root/'objects'/pin,doc)
            row=dict(isin='BRTESTCTF001',month='2024-02',scope='all_cash_distributions',
                     complete=True,reviewer='reviewer',issuer='issuer',events=[],document=pin)
            data=encode(dict(release='G',through='2026-12-20',rows=[row]))
            write(root/'attestations.json',data)
            def check(key='G'):return attested(root,key,'2026-12-20',digest(data))
            self.assertEqual(check(),{('BRTESTCTF001','2024-02'):[]})
            with self.assertRaises(ValueError):check('F')
            write(root/'objects'/pin,b'changed')
            with self.assertRaises(ValueError):check()
