"""Reconcile native amounts without deriving FX or adjusting the book."""
import csv,json,io,re,sys
from pathlib import Path
from collections import Counter
from decimal import Decimal as D
from pypdf import PdfReader
from external import dividends
from coverage_fii import read

def read_statement(pdf):
    b=pdf.read_bytes()
    doc=PdfReader(io.BytesIO(b[b.index(b'%PDF'):b.rindex(b'%%EOF')+5]))
    text=' '.join(p.extract_text() for p in doc.pages)
    mapped={'Reserva de Emergência':'RDB-NU-RESERVA','Rendimentos FII':'RDB-NU-FII','Rendimentos CLT + RV':'RDB-NU-CLT','Caixinha Turbo Ultravioleta':'RDB-NU-TURBONC'}
    account=None
    matches=Counter()
    credits=[]
    for line in text.splitlines():
        if 'Nome da Caixinha' in line:
            account=mapped[line.split('Nome da Caixinha')[-1].strip()]
        if 'Resgate' not in line:continue
        day=re.search(r'\d\d/\d\d/\d{4}',line)
        amounts=re.findall(r'R\$\s*([\d.]+)',line)
        if not day or len(amounts)!=4:continue
        date='-'.join(day[0].split('/')[::-1])
        gross,tax,iof,net=map(D,amounts)
        credits.append((account,date,gross,net))
        if gross-tax-iof!=net:matches['arithmetic_review']+=1
    return mapped,credits,matches

def audit(export,pdf):
    root=Path('build')
    def rows(name):
        with (export/f'carteira_investidor10_{name}.csv').open(encoding='utf-8-sig',newline='') as f:
            return list(csv.DictReader(f))
    raw=rows('movimentacoes')
    full={x['id_movimentacao']:x for x in rows('completa') if x['tipo_registro']=='movimentacao'}
    payload={x['externalId']:x for x in read(root/'inv14-import.json')}
    assert len(raw)==len(full)==len(payload)==1682
    usd=[x for x in raw if x['moeda']=='USD']
    stats=Counter()
    for row in usd:
        idx=row['id_movimentacao']
        dto=payload['inv10:'+idx]
        assert not full[idx]['saldo_brl']
        assert dto['ticker']==row['ticker'] and dto['currency']=='USD' and dto['date']==row['data']
        for key,field in [('quantidade','quantity'),('preco_unitario','unitPrice'),('valor_total','totalBrl')]:
            assert full[idx][key]==row[key]
            assert abs(D(row[key])-D(str(dto[field])))<D('0.000001')
        total=D(row['valor_total'])
        stats[row['tipo_operacao']]+=1
        if total!=total.quantize(D('.01')):stats['subcent']+=1
        if row['tipo_operacao'] in ('Compra','Venda'):
            native=D(row['quantidade'])*D(row['preco_unitario'])
            if abs(native-total)<=D('0.01'):stats['withinCent']+=1
            if abs(native-total)<native*D('.05'):stats['nativeRange']+=1
    original=read(root/'14-cost-control/inv14-official.json')
    result=read(root/'inv14-official.json')
    assert original['matched']==result['matched'] and len(result['matched'])==1259
    assert original['series']==result['series']
    codes=read(root/'inv14-official-private.json')['codes']
    byid={v:k for k,v in codes.items()}
    data=read(root/'14-independent.json')
    base=root/'market14'
    archive=read(base/(data['release']+'.json'))
    fund=Counter()
    rd={}
    cb={}
    for x in read(Path('openspec/changes/stage-2-14e-financial-acceptance/independente-fiis.json')):
        s,m=byid[x['id']],x['month']
        k=s+'/'+m
        if k in data['split']:fund['split']+=1
        elif data['months'][k]=='conflict':
            if s not in rd:
                for p,out in [('rd',rd),('cb',cb)]:
                    out[s]=dividends((root/f'public14/{s}.{p}').read_text(encoding='utf8'),p)
            official=[(e['Record'],e['Pay'],D(str(e['Rate']))) for e in archive if e['Ticker']==s and e['Pay'].startswith(m)]
            short=cb[s][m]
            if len(official)==len(short)==1 and official==rd[s][m] and official[0][:2]==short[0][:2] and official[0][2].quantize(short[0][2])==short[0][2]:
                fund['display_precision']+=1
            else:fund['review']+=1
        else:fund[data['months'][k]]+=1
    mapped,credits,matches=read_statement(pdf)
    for x in raw:
        if x['ticker'] not in mapped.values() or x['tipo_operacao']!='Venda':continue
        options=[(g,n) for t,d,g,n in credits if t==x['ticker'] and d==x['data']]
        v=D(x['valor_total'])
        matches['sales']+=1
        if x['data']>'2026-03-18':matches['outside']+=1
        elif not options:matches['missing_day']+=1
        elif len(options)>1:matches['multiple']+=1
        elif v==options[0][0]:matches['same_gross']+=1
        elif v==options[0][1]:matches['same_net']+=1
        else:matches['different']+=1
    from collections import defaultdict
    booked=defaultdict(list)
    evidence=defaultdict(list)
    for t,d,g,n in credits:evidence[t,d].append(g)
    for x in raw:
        if x['ticker'] in mapped.values() and x['tipo_operacao']=='Venda' and x['data']<='2026-03-18':
            booked[x['ticker'],x['data']].append(D(x['valor_total']))
    grouped=Counter()
    for k,vals in booked.items():
        actual=evidence[k]
        key='same_items' if sorted(vals)==sorted(actual) else 'same_sum' if sum(vals)==sum(actual) else 'review'
        grouped[key]+=len(vals)
    return dict(grouped=grouped,usd=stats,fiis=fund,redemptions=matches,statementRows=len(credits),reference=1259,points=len(result['series']))
if __name__=='__main__':
    result=audit(Path(sys.argv[1]),Path(sys.argv[2]))
    print(result)
    Path('build/cost-trace.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
