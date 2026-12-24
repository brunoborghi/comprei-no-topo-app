"""Public evidence only. No individual payments, positions or amounts."""
from pathlib import Path
from collections import Counter,defaultdict
from decimal import Decimal as D,ROUND_HALF_UP
from datetime import datetime,date
from zipfile import ZipFile
import re
from external import table,dividends,read,write,encode,digest

def iso(x,fmt):return datetime.strptime(x,fmt).date().isoformat()
def display(v):return v.quantize(D('.0001'),rounding=ROUND_HALF_UP)

def us(text,domain):
    result=defaultdict(list)
    for _,c in table(text):
        if len(c)<4:continue
        try:
            if domain=='stockanalysis.com':
                ex=iso(c[0],'%b %d, %Y')
                pay=iso(c[3],'%b %d, %Y')
                rate=c[1]
            else:
                if 'estimat' in c[3].lower() or 'unconfirmed' in c[3].lower():continue
                ex=date.fromisoformat(c[0]).isoformat()
                pay=date.fromisoformat(c[1]).isoformat()
                rate=c[2]
        except ValueError:continue
        rate=re.fullmatch(r'\$([\d.]+)',rate)
        result[pay[:7]].append((ex,pay,D(rate[1]) if rate else D(-1)))
    return result

def br(text):
    result=defaultdict(list)
    for _,c in table(text):
        if len(c)<4 or not re.fullmatch(r'\d\d/\d\d/\d{4}',c[0]):continue
        if not re.fullmatch(r'\d\d/\d\d/\d{4}',c[1]):continue
        rate=re.search(r'R\$\s*([\d,]+)',c[-1])
        pay=iso(c[1],'%d/%m/%Y')
        result[pay[:7]].append((iso(c[0],'%d/%m/%Y'),pay,c[2],D(rate[1].replace(',','.')) if rate else D(-1)))
    return result

def run(root):
    base=root/'market14'
    parent=(base/'release14j.txt').read_text().strip()
    idx=read(root/'14-isin.json')
    release=base/(idx['release']+'.json')
    if digest(release.read_bytes())!=idx['release']:raise ValueError('release')
    h=read(base/((base/'release14h.txt').read_text().strip()+'.json'))
    blocked=set(h['blocked'])
    events={e['Id']:e for e in read(release)}
    manifest=read(root/'14-independent.json')['manifest']
    hashes={}
    def source(path,symbol):
        if not path.exists():return ''
        raw=path.read_bytes()
        text=raw.decode('utf8',errors='replace')
        title=re.search('<title[^>]*>([^<]+)',text,re.I)
        if not title or not re.search(r'\b'+re.escape(symbol)+r'\b',title[1]):return ''
        hashes[path.name]=digest(raw)
        return text
    cache={}
    issues={}
    for key,row in idx['rows'].items():
        m=key.split('/')[1]
        if key in blocked or m>='2026-12' or row['state'] not in ('one_calendar','conflict'):continue
        rows=[events[x] for x in row['events']]
        s=rows[0]['Ticker']
        exp=sorted((x['Record'],x['Pay'],D(str(x['Rate']))) for x in rows)
        reasons=[]
        for ext in ('cb','rd'):
            name=s+'.'+ext
            if name not in manifest:
                reasons.append(ext+'_unavailable')
                continue
            if name not in cache:
                data=(root/'public14'/name).read_bytes()
                if digest(data)!=manifest[name]['sha256']:raise ValueError(name)
                cache[name]=dividends(data.decode('utf8',errors='replace'),ext)
            got=sorted(cache[name][m])
            if not got:reason='empty'
            elif got==exp:reason='exact'
            elif [v[:2] for v in got]!=[v[:2] for v in exp]:reason='dates_or_count'
            elif all(v[2]*10==e[2] for v,e in zip(got,exp)):reason='factor10'
            elif all(v[2]==display(e[2]) for v,e in zip(got,exp)):reason='display4'
            elif all(v[2]==display(e[2]/10) for v,e in zip(got,exp)):reason='factor10_display4'
            elif all(v[2]==e[2].quantize(D('.01'),rounding=ROUND_HALF_UP) for v,e in zip(got,exp)):reason='display2'
            else:reason='rate'
            reasons.append(ext+'_'+reason)
        issues[key]=dict(symbol=s,state=row['state'],checks=reasons)
    groups=defaultdict(list)
    for e in events.values():
        if e['Source']!='fundosnet' and '2020-01'<=e['Pay'][:7]<'2026-12':
            groups[e['Ticker'],e['Pay'][:7]].append(e)
    symbols={s for s,m in groups}
    spots={}
    for year in range(2020,2027):
        with ZipFile(base/f'{year}.data') as z,z.open(f'COTAHIST_A{year}.TXT') as f:
            for line in f:
                if line[:2]!=b'01' or line[24:27]!=b'010':continue
                s=line[12:24].decode('latin1').strip()
                if s not in symbols:continue
                day=line[2:10].decode()
                k=s,day[:4]+'-'+day[4:6]
                if k not in spots or spots[k][0]<day:
                    spots[k]=(day,line[230:242].decode().strip(),int(line[108:121]),int(line[210:217]))
    calendars={s:br(source(root/'public14'/(s+'.acb'),s)) for s in symbols}
    domestic=[]
    rejected=Counter()
    for (s,m),rows in groups.items():
        expected=sorted((e['Record'],e['Pay'],'JCP' if e['Jcp'] else 'Dividendo',display(D(str(e['Rate'])))) for e in rows)
        spot=spots.get((s,m))
        if sorted(calendars[s][m])!=expected:rejected['calendar']+=1;continue
        if not spot or len(spot[1])!=12 or spot[2]<=0 or spot[3]!=1:rejected['spot']+=1;continue
        if any(not spots.get((s,e['Record'][:7])) or spots[s,e['Record'][:7]][1]!=spot[1] for e in rows):
            rejected['identity']+=1;continue
        domestic.append(dict(symbol=s,month=m,isin=spot[1],closeDay=spot[0],close=spot[2]/100,
            events=[dict(record=e['Record'],pay=e['Pay'],rate=e['Rate'],id=e['Id'],kind='JCP' if e['Jcp'] else 'Dividendo') for e in rows]))
    foreign=[]
    for p in sorted(root.glob('14d-*-stockanalysis.com')):
        s=p.name[4:-len('-stockanalysis.com')]
        if not re.fullmatch('[A-Z-]+',s):continue
        left=us(source(p,s),'stockanalysis.com')
        right=us(source(root/('14d-'+s+'-dividendhistory.org'),s),'dividendhistory.org')
        for m,items in left.items():
            if not '2020-01'<=m<'2026-12' or sorted(items)!=sorted(right[m]):continue
            if len(set(items))!=len(items) or any(x>y or v<=0 for x,y,v in items):continue
            foreign.append(dict(symbol=s,month=m,events=[dict(ex=x,pay=y,rate=str(v)) for x,y,v in items]))
    payload=encode(dict(parent=parent,domestic=domestic,foreign=foreign,hashes=hashes))
    pin=digest(payload)
    write(base/(pin+'.json'),payload)
    write(base/'release14k.txt',pin.encode())
    stats={state:Counter('/'.join(v['checks']) for v in issues.values() if v['state']==state) for state in ('one_calendar','conflict')}
    summary=dict(version=pin,parent=parent,domestic=len(domestic),foreign=len(foreign),rejected=rejected,stats=stats)
    print(summary)
    write(root/'14-k-summary.json',encode(summary))
    write(root/'14-k-review.json',encode(issues))
if __name__=='__main__':run(Path('build'))
