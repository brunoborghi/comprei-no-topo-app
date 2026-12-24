"""Public calendars and unadjusted price candidates. No investor export."""
from collections import defaultdict, Counter
from datetime import date,datetime
from decimal import Decimal
import re,html
from pathlib import Path
from pipeline import digest,encode,write
from coverage_fii import read


def table(text):
    for tr in re.findall(r'<tr\b.*?</tr>',text,re.S|re.I):
        cells=[html.unescape(re.sub('<[^>]*>','',v)).strip() for v in re.findall(r'<td\b[^>]*>(.*?)</td>',tr,re.S|re.I)]
        yield tr,cells

def dividends(text,provider):
    result=defaultdict(list)
    for tr,c in table(text):
        if len(c)<4 or not re.fullmatch(r'\d\d/\d\d/\d{4}',c[0]):continue
        if provider=='cb':
            payment,kind=c[1],c[2]
            rate=re.search(r'R\$\s*([\d,]+)',c[-1])
        else:
            payment,kind=c[2],c[-1]
            rate=re.search(r'title="(\d+\.\d+)"',tr)
        if not re.fullmatch(r'\d\d/\d\d/\d{4}',payment):continue
        iso=lambda x:datetime.strptime(x,'%d/%m/%Y').date().isoformat()
        p=iso(payment)
        result[p[:7]].append((iso(c[0]),p,Decimal(rate[1].replace(',','.')) if rate and kind.lower()=='rendimento' else Decimal(-1)))
    return result

def verdict(expected,left,right):
    if not expected:return 'unresolved'
    if any(rows and sorted(rows)!=sorted(expected) for rows in (left,right)):return 'conflict'
    if left and right:return 'two_calendars'
    return 'one_calendar' if left or right else 'archive_only'

def prices(monthly,daily):
    # Dates are exchange dates. Require independent real price and a full calendar month.
    values={}
    for _,c in table(monthly):
        if len(c)!=3 or not re.fullmatch(r'\$[\d,.]+',c[2]):continue
        m=datetime.strptime(c[0],'%B %Y').strftime('%Y-%m')
        if m in values:raise ValueError('duplicate month')
        values[m]=Decimal(c[2].replace('$','').replace(',',''))
    days=defaultdict(dict)
    for _,c in table(daily):
        if len(c)<5 or not re.fullmatch(r'\d{4}-\d\d-\d\d',c[0]):continue
        d=date.fromisoformat(c[0])
        bucket=days[c[0][:7]]
        if d in bucket:raise ValueError('duplicate day')
        bucket[d]=Decimal(c[4].replace(',',''))
    approved={}
    for m,quotes in days.items():
        last=max(quotes)
        if (m<'2020-01' or m>='2026-12' or len(quotes)<18 or min(quotes).day>5 or last.day<25
            or last>=max(max(v) for v in days.values()) or quotes[last]<=0):continue
        if quotes[last]==values.get(m):approved[m]=dict(day=str(last),price=str(quotes[last]))
    return approved,values

def run(root):
    folder=root/'public14'
    manifest={}
    def page(name,url,expected):
        path=folder/name
        if not path.exists():return ''
        data=path.read_bytes()
        text=data.decode('utf8',errors='replace')
        title=re.search('<title[^>]*>([^<]+)',text,re.I)
        if not title or expected not in title[1]:return ''
        manifest[name]=dict(url=url,sha256=digest(data))
        return text
    base=root/'market14'
    release=(base/'release14g.txt').read_text().strip()
    data=(base/(release+'.json')).read_bytes()
    if digest(data)!=release:raise ValueError('release')
    grouped=defaultdict(list)
    for e in read(base/(release+'.json')):
        if e['Source']=='fundosnet' and e['Pay']<='2026-12-20':
            grouped[e['Ticker'],e['Pay'][:7]].append((e['Record'],e['Pay'],Decimal(str(e['Rate']))))
    calendars={}
    issues={}
    split=[]
    for s in sorted({k[0] for k in grouped}):
        cb=dividends(page(s+'.cb',f'https://www.cotab3.com.br/cotacao/{s}/dividendos',s),'cb')
        rd=dividends(page(s+'.rd',f'https://www.reidosdividendos.com.br/fiis/{s}/proventos',s),'rd')
        for ticker,m in grouped:
            if ticker!=s:continue
            key=s+'/'+m
            expected=grouped[s,m]
            calendars[key]=verdict(expected,cb[m],rd[m])
            if calendars[key]=='conflict':
                errors=set()
                for values in (cb[m],rd[m]):
                    if not values or sorted(values)==sorted(expected):continue
                    if len(values)!=len(expected):errors.add('count')
                    elif sorted(x[:2] for x in values)!=sorted(x[:2] for x in expected):errors.add('dates')
                    elif any(x[2]<0 for x in values):errors.add('nature_or_format')
                    else:errors.add('rate')
                issues[key]=sorted(errors)
                # Diagnostic only, never normalize the actual distribution.
                if ((s=='ALZR11' and m<'2025-05') or (s=='KISU11' and m<='2021-07')) and rd[m] and sorted((r,p,v*10) for r,p,v in rd[m])==sorted(expected):
                    split.append(key)
    # Explicit reviewed US symbol and venue. No backfill across ticker transitions.
    venues={'nyse':'AMR BABA HPQ IRS PAM','nasdaq':'CROX META NVDA SIRI VNOM'}
    candidates={}
    for market,tickers in venues.items():
        for s in tickers.split()+(['BRK-B'] if market=='nyse' else []):
            sym='BRK.B' if s=='BRK-B' else s
            suffix='dot' if s=='BRK-B' else market
            daily=page(s+'.'+suffix,f'https://chartexchange.com/symbol/{market}-{sym.lower()}/historical/',sym+' Historical Prices')
            monthly=page(s+'.dg',f'https://www.digrin.com/stocks/detail/{s}/price','('+s+') price history')
            if not daily or not monthly:continue
            ok,_=prices(monthly,daily)
            if ok:candidates[s]=ok
    write(root/'14-independent.json',encode(dict(manifest=manifest,release=release,months=calendars,issues=issues,split=split,usd=candidates)))
    print(Counter(calendars.values()),{s:len(v) for s,v in candidates.items()})
if __name__=='__main__':run(Path('build'))
