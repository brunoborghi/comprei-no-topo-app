"""Monthly evidence release, independent of the investor ledger."""
from pathlib import Path
from datetime import date
from calendar import monthrange
from collections import Counter
from pipeline import digest,encode,write
from coverage_fii import read
from isin14 import run as verify

def run(root):
    verify(root)
    base=root/'market14'
    idx=read(root/'14-isin.json')
    parent=(base/'release14h.txt').read_text().strip()
    path=base/(parent+'.json')
    if digest(path.read_bytes())!=parent:raise ValueError('archive changed')
    h=read(path)
    if h['parent']!=idx['release']:raise ValueError('parent')
    events={e['Id']:e for e in read(base/(idx['release']+'.json'))}
    blocked=set(h['blocked'])
    groups=[]
    reasons=Counter()
    for key,row in idx['rows'].items():
        isin,m=key.split('/')
        y,n=map(int,m.split('-'))
        if date(y,n,monthrange(y,n)[1]).isoformat()>h['through']:reason='partial'
        elif key in blocked:reason='review'
        elif row['state']!='two_calendars':reason=row['state']
        elif not row['xml'] or not row['events']:reason='review'
        else:
            payload=[events[k] for k in row['events']]
            symbol=payload[0]['Ticker']
            if any(e['Ticker']!=symbol or e['Isin']!=isin or e['Pay'][:7]!=m for e in payload):raise ValueError(key)
            groups.append(dict(symbol=symbol,isin=isin,month=m,events=[
                dict(record=e['Record'],pay=e['Pay'],rate=e['Rate'],id=e['Id']) for e in payload]))
            reason='corroborated'
        reasons[reason]+=1
    from zipfile import ZipFile
    symbols={g['symbol'] for g in groups}
    spots={}
    for year in range(2020,2027):
        with ZipFile(base/f'{year}.data') as z, z.open(f'COTAHIST_A{year}.TXT') as f:
            for line in f:
                if line[:2]!=b'01' or line[24:27]!=b'010' or line[2:10]>b'20261220':continue
                t=line[12:24].decode('latin1').strip()
                if t not in symbols:continue
                d=line[2:10].decode()
                k=(t,d[:4]+'-'+d[4:6])
                if k not in spots or spots[k][0]<d:
                    spots[k]=(d,line[230:242].decode().strip(),int(line[108:121]),int(line[210:217]))
    approved=[]
    for g in groups:
        spot=spots.get((g['symbol'],g['month']))
        if not spot or spot[1]!=g['isin'] or spot[2]<=0 or spot[3]!=1:
            reasons['corroborated']-=1
            reasons['close_review']+=1
            continue
        approved.append(dict(g,close=spot[2]/100,closeDay=spot[0]))
    data=encode(dict(parent=parent,through=h['through'],months=approved))
    pin=digest(data)
    write(base/(pin+'.json'),data)
    write(base/'release14j.txt',pin.encode())
    write(root/'14-j-summary.json',encode(dict(version=pin,parent=parent,states=reasons)))
    print(pin,reasons)
if __name__=='__main__':run(Path('build'))
