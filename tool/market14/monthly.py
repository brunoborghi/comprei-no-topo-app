"""Local documentary coverage, payment month, never using reference amounts."""
from pathlib import Path
from collections import Counter,defaultdict
from calendar import monthrange
from datetime import date
from coverage_fii import audit,read
from pipeline import encode,digest,write

def classify(month,cut,events,issues,proof=None):
    year,m=map(int,month.split('-'))
    if date(year,m,monthrange(year,m)[1])>date.fromisoformat(cut):return 'partial'
    if issues or len(events)!=len(set(events)):return 'review'
    if proof is None:return 'observed' if events else 'unknown'
    if len(proof)!=len(set(proof)) or sorted(events)!=sorted(proof):return 'review'
    return 'certified_paid' if events else 'certified_empty'

def monthly_proof(key,indexed,proofs,cls):
    if key in indexed:
        return proofs.get(key)
    # An explicitly attested empty month has no event row by definition.
    # Identity, rights, liquidation and cutoff are still checked by classify.
    if cls=='FIIs' and key[0] and key in proofs:
        return proofs[key]
    return None

def attested(base,version,cut,approved):
    # A digest approved independently must bind the complete evidence index.
    if not approved:return {}
    data=(base/'attestations.json').read_bytes()
    if digest(data)!=approved:raise ValueError('unapproved evidence')
    import json
    obj=json.loads(data)
    if obj['release']!=version or obj['through']!=cut:raise ValueError('stale evidence')
    result={}
    for row in obj['rows']:
        key=(row['isin'],row['month'])
        if (key in result or row['scope']!='all_cash_distributions' or row['complete'] is not True
            or not row['reviewer'].strip() or not row['issuer'].strip() or not isinstance(row['events'],list)):
            raise ValueError('incomplete or duplicate evidence')
        pin=row['document']
        if len(pin)!=64 or any(c not in '0123456789abcdef' for c in pin):raise ValueError('digest')
        if digest((base/'objects'/pin).read_bytes())!=pin:raise ValueError('document changed')
        result[key]=row['events']
    return result

def run(root,approved=None):
    base=root/'market14'
    cut='2026-12-20'
    report=audit(base,root/'official14',cut,version='g')
    if report['review'] or report['omitted']:raise ValueError('source review')
    version=report['version']
    proofs=attested(root/'independent14',version,cut,approved)
    review=read(root/'14-review.json')
    if review['release']!=version:raise ValueError('stale instrument review')
    blocked=set(review['blocked'])
    events=read(base/(version+'.json'))
    byid={e['Id']:e for e in events}
    if len(byid)!=len(events):raise ValueError('duplicate id')
    indexed={(r['isin'],r['month']):r['events'] for r in read(base/'coverage-g-private.json')}
    instruments=defaultdict(set)
    for e in events:
        if e.get('Isin'):instruments[e['Ticker']].add(e['Isin'])
    close=read(root/'14-close-private.json')
    private=read(root/'inv14-official-private.json')
    symbol={v:k for k,v in private['codes'].items()}
    groups=defaultdict(list)
    pending=set()
    for r in private['rights']:
        if r['Status'] in ('missing_payment','missing_fx','review'):pending.add(r['Ticker'])
        if r['PaymentDate'] and r['Status'] in ('paid','linked'):
            groups[r['Ticker'],r['PaymentDate'][:7]].append(r)
    from xml.etree import ElementTree as ET
    references={}
    for eid,event in byid.items():
        if not eid.startswith('fnet-'):continue
        xml=ET.fromstring((base/'fnet14'/(eid[5:]+'.xml')).read_bytes())
        candidates=[r.findtext('PeriodoReferencia') for r in xml.iter('Rendimento')
                    if r.findtext('DataPagamento')==event['Pay'] and r.findtext('DataBase')==event['Record']]
        if len(candidates)==1 and candidates[0]:references[eid]=candidates[0].strip()
    rows=[]
    accepted=defaultdict(list)
    classes={x['id']:x['cls'] for x in read(root/'inv14-aggregate.json')['checks']}
    for p in read(root/'inv14-official.json')['series']:
        if p['scope']!='instrument':continue
        id,m=p['id'],p['month']
        t=symbol[id]
        cls=classes[id]
        spot=close.get(id,{}).get(m,{})
        ids=instruments[t]
        isin=next(iter(ids)) if len(ids)==1 else None
        rights=groups[t,m]
        key=(isin,m)
        archive=indexed.get(key,[])
        issues=[]
        if isin and isin+'/'+m in blocked:issues.append('additional_distribution_or_transition')
        if t in pending:issues.append('open_right')
        if isin and spot.get('isin')!=isin:issues.append('identity')
        if len(ids)>1:issues.append('multiple_isins')
        if not isin and cls=='FIIs':issues.append('no_isin')
        if t=='IRDM11' and m>='2025-11':issues.append('liquidation')
        if isin:
            linked=set()
            for r in rights:
                matches=[k for k in archive if byid[k]['Ticker']==t and byid[k]['Record']==r['RecordDate']
                         and byid[k]['Pay']==r['PaymentDate'] and byid[k]['Rate']==r['UnitNative']
                         and r['Currency']=='BRL' and r['Type']=='Rendimento'
                         and (r['Source']=='b3' or r['EventId']==k)]
                if len(matches)!=1 or matches[0] in linked:issues.append('right_review')
                else:linked.add(matches[0])
        if cls in ('Renda Fixa','Tesouro Direto','Cripto','Previdência / Outros'):
            state='separate'
        elif isin and (key in indexed or (cls=='FIIs' and key in proofs)):
            state=classify(m,cut,archive,issues,monthly_proof(key,indexed,proofs,cls))
        else:
            state=classify(m,cut,[r['EventId'] for r in rights],issues)
        if state.startswith('certified_'):accepted[t].append(m)
        rows.append(dict(id=id,month=m,state=state,issues=sorted(set(issues)),rights=len(rights),
            referencePeriods=[references.get(k) for k in archive],documentEvents=len(archive),spot=bool(spot),gap=p['gap']))
    if len(rows)!=len({(r['id'],r['month']) for r in rows}):raise ValueError('duplicate month')
    write(root/'14-months-private.json',encode(dict(release=version,through=cut,months=accepted)))
    write(root/'14-months.json',encode(rows))
    summary=dict(release=version,xml=report['xmlChecked'],omitted=report['omitted'],
        intervals=report['months'],states=Counter(r['state'] for r in rows),
        issues=Counter(i for r in rows for i in r['issues']),instruments=len(set(r['id'] for r in rows)),
        fii=Counter(r['state'] for r in rows if classes[r['id']]=='FIIs'))
    write(root/'14-months-summary.json',encode(summary))
    print(summary)
if __name__=='__main__':
    import argparse
    parser=argparse.ArgumentParser()
    parser.add_argument('--approved')
    run(Path('build'),parser.parse_args().approved)
