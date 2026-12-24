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


# Additional IPE notices. Match only explicit unit amounts and both dates.
for txt in sorted(Path('novos').glob('*.txt')):
    paper=txt.with_suffix('.pdf')
    if b'%%EOF' not in paper.read_bytes()[-1024:]:continue
    s=' '.join(txt.read_text(encoding='utf8').lower().split())
    s=re.sub(r'202 (\d)\b',r'202\1',s)
    s=re.sub(r'\b(\d) (\d) de ',r'\1\2 de ',s)
    if txt.name.startswith('021490'):
        pay=re.search(r'realizará *,? em '+longdate+r' *, o pa ?gamento dos dividendos',s)
        record=re.search(r'registros da companhia ao final do dia '+longdate,s)
        rates=re.findall(r'r\$ *(0,\d+) *(?:\([^)]*\) *)?por unit\b',s)
        if record and pay and len(rates)==1:
            add('ALUP11',pt(record[1]),pt(pay[1]),Decimal(rates[0].replace(',','.')),False,paper,txt.stem)
    elif txt.name.startswith('020257'):
        match=re.search(r'por unit taee11 \(r\$\) r\$ [\d.,]+ r\$ [\d.,]+ r\$ ([\d,]+) o pagamento do jcp ocorrerá no dia '+longdate+r', com base na posição acionária do dia '+longdate,s)
        if match:add('TAEE11',pt(match[3]),pt(match[2]),Decimal(match[1].replace(',','.')),True,paper,txt.stem)

# B3 issuer adjustments. Require identical full rate and explicit record date from B3 history.
for txt in sorted(Path('avisos').glob('021610*.txt')):
    paper=txt.with_suffix('.pdf')
    if b'%%EOF' not in paper.read_bytes()[-1024:]:continue
    s=' '.join(txt.read_text(encoding='utf8').lower().split()).replace('e m ','em ').replace('h oje','hoje')
    s=re.sub(r'202 (\d)\b',r'202\1',s)
    s=re.sub(r'\b(\d) (\d) de ',r'\1\2 de ',s)
    m=re.search(r'o pagamento (?:de dividendos|dos juros).{0,65}?será realizado em '+longdate+r', com base na posição acionária de (hoje|\d{1,2} de [a-zç]+ de 20\d\d)',s)
    if not m:continue
    record=pt(m[2]) if m[2]!='hoje' else datetime.strptime(txt.stem[9:17],'%d%m%Y').date().isoformat()
    if m[2]=='hoje' and not re.search(r'são paulo, '+str(int(record[-2:]))+r' de '+months[int(record[5:7])-1]+' de '+record[:4],s):continue
    for h in history:
        if iso(h['lastDatePriorEx'])!=record or h['corporateAction'] not in ('DIVIDENDO','JRS CAP PROPRIO'):continue
        rate=h['valueCash'].rstrip('0')
        if not re.search(r'para *(?:r\$ *)?'+re.escape(rate)+r'0*\b',s[:m.start()]):continue
        jcp='JRS' in h['corporateAction']
        if not any(x['Ticker']=='B3SA3' and x['Record']==record and x['Jcp']==jcp and x['Pay']==pt(m[1]) and x['Rate']==float(rate.replace(',','.')) for x in rows):
            add('B3SA3',record,pt(m[1]),Decimal(rate.replace(',','.')),jcp,paper,txt.stem+('-jcp' if jcp else '-div'))

# Official issuer schedules only. Credit date is not payment date.
for txt in sorted(Path('avisos').glob('007617*.txt')):
    paper=txt.with_suffix('.pdf')
    if b'%%EOF' not in paper.read_bytes()[-1024:]:continue
    s=' '.join(txt.read_text(encoding='utf8').lower().split()).replace('0,0 2','0,02')
    m=re.search(r'r\$ *(0,\d+)',s)
    if not m:continue
    value=Decimal(m[1].replace(',','.'))
    if value not in (Decimal('0.02'),Decimal('0.0235295'),Decimal('0.0242425')):continue
    jcp=value!=Decimal('0.02')
    datepat=r'(\d\d\.\d\d\.20\d\d)'
    pattern=datepat+(r' (?:202[34] )?\d\d\.\d\d\.20\d\d' if jcp else '')+' '+datepat
    pairs=re.findall(pattern,s)
    if 'IPE15052023' in txt.name and '31.05.2023' in s and '03.07.2023' in s:pairs=[('31.05.2023','03.07.2023')]
    for a,b in pairs:
        record,pay=[iso(x.replace('.','/')) for x in (a,b)]
        if 15<=(date.fromisoformat(pay)-date.fromisoformat(record)).days<=45:
            add('ITSA4',record,pay,value,jcp,paper,txt.stem+'-'+record)
for txt in sorted(Path('avisos').glob('017329*.txt')):
    paper=txt.with_suffix('.pdf')
    if b'%%EOF' not in paper.read_bytes()[-1024:]:continue
    line=' '.join(txt.read_text(encoding='utf8').lower().split())
    line=re.sub(r'20 ?(\d) ?(\d)\b',r'20\1\2',line)
    for match in re.finditer(r'pagos em '+longdate+r', com base nos dados cadastrais existentes no [^,]{1,55}? em '+longdate,line):
        record,pay=pt(match[2]),pt(match[1])
        candidates=[x for f in Path('hist').glob('EGIE3-*.json') for x in json.loads(f.read_bytes())['results'] if x['typeStock']=='ON' and x['ratio']==x['quotedPerShares']=='1' and iso(x['lastDatePriorEx'])==record]
        if len(candidates)==1:
            h=candidates[0]
            if h['corporateAction'] in ('DIVIDENDO','JRS CAP PROPRIO') and h['valueCash'].rstrip('0') in line:
                add('EGIE3',record,pay,Decimal(h['valueCash'].replace(',','.')),'JRS' in h['corporateAction'],paper,txt.stem+'-'+record)

keys=Counter((x['Ticker'],x['Record'],x['Pay'],x['Jcp']) for x in rows)
unique=[x for x in rows if keys[x['Ticker'],x['Record'],x['Pay'],x['Jcp']]==1]
stats['held_multiple']=len(rows)-len(unique)
data=json.dumps(sorted(unique,key=lambda x:x['Id']),sort_keys=True).encode()
key=hashlib.sha256(data).hexdigest()
Path(key+'.json').write_bytes(data)
Path('held14d.json').write_text(json.dumps([r for r in rows if r not in unique]))
Path('release14d.txt').write_text(key)
print(stats,len(unique),key)
