"""Run in market14 after historico.py. Only public documents."""
import json,re,zipfile,hashlib
from collections import Counter
from datetime import date,datetime
from decimal import Decimal,ROUND_HALF_UP
from pathlib import Path
from pypdf import PdfReader

def iso(s):
    return datetime.strptime(s,'%d/%m/%Y').date().isoformat()

def digest(file):
    return hashlib.sha256(Path(file).read_bytes()).hexdigest()

rows=json.loads(Path('events14.json').read_bytes())
stats=Counter()
def add(symbol,record,pay,value,jcp,file,i):
    if '2020-01-01'<=record<=pay<='2026-12-20':
        rows.append(dict(Ticker=symbol,Record=record,Pay=pay,Rate=float(value),Jcp=jcp,Source='ri-bancos',
                         Id=f'ri-{symbol}-{record}-{pay}-{int(jcp)}-{i}',Revision=1,Hash=digest(file)))
        stats[symbol]+=1
        if "IPE" in str(i): rows[-1]["Source"]="cvm-ipe"

for i,line in enumerate('\n'.join(p.extract_text() for p in PdfReader('bb.pdf').pages).splitlines()):
    dates=re.findall(r'\d\d/\d\d/\d{4}',line)
    rates=re.findall(r'\b0,\d{5,}',line)
    if not line.startswith(('Dividendos ','JCP ')) or len(dates)<4 or not rates:continue
    if len(dates)>4 and len(rates)>1:stats['updated_separate']+=1
    add('BBAS3',iso(dates[1]),iso(dates[3]),Decimal(rates[0].replace(',','.')),line.startswith('JCP'),'bb.pdf',i)

# Require adjacent observed sessions and a single matching B3 record at RI precision.
sessions=set()
for file in Path().glob('20??.data'):
    with zipfile.ZipFile(file) as z:
        with z.open(z.namelist()[0]) as f:
            for line in f:
                if line.startswith(b'01'):sessions.add(line[2:10].decode())
days=[datetime.strptime(x,'%Y%m%d').date().isoformat() for x in sorted(sessions)]
prior=dict(zip(days[1:],days))
history=[r for f in Path('hist').glob('B3SA3-*.json') for r in json.loads(f.read_bytes())['results']
         if r['typeStock']=='ON' and r['quotedPerShares']==r['ratio']=='1']
for i,tr in enumerate(re.findall(r'<tr\b[^>]*>(.*?)</tr>',Path('bolsa.html').read_text(encoding='utf8'),re.S|re.I)):
    line=' '.join(re.sub('<[^>]*>',' ',tr).split())
    m=re.search(r'^20[2]\d (JCP|DIVIDENDOS).*? (0,\d{4}) ([\d/]+) ([\d/]+)$',line)
    if not m:continue
    kind,value,ex,pay=m.groups()
    record=prior.get(iso(ex))
    jcp=kind=='JCP'
    candidates=[Decimal(r['valueCash'].replace(',','.')) for r in history if iso(r['lastDatePriorEx'])==record
                and ('JRS' in r['corporateAction'])==jcp and iso(r['dateApproval']) in [iso(d) for d in re.findall(r'\d\d/\d\d/\d{4}',line)[:-2]]]
    if len(candidates)!=1 or candidates[0].quantize(Decimal('.0001'),rounding=ROUND_HALF_UP)!=Decimal(value.replace(',','.')):
        stats['unlinked']+=1
        continue
    add('B3SA3',record,iso(pay),candidates[0],jcp,'bolsa.html',i)

months='janeiro fevereiro março abril maio junho julho agosto setembro outubro novembro dezembro'.split()
longdate=r'(\d{1,2} de [a-zç]+ de 20\d\d)'
def pt(value):
    day,month,year=value.split(' de ')
    return date(int(year),months.index(month)+1,int(day)).isoformat()
for txt in sorted(Path('avisos').glob('*.txt')):
    paper=txt.with_suffix('.pdf')
    if b'%%EOF' not in paper.read_bytes()[-1024:]:continue
    line=' '.join(txt.read_text(encoding='utf8').lower().split())
    line=re.sub(r'(?<=\d) (?=\d de |[0-9](?![\d,]))', '', line)
    if txt.name.startswith('002429'):
        tab=re.search(r'data-com\) ([\d.]+) data ex-dividendos .*?data de pagamento ([\d.]+) valor por ação r\$ (0,\d+)',line)
        payment=re.search(r'(?:pagaremos em|serão pagos,? em) '+longdate,line)
        right=re.search(r'dividendos[^.]{0,60}razão de r\$ (0,\d+) por ação ordinária .*?emissão da companhia em '+longdate,line)
        if tab:
            record,pay=[iso(d.replace('.','/')) for d in tab.groups()[:2]]
            value=tab[3]
        elif right and payment:
            record,pay,value=pt(right[2]),pt(payment[1]),right[1]
        else:continue
        add('RANI3',record,pay,Decimal(value.replace(',','.')),False,paper,txt.stem)

    if txt.name.startswith('021610'):
        m=re.search(r'valor bruto 0,\d+ (0,\d+) .*?o pagamento dos juros sobre capital próprio será realizado em '+longdate+r',? com base na posição acionária de '+longdate,line)
        if m:
            add('B3SA3',pt(m[3]),pt(m[2]),Decimal(m[1].replace(',','.')),True,paper,txt.stem)


keys=Counter((x['Ticker'],x['Record'],x['Pay'],x['Jcp']) for x in rows)
unique=[x for x in rows if keys[x['Ticker'],x['Record'],x['Pay'],x['Jcp']]==1]
stats['held_multiple']=len(rows)-len(unique)
data=json.dumps(sorted(unique,key=lambda x:x['Id']),sort_keys=True).encode()
key=hashlib.sha256(data).hexdigest()
Path(key+'.json').write_bytes(data)
Path('held14.json').write_text(json.dumps([r for r in rows if r not in unique]))
Path('release14.txt').write_text(key)
print(stats,len(unique),key)
