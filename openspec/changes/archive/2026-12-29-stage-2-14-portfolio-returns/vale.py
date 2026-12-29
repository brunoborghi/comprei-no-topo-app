"""Public CVM disclosures reviewed in pairs. Run inside market14."""
from pathlib import Path
import hashlib,json
from decimal import Decimal
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def paper(folder,day):
    matches=sorted(Path(folder).glob('004170IPE'+day+'*.pdf'))
    return matches[-1]
def docday(day):return ''.join(day.split('-')[::-1])
def build():
    base=Path('release14d.txt').read_text().strip()
    src=Path(base+'.json')
    if sha(src)!=base: raise ValueError('baseline')
    rows=json.loads(src.read_bytes())
    for row in """25022021 2021-03-04 2021-03-15 3.425910336 0.835736883
17062021 2021-06-23 2021-06-30 2.189670064 0
16092021 2021-09-22 2021-09-30 8.197239442 0
24022022 2022-03-08 2022-03-16 3.719256588 0
28072022 2022-08-11 2022-09-01 2.032680337 1.539376229
16022023 2023-03-13 2023-03-22 1.827646129 0
26102023 2023-11-21 2023-12-01 1.565890809 0.765770758
22022024 2024-03-11 2024-03-19 2.738548374 0
25072024 2024-08-02 2024-09-04 0 2.093798142""".splitlines():
        ann,record,pay,div,jcp=row.split()
        a=paper('fatos',ann)
        b=paper('novos',docday(record))
        pins=json.loads(Path(__file__).with_name('vale-documentos.json').read_bytes())
        for p in [a,b]:
            if sha(p)!=pins[p.stem]:raise ValueError('Document revision '+p.stem)
        for kind,value in [('div',div),('jcp',jcp)]:
            if not Decimal(value):continue
            if value.replace('.',',') not in b.with_suffix('.txt').read_text(encoding='utf8'):raise ValueError(b)
            rows.append(dict(Ticker='VALE3',Record=record,Pay=pay,Rate=float(value),Jcp=kind=='jcp',Source='cvm-ipe',Id=b.stem+'-'+kind,Revision=1,Hash=sha(b),RecordSource=a.stem,RecordHash=sha(a)))
    if len({(r['Ticker'],r['Record'],r['Pay'],r['Jcp']) for r in rows})!=len(rows):raise ValueError('duplicate')
    data=json.dumps(sorted(rows,key=lambda x:x['Id']),sort_keys=True).encode()
    key=hashlib.sha256(data).hexdigest()
    Path(key+'.json').write_bytes(data)
    Path('release14e.txt').write_text(key)
    print(len(rows),key)
if __name__=='__main__':build()
