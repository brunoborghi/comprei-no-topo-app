"""Audit FII distributions against independent index, XML and a pinned release."""
from collections import Counter,defaultdict
from datetime import date
from decimal import Decimal
from pathlib import Path
import json, re, sys
from pipeline import digest,write,encode
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'openspec/changes/stage-2-14-portfolio-returns'))
from historico import distributions

def month(d):
    v=date.fromisoformat(d)
    return v.year*12+v.month-1

def label(n):
    return f'{n//12:04}-{n%12+1:02}'

def evaluate(observed,blocked,attested):
    if blocked:return 'review'
    if attested is None:return 'observed' if observed else 'unknown'
    if set(observed)!=set(attested):return 'review'
    return 'certified_paid' if observed else 'certified_empty'

def read(p):return json.loads(p.read_bytes())

def audit(base,live,cut,proofs=None,version="e", *, save=True):
    if version not in ('e','g'):raise ValueError('version')
    key=(base/f'release14{version}.txt').read_text().strip()
    if not re.fullmatch('[a-f0-9]{64}',key):raise ValueError('key')
    raw=(base/(key+'.json')).read_bytes()
    if digest(raw)!=key:raise ValueError('release')
    events={x['Id']:x for x in json.loads(raw) if x['Source']=='fundosnet'}
    page=base/'fnet14'
    index={}
    total=read(page/'0.json')['recordsTotal']
    for i in range(0,total,100):
        rows=read(page/f'{i}.json')
        if rows['recordsTotal']!=total or len(rows['data'])!=min(100,total-i):raise ValueError('index')
        for doc in rows['data']:
            k=str(doc['id'])
            if k in index:raise ValueError('duplicate')
            index[k]=doc
    approved=(live/'approved-sources').read_bytes()
    if approved!=(live/'objects'/digest(approved)).read_bytes():raise ValueError('manifest integrity')
    snapshot=json.loads(approved)
    names=set(read(base/'names14.json'))
    if names!=set(snapshot['names']):raise ValueError('scope')
    affected=set()
    seen=set()
    hits=0
    for k,doc in index.items():
        if (doc['nomePregao'] or '').strip() not in names:continue
        delivered='-'.join(doc['dataEntrega'][:10].split('/')[::-1])
        if snapshot['start']<=delivered<=snapshot['end']:
            current=snapshot['index'].get(k)
            if not current or current['state']!=doc['situacaoDocumento']+doc['status'] or current['version']!=int(doc['versao']):
                affected.add(k)
            elif current.get('xml'):
                hits+=1
                if digest((page/(k+'.xml')).read_bytes())!=current['xml'] or digest((live/'objects'/current['xml']).read_bytes())!=current['xml']:affected.add(k)
    for k,v in snapshot['index'].items():
        if v['name'] in names and k not in index:affected.add(k)
    # Reverse check: a valid XML omitted from the pinned release also blocks coverage.
    omitted=[]
    for k,d in index.items():
        if (d['nomePregao'] or '').strip() not in names or d['situacaoDocumento']+d['status']!='AAC':continue
        for t,i,r,p,v in distributions((page/(k+'.xml')).read_bytes()):
            if (r and p and v and '2020-01-01'<=r<=p<=cut and Decimal(v)>0
                and re.fullmatch('[A-Z0-9]{4}11',t) and re.fullmatch('BR'+t[:4]+'CTF[0-9]{3}',i)):
                e=events.get('fnet-'+k)
                if not e or (e['Isin'],e['Record'],e['Pay'])!=(i,r,p):
                    omitted.append(k)
                    affected.add(k)
    groups=defaultdict(lambda:defaultdict(list))
    for eid,x in events.items():
        if eid=='report-429650-p5' and version=='g':
            report=(base/'galg429650.pdf').read_bytes()
            if (digest(report)!='05c1fd271677b2bab08e086a11e245ae845da788fe44b2fd4acdf541fdc1d95e'
                or x['Hash']!=digest(report) or x['Isin']!='BRGALGCTF009' or x['Ticker']!='GALG11'
                or x['Record']!='2023-02-28' or x['Pay']!='2023-03-07' or x['Rate']!=0.082):
                raise ValueError('report mismatch')
            if x['Pay']<=cut:groups[x['Isin']][month(x['Pay'])].append(eid)
            continue
        k=eid.removeprefix('fnet-')
        d=index[k]
        xml=(page/(k+'.xml')).read_bytes()
        expected=(x['Ticker'],x['Isin'],x['Record'],x['Pay'],Decimal(str(x['Rate'])))
        matches=[(t,i,r,p,Decimal(v)) for t,i,r,p,v in distributions(xml) if v]
        if (expected not in matches or digest(xml)!=x['Hash'] or d['versao']!=x['Revision']
            or d['situacaoDocumento']+d['status']!='AAC'):affected.add(k)
        if x['Pay']<=cut:
            groups[x['Isin']][month(x['Pay'])].append(eid)
            seen.add(k)
    counts=Counter()
    detail=[]
    intervals=[]
    for n,(isin,months) in enumerate(sorted(groups.items()),1):
        gaps=[]
        for m in range(min(months),max(months)+1):
            ids=months.get(m,[])
            proof=(proofs or {}).get((isin,label(m)))
            state=evaluate(ids,bool(affected),proof)
            counts[state]+=1
            if not ids:gaps.append(label(m))
            detail.append(dict(isin=isin,month=label(m),state=state,events=ids))
        intervals.append(dict(id=f'IS{n:02}',first=label(min(months)),last=label(max(months)),payments=sum(map(len,months.values())),gaps=gaps))
    if save: write(base/('coverage-private.json' if version=='e' else 'coverage-g-private.json'),encode(detail))
    return dict(version=key,xmlChecked=sum(k.startswith('fnet-') for k in events),omitted=len(omitted),liveXml=hits,review=len(affected),months=counts,intervals=intervals)

if __name__=='__main__':
    result=audit(Path('build/market14'),Path('build/official14'),'2026-12-20')
    write(Path('build/coverage14b.json'),encode(result))
    print(result['months'],result['review'],result['liveXml'],[x for x in result['intervals'] if x['gaps']])
    if result['review']:raise SystemExit(1)
