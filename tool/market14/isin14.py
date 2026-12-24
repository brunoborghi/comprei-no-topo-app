"""Public evidence only. No portfolio or payment input."""
from pathlib import Path
from collections import Counter
from decimal import Decimal
from xml.etree import ElementTree as ET
from external import digest, read, encode, write, dividends, verdict

def verify(data, e):
    if digest(data)!=e['Hash']: raise ValueError('hash')
    doc=ET.fromstring(data)
    blocks=[b for b in doc.iter() if b.findtext('CodISIN')==e['Isin']]
    if not blocks and {x.text for x in doc.iter('CodISINCota')}=={e['Isin']} and not list(doc.iter('CodISIN')):
        blocks=[doc]
    return sum(r.findtext('DataBase')==e['Record'] and r.findtext('DataPagamento')==e['Pay']
        and Decimal(r.findtext('ValorProvento') or r.findtext('ValorProventoCota'))==Decimal(str(e['Rate']))
        for block in blocks for r in block.iter('Rendimento'))==1

def run(root):
    base=root/'market14'
    version=(base/'release14g.txt').read_text().strip()
    from coverage_fii import audit
    check=audit(base,root/'official14','2026-12-20',version='g')
    if check['version']!=version or check['review'] or check['omitted']:raise ValueError('archive review')
    file=base/(version+'.json')
    if digest(file.read_bytes())!=version: raise ValueError('release')
    events={e['Id']:e for e in read(file) if e['Source']=='fundosnet'}
    calendars={}
    rows={}
    seen=set()
    index=read(root/'14-independent.json')
    if index['release']!=version:raise ValueError('stale')
    for row in read(base/'coverage-g-private.json'):
        m=row['month']
        key=row['isin']+'/'+m
        if key in rows:raise ValueError('duplicate')
        ids=row['events']
        if not ids:
            rows[key]=dict(state='no_document',events=[])
            continue
        expected=[]
        ok=True
        symbols=set()
        for eid in ids:
            e=events[eid]
            if eid in seen or e['Isin']!=row['isin'] or e['Pay'][:7]!=m:raise ValueError('identity')
            seen.add(eid)
            symbols.add(e['Ticker'])
            ok &= eid.startswith('fnet-') and verify((base/'fnet14'/(eid[5:]+'.xml')).read_bytes(),e)
            expected.append((e['Record'],e['Pay'],Decimal(str(e['Rate']))))
        state='review'
        if ok and len(symbols)==1:
            symbol=next(iter(symbols))
            for ext in ('cb','rd'):
                name=symbol+'.'+ext
                if name not in calendars:
                    if name not in index['manifest']:
                        calendars[name]=dividends('',ext)
                        continue
                    data=(root/'public14'/name).read_bytes()
                    if digest(data)!=index['manifest'][name]['sha256']:raise ValueError(name)
                    calendars[name]=dividends(data.decode('utf8',errors='replace'),ext)
            state=verdict(expected,calendars[symbol+'.cb'][m],calendars[symbol+'.rd'][m])
        rows[key]=dict(state=state,events=ids,xml=ok)
    if seen!={k for k,v in events.items() if '2020-01-01'<=v['Pay']<='2026-12-20'}:raise ValueError('coverage')
    counts=Counter(x['state'] for x in rows.values())
    print(counts,len(seen))
    write(root/'14-isin.json',encode(dict(release=version,counts=counts,rows=rows)))

if __name__=='__main__':run(Path('build'))
