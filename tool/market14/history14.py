"""Secondary cross-check only. No investor inputs or fiscal writes."""
from external import table, prices, read, digest, encode, write
from datetime import datetime, timezone
from decimal import Decimal
from pathlib import Path
from collections import Counter, defaultdict
import json, os

def iso(ts):
    return datetime.fromtimestamp(ts, timezone.utc).date().isoformat()

def run(root):
    extended=os.getenv('INV14_BASES')=='1'
    base=root/'market14'
    source=read(root/'14-independent.json')
    raw=(base/(source['release']+'.json')).read_bytes()
    if digest(raw)!=source['release']: raise ValueError('release')
    events=defaultdict(list)
    for e in json.loads(raw):
        if e['Source']=='fundosnet' and e['Pay']<='2026-12-20':
            events[e['Ticker']].append(e)
    results={}
    added={}
    hashes={}
    for path in sorted((root/'public14').glob('*.yh')):
        symbol=path.stem
        data=path.read_bytes()
        hashes[symbol]=digest(data)
        q=json.loads(data)['chart']['result'][0]
        if q['meta']['symbol']!=symbol: raise ValueError(symbol)
        days=list(map(iso,q.get('timestamp',[])))
        if not days or days!=sorted(set(days)):continue
        actions=q.get('events',{})
        splits=[iso(x['date']) for x in actions.get('splits',{}).values()]
        if symbol.endswith('.SA'):
            if q['meta']['exchangeName']!='SAO' or q['meta']['currency']!='BRL':continue
            by_record=defaultdict(list)
            for x in actions.get('dividends',{}).values():
                day=iso(x['date'])
                if day in days and days.index(day)>0 and day<='2026-12-20':
                    by_record[days[days.index(day)-1]].append(Decimal(str(x['amount'])))
            groups=defaultdict(list)
            for e in events[symbol[:-3]]:
                groups[e['Record']].append(Decimal(str(e['Rate'])))
            results[symbol]=dict(Counter(
                'missing' if not by_record[d] else 'split_review' if any(x>d for x in splits)
                else 'exact' if sorted(vals)==sorted(by_record[d]) else 'different'
                for d,vals in groups.items()))
            continue
        if symbol not in source['usd'] and not (extended and symbol in ('VST','SLYV')) and symbol not in 'BLK BTI DIS JNJ JPM MU SBUX SCHW WFC AAPL'.split():continue
        if q['meta']['currency']!='USD' or q['meta']['exchangeName'] not in ('NYQ','NMS') and not (symbol=='SLYV' and q['meta']['exchangeName']=='PCX'):continue
        _,monthly=prices(path.with_suffix('.dg').read_text(encoding='utf8'),'')
        daily={}
        for suffix in ('nyse','nasdaq','dot'):
            name=symbol+'.'+suffix
            if name not in source['manifest']:continue
            raw_day=(path.parent/name).read_bytes()
            if digest(raw_day)!=source['manifest'][name]['sha256']:raise ValueError(name)
            hashes[name]=digest(raw_day)
            for _,cells in table(raw_day.decode('utf8')):
                if len(cells)>=5 and cells[0]=='2026-11-30':
                    daily.setdefault(cells[0],[]).append(Decimal(cells[4].replace(',','')))
        closes=q['indicators']['quote'][0]['close']
        for i,day in enumerate(days[:-1]):
            m=day[:7]
            if symbol=='META' and m<'2022-07':continue
            if m in source['usd'].get(symbol,{}):continue
            if extended:
                if not '2020-01'<=m<'2026-12' or day[8:]<'25' or days[i+1][8:]>'05':continue
                if i<17 or days[i-17][:7]!=m:continue
            elif day not in ('2020-10-30','2020-11-30','2025-05-30','2025-06-30','2025-07-31','2026-11-30'):continue
            if days[i+1][:7]==m or any(x>day for x in splits) or not closes[i]:continue
            value=Decimal(str(closes[i])).quantize(Decimal('0.01'))
            if value<=0 or (monthly.get(m)!=value and daily.get(day)!=[value]):continue
            point=dict(day=day,price=str(value),check='monthly' if monthly.get(m)==value else 'daily',monthly=str(monthly.get(m)))
            added.setdefault(symbol,{})[m]=point
            source['usd'].setdefault(symbol,{})[m]=point
    write(root/'14-extended.json',encode(source))
    report=dict(release=source['release'],hashes=hashes,added=added,fii=results)
    write(root/'14-history.json',encode(report))
    print(sum(map(len,added.values())),sum((Counter(x) for x in results.values()),Counter()))

if __name__=='__main__':run(Path('build'))
