"""Run in the shared market directory. No investor inputs."""
import json,hashlib,sys
from pathlib import Path
from collections import Counter,defaultdict
def load(p):return json.loads(Path(p).read_bytes())
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def verify(release):
    key=Path(release).read_text().strip()
    if len(key)!=64 or not all(c in '0123456789abcdef' for c in key):raise ValueError('invalid key')
    path=key+'.json'
    if sha(path)!=key:raise ValueError('hash mismatch')
    rows=load(path)
    if len({x['Id'] for x in rows})!=len(rows):raise ValueError('duplicate')
    return {x['Id']:x for x in rows}
def delta(old,new):
    return dict(added=sorted(new.keys()-old.keys()),removed=sorted(old.keys()-new.keys()),
                changed=sorted(k for k in new.keys()&old.keys() if new[k]!=old[k]))
old=verify('release14c.txt')
new=verify('release14d.txt')
changes=delta(old,new)
assert delta({'x':1,'y':1},{'y':2})==dict(added=[],removed=['x'],changed=['y'])
assert not any(delta(new,new).values())
catalog={}
statuses=Counter()
names=set(load('names14.json'))
for i in range(0,load('fnet14/0.json')['recordsTotal'],100):
    page=load(f'fnet14/{i}.json')
    for row in page['data']:
        key='fnet-'+str(row['id'])
        if key in catalog:raise ValueError('duplicate document')
        catalog[key]=row
        if (row['nomePregao'] or '').strip() in names:statuses[row['situacaoDocumento']]+=1
if len(catalog)!=load('fnet14/0.json')['recordsTotal']:raise ValueError('index gap')
monthly=defaultdict(list)
for key,x in new.items():
    if x['Source']!='fundosnet':continue
    doc=catalog[key]
    if (doc['situacaoDocumento'],doc['status'])!=('A','AC') or int(doc['versao'])!=x['Revision'] or sha('fnet14/'+key[5:]+'.xml')!=x['Hash']:
        raise ValueError('inactive or revised source '+key)
    monthly[x['Isin'],x['Pay'][:7]].append(key)
Path('release-diff.json').write_text(json.dumps(changes))
summary=dict(delta={k:len(v) for k,v in changes.items()},documents=statuses,checked=sum(map(len,monthly.values())),isinMonths=len(monthly),certified=0)
print(summary)
Path('audit14d.json').write_text(json.dumps(summary,indent=2))
