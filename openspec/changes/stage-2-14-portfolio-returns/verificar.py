"""Release verification for the frozen validation window. No customer data."""
from pathlib import Path
from collections import Counter,defaultdict
from datetime import date
import json,hashlib,sys,subprocess,os,tempfile
here=Path(__file__).resolve().parent
def read(p):return json.loads(Path(p).read_bytes())
def release(suffix):
    key=Path('release14'+suffix+'.txt').read_text().strip()
    if len(key)!=64 or not all(c in '0123456789abcdef' for c in key):raise ValueError('key')
    b=Path(key+'.json').read_bytes()
    if hashlib.sha256(b).hexdigest()!=key:raise ValueError('digest')
    data=json.loads(b)
    if len({x['Id'] for x in data})!=len(data):raise ValueError('duplicate')
    return key,{x['Id']:x for x in data}
def interval(start,end,observed,attested,blocked):
    if start>end:raise ValueError('interval')
    needed=set(range(start,end+1))
    if needed&blocked:return 'review'
    if needed<=attested:return 'certified'
    return 'continuous_observations' if needed<=observed else 'gaps'
def check():
    old,prev=release('d')
    key,rows=release('e')
    revised=[k for k in prev if k not in rows or prev[k]!=rows[k]]
    if revised:raise ValueError('review removals and corrections')
    subprocess.run([sys.executable,str(here/'auditar-base.py')],check=True)
    groups=defaultdict(set)
    for x in rows.values():
        if x['Source']=='fundosnet':
            d=date.fromisoformat(x['Pay'])
            if d<=date(2026,12,20):groups[x['Isin']].add(12*d.year+d.month-1)
    intervals=[]
    for i,months in enumerate(sorted(groups.values(),key=lambda m:sorted(m))):
        start,end=min(months),max(months)
        intervals.append(dict(id=f'F{i+1:03}',observed=len(months),span=end-start+1,missing=end-start+1-len(months),
                              state=interval(start,end,months,set(),set())))
    report=dict(previous=old,candidate=key,added=len(rows)-len(prev),intervals=intervals,states=Counter(x['state'] for x in intervals))
    Path('intervals14e.json').write_text(json.dumps(report,indent=2))
    print(report['states'])
    return key
def publish(key,approved,folder):
    if approved!=key:raise ValueError('candidate not approved')
    if release('e')[0]!=key:raise ValueError('candidate changed')
    target=Path(folder)
    target.mkdir(exist_ok=True)
    path=target/(key+'.json')
    data=Path(key+'.json').read_bytes()
    if hashlib.sha256(data).hexdigest()!=key:raise ValueError('digest')
    if path.exists():
        if path.read_bytes()!=data:raise ValueError('target conflict')
        return 'unchanged'
    with tempfile.NamedTemporaryFile(dir=target,delete=False) as tmp:
        tmp.write(data)
    try:
        if os.name=='nt':os.rename(tmp.name,path)
        else:os.link(tmp.name,path)
    finally:Path(tmp.name).unlink(missing_ok=True)
    return 'published'
if __name__=='__main__':
    key=check()
    if '--exercise' in sys.argv:
        with tempfile.TemporaryDirectory() as t:
            try:publish(key,'wrong',t)
            except ValueError:pass
            else:raise AssertionError('approval')
            assert publish(key,key,t)=='published'
            assert publish(key,key,t)=='unchanged'
            assert interval(1,2,{1,2},set(),set())=='continuous_observations'
            assert interval(1,2,{1},{1,2},set())=='certified'
            assert interval(1,2,{1},{1,2},{1})=='review'
            assert interval(1,2,{1},{1},set())=='gaps'
    elif '--publish' in sys.argv:print(publish(key,os.environ['APPROVED_RELEASE'],os.environ['ARCHIVE_STAGING']))
