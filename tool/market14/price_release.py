"""Build a content-addressed return-only price supplement from public series."""
from pathlib import Path
from decimal import Decimal
from collections import Counter
from history14 import iso, prices, read, write, digest, encode

def restore(price,actions,day,raw):
    value=Decimal(str(price))
    for action in actions:
        if iso(action['date'])<=day:continue
        a,b=action['numerator'],action['denominator']
        if min(a,b)<=0:raise ValueError('invalid split')
        value=value*Decimal(a)/Decimal(b)
    return value.quantize(Decimal('.01')) if value>0 and value.quantize(Decimal('.01'))==raw else None

def run(root):
    history=read(root/'14-history.json')
    public=root/'public14'
    points=[]
    hashes=dict(history['hashes'])
    for symbol,series in history['added'].items():
        daily=public/(symbol+'.yh')
        monthly=public/(symbol+'.dg')
        if digest(daily.read_bytes())!=hashes[daily.stem]:raise ValueError('changed daily')
        hashes[monthly.name]=digest(monthly.read_bytes())
        _,raw=prices(monthly.read_text(encoding='utf8'),'')
        for month,p in series.items():
            if p['check']=='monthly' and raw[month]!=Decimal(p['price']):raise ValueError('changed monthly')
            points.append(dict(symbol=symbol,day=p['day'],price=p['price'],method=p['check']))
        q=read(daily)['chart']['result'][0]
        actions=list(q.get('events',{}).get('splits',{}).values())
        if not actions:continue
        days=list(map(iso,q['timestamp']))
        for i,day in enumerate(days[:-1]):
            month=day[:7]
            if month in series or not '2020-01'<=month<'2026-12' or month==days[i+1][:7]:continue
            if i<17 or days[i-17][:7]!=month or day[8:]<'25' or days[i+1][8:]>'05':continue
            if not any(iso(a['date'])>day for a in actions):continue
            quote=q['indicators']['quote'][0]['close'][i]
            if not quote:continue
            value=restore(quote,actions,day,raw.get(month))
            if value:points.append(dict(symbol=symbol,day=day,price=str(value),method='split_verified'))
    pin=(root/'market14/release14h.txt').read_text().strip()
    payload=encode(dict(parent=pin,through='2026-12-20',points=points,hashes=hashes))
    key=digest(payload)
    write(root/'market14'/(key+'.json'),payload)
    write(root/'market14/release14i.txt',key.encode())
    print(key,Counter(p['method'] for p in points))
if __name__=='__main__':run(Path('build'))
