"""Secondary evidence ledger. Never writes to the approved returns release."""
from collections import Counter,defaultdict
from decimal import Decimal
from datetime import date,datetime
from pathlib import Path
from xml.etree import ElementTree as ET
from coverage_fii import read, audit
from pipeline import digest,encode,write

def parse_xml(raw,doc):
    tree=ET.fromstring(raw)
    general=tree.find('DadosGerais')
    info=tree.find('InformeRendimentos')
    for i,block in enumerate(info.findall('Provento') or [info]):
        legacy=block is info
        ticker=(general.findtext('CodNegociacaoCota') if legacy else block.findtext('CodNegociacao')) or ''
        isin=(general.findtext('CodISINCota') if legacy else block.findtext('CodISIN')) or ''
        for j,node in enumerate(block):
            if node.tag in ('CodISIN','CodNegociacao'):continue
            if not len(node) and not node.text:continue
            value=node.findtext('ValorProvento') or node.findtext('ValorProventoCota')
            yield dict(id=f"{doc['id']}/{doc['versao']}/{i}/{j}",hash=digest(raw),
                issuer=general.findtext('CNPJFundo'),ticker=ticker.strip().upper(),isin=isin.strip().upper(),
                kind=node.tag,record=node.findtext('DataBase'),pay=node.findtext('DataPagamento'),
                rate=value,fields=ET.tostring(node,encoding='unicode'))

def valid(r):
    try:
        return bool(r['issuer'] and len(r['isin'])==12 and r['ticker'] and
            r['kind'] in ('Rendimento','Amortizacao') and date.fromisoformat(r['record'])<=date.fromisoformat(r['pay'])
            and Decimal(r['rate']).is_finite() and Decimal(r['rate'])>0)
    except (TypeError,ValueError,ArithmeticError):return False

def position(book,ex):
    qty=Decimal(0)
    for t in sorted(book,key=lambda t:t['date']):
        if t['date']>=ex:break
        if t['type'] not in ('Compra','Venda') or t['group']!='Negociação':return None
        n=Decimal(str(t['quantity']))
        if n<=0:return None
        qty+=n if t['type']=='Compra' else -n
        if qty<0:return None
    return qty

def rights(book,event):
    if event['category']=='identity_review':return 'identity',None
    sources=event['sources']
    if not sources or any(s['symbol']!=event['ticker'] or s['currency']!='USD' or
        s['payment']!=event['payment'] for s in sources):return 'source_review',None
    terms={(s['ex'],Decimal(s['gross'])) for s in sources if s['ex']}
    if not terms:return 'source_review',None
    if len({Decimal(s['gross']) for s in sources})!=1 or len(terms)!=1:return 'conflict',None
    ex,gross=terms.pop()
    if gross<=0 or ex>event['payment']:return 'source_review',None
    qty=position(book,ex)
    if qty is None:return 'corporate_review',None
    if not qty:return 'no_position',None
    return 'reconstructed',dict(ex=ex,qty=str(qty),grossUsd=str(gross*qty))

def run(root):
    base=root/'market14'
    cut='2026-12-20'
    checked=audit(base,root/'official14',cut,version='g')
    if checked['omitted'] or checked['review']:raise ValueError('archive')
    events=read(base/(checked['version']+'.json'))
    folder=base/'fnet14'
    names=set(read(base/'names14.json'))
    ledger=[]
    docs={}
    for offset in range(0,read(folder/'0.json')['recordsTotal'],100):
        for doc in read(folder/f'{offset}.json')['data']:
            if (doc['nomePregao'] or '').strip() not in names or doc['situacaoDocumento']+doc['status']!='AAC':continue
            raw=(folder/(str(doc['id'])+'.xml')).read_bytes()
            docs[str(doc['id'])]=digest(raw)
            ledger.extend(parse_xml(raw,doc))
    if len(ledger)!=len(set(r['id'] for r in ledger)):raise ValueError('duplicate')
    identities=defaultdict(set)
    months=defaultdict(list)
    for r in ledger:
        if valid(r) and r['pay']<=cut:
            identities[r['ticker'],r['record']].add((r['issuer'],r['isin']))
            months[r['isin']+'/'+r['pay'][:7]].append(r['id'])
    # Discrete observations only. No inferred ownership across gaps or ticker changes.
    registry=[dict(symbol=t,day=d,identities=sorted(v)) for (t,d),v in sorted(identities.items())]
    archive={(e['Isin'],e['Record'],e['Pay'],Decimal(str(e['Rate']))) for e in events if e['Source']=='fundosnet'}
    extra=[r for r in ledger if valid(r) and r['pay']<=cut and
        (r['isin'],r['record'],r['pay'],Decimal(r['rate'])) not in archive]
    # Link only observed issuer continuity. Recibos remain separate instruments.
    by_issuer=defaultdict(list)
    for row in registry:
        for issuer,isin in row['identities']:
            if isin[6:9]=='CTF':
                by_issuer[issuer].append((row['day'],row['symbol'],isin))
    transitions=[]
    blocked=set()
    for issuer,obs in by_issuer.items():
        obs.sort()
        for old,new in zip(obs,obs[1:]):
            if old[1:]!=new[1:]:
                transitions.append(dict(issuer=issuer,last=old,first=new))
                for r in ledger:
                    if valid(r) and r['isin']==old[2] and old[0]<=r['pay']<=new[0]:
                        blocked.add(new[2]+'/'+r['pay'][:7])
    blocked.update(r['isin']+'/'+r['pay'][:7] for r in extra)
    write(root/'14-review.json',encode(dict(release=checked['version'],blocked=sorted(blocked))))
    b3=[]
    invalid_files=[]
    for path in sorted((base/'b3').glob('*.json')):
        try: companies=read(path)
        except ValueError: companies=None
        if not isinstance(companies,list) or not companies or not all(isinstance(c,dict) for c in companies):
            invalid_files.append(path.name)
            continue
        for company in companies:
            for i,row in enumerate(company.get('cashDividends') or []):
                try:
                    day=lambda k:datetime.strptime(row[k],'%d/%m/%Y').date().isoformat()
                    pay,record=day('paymentDate'),day('lastDatePrior')
                    rate=Decimal(row['rate'].replace(',','.'))
                except (KeyError,ValueError,TypeError,ArithmeticError):continue
                if record<=pay<=cut and rate>0 and row.get('isinCode'):
                    b3.append(dict(origin=path.name,hash=digest(path.read_bytes()),index=i,isin=row['isinCode'],
                        pay=pay,record=record,rate=str(rate),kind=row['label']))
    # Export source terms only. Never export quantities, personal credits or row numbers.
    public={}
    for e in read(root/'14d-private.json'):
        state,_=rights([],e)
        if state!='no_position':continue
        terms=next(s for s in e['sources'] if s['ex'])
        key=(terms['symbol'],terms['ex'],terms['payment'])
        if key in public and Decimal(public[key]['rate'])!=Decimal(terms['gross']):
            raise ValueError('conflicting rate')
        public[key]=dict(ticker=key[0],ex=key[1],pay=key[2],rate=terms['gross'],
            sources=sorted({s['source'] for s in e['sources']}))
    if any(not valid(r) for r in ledger):raise ValueError('invalid instrument')
    payload=encode(dict(parent=checked['version'],through=cut,observations=registry,
        transitions=transitions,blocked=sorted(blocked),
        parcels=[{k:v for k,v in r.items() if k!='fields'} for r in extra],
        foreign=[public[k] for k in sorted(public)]))
    pin=digest(payload)
    write(base/(pin+'.json'),payload)
    write(base/'release14h.txt',pin.encode())
    print(pin,len(public))
    movements=read(root/'inv14-import.json')
    if len({x['externalId'] for x in movements})!=len(movements):raise ValueError('duplicate movement')
    projected=[]
    for e in read(root/'14d-private.json'):
        book=[t for t in movements if t['ticker']==e['ticker'] and t['currency']=='USD']
        state,detail=rights(book,e)
        projected.append(dict(line=e['line'],state=state,detail=detail))
    write(root/'14-ledger-private.json',encode(dict(transitions=transitions,documents=docs,events=ledger,observations=registry,
        months=months,invalidFiles=invalid_files,b3=b3,rights=projected)))
    summary=dict(release=checked['version'],transitions=len(transitions),documents=len(docs),entries=Counter(x['kind'] for x in ledger),
        invalid=sum(not valid(x) for x in ledger),observations=len(registry),ambiguous=sum(len(x['identities'])>1 for x in registry),
        months=len(months),additional=Counter(x['kind'] for x in extra),additionalMonths=len({(x['isin'],x['pay'][:7]) for x in extra}),
        invalidFiles=len(invalid_files),b3=len(b3),b3Unique=len({(x['isin'],x['record'],x['pay'],x['kind'],x['rate']) for x in b3}),
        rights=Counter(x['state'] for x in projected))
    print(summary)
    write(root/'14-ledger-summary.json',encode(summary))

if __name__=='__main__':run(Path('build'))
