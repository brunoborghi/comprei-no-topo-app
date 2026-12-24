"""Public-source monitoring. Only approved manifests enter staging."""
import argparse, hashlib, json, os, subprocess, tempfile, time, zipfile
from datetime import date, datetime, timezone
from pathlib import Path
from xml.etree import ElementTree as ET
from urllib.parse import quote
from io import BytesIO

FNET = 'https://fnet.bmfbovespa.com.br/fnet/publico/'
RI = 'https://www.investidorpetrobras.com.br/acoes-dividendos-e-dividas/dividendos/'
CVM = 'https://dados.cvm.gov.br/dados/CIA_ABERTA/DOC/IPE/DADOS/'
def digest(data):
    return hashlib.sha256(data).hexdigest()

def encode(obj):
    return json.dumps(obj,sort_keys=True,ensure_ascii=False).encode()

def write(path,data):
    path.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent,delete=False) as tmp:
        tmp.write(data)
    try: os.replace(tmp.name,path)
    finally: Path(tmp.name).unlink(missing_ok=True)

def fetch(url):
    return subprocess.run(['curl.exe' if os.name=='nt' else 'curl','-fsSL','--retry','2',
                           '--max-time','40','--max-filesize','30000000',url],
                          capture_output=True,check=True).stdout

def pages(start,end,get):
    fmt=lambda d:quote(d.strftime('%d/%m/%Y'),safe='')
    url=FNET+'pesquisarGerenciadorDocumentosDados?d=1&s={}&l=100&tipoFundo=1&idCategoriaDocumento=14&idTipoDocumento=41&dataInicial='+fmt(start)+'&dataFinal='+fmt(end)
    total=None
    result={}
    while total is None or len(result)<total:
        page=json.loads(get(url.format(len(result))))
        if total is None:total=page['recordsTotal']
        if total<0 or total!=page['recordsTotal'] or len(page['data'])!=min(100,total-len(result)):
            raise ValueError('incomplete page')
        for row in page['data']:
            key=str(row['id'])
            delivered=datetime.strptime(row['dataEntrega'][:10],'%d/%m/%Y').date()
            if not key.isdigit() or key in result or not start<=delivered<=end:
                raise ValueError('invalid document')
            state=row['situacaoDocumento']+row['status']
            if state not in ('AAC','IIC','CCC'):raise ValueError('unknown status')
            result[key]=dict(state=state,version=int(row['versao']),name=(row['nomePregao'] or '').strip())
    return result

def cycle(root,start,end,names,get=fetch):
    if start>end:raise ValueError('window')
    pointer=root/'candidate'
    old=json.loads(pointer.read_bytes()) if pointer.exists() else {}
    index=pages(start,end,get)
    def put(data):
        key=digest(data)
        path=root/'objects'/key
        if not path.exists() or digest(path.read_bytes())!=key:write(path,data)
        return key
    for k,v in index.items():
        if v['name'] in names and v['state']=='AAC':
            data=get(FNET+'downloadDocumento?id='+k)
            if ET.fromstring(data).find('InformeRendimentos') is None:raise ValueError('invalid XML')
            v['xml']=put(data)
    files={}
    for year in range(start.year,end.year+1):
        key=f'ipe_cia_aberta_{year}'
        raw=get(CVM+key+'.zip')
        with zipfile.ZipFile(BytesIO(raw)) as z:
            if z.testzip() or 'Protocolo_Entrega' not in z.read(key+'.csv').splitlines()[0].decode('latin1'):
                raise ValueError('invalid CVM')
        files[key]=put(raw)
    raw=get(RI)
    if b'PETR4' not in raw or b'<tr' not in raw.lower():raise ValueError('invalid RI')
    files['ri']=put(raw)
    manifest=dict(start=start.isoformat(),end=end.isoformat(),index=index,files=files,names=sorted(names))
    key=put(encode(manifest))
    previous=old.get('index',{})
    changes=dict(added=len(index.keys()-previous.keys()),removed=len(previous.keys()-index.keys()),
                 changed=sum(v!=previous[k] for k,v in index.items() if k in previous),
                 cancelled=sum(x['state']=='CCC' for x in index.values()),
                 xml=sum('xml' in v for v in index.values()))
    write(pointer,encode(manifest))
    return dict(hash=key,documents=len(index),**changes)

def promote(root,key,restore=False):
    if len(key)!=64 or any(c not in '0123456789abcdef' for c in key):raise ValueError('approval mismatch')
    data=(root/'approved-history'/key if restore else root/'candidate').read_bytes()
    if digest(data)!=key:raise ValueError('approval mismatch')
    m=json.loads(data)
    for ref in [*m['files'].values(),*(x['xml'] for x in m['index'].values() if 'xml' in x)]:
        if digest((root/'objects'/ref).read_bytes())!=ref:raise ValueError('corrupt source')
    write(root/'approved-history'/key,data)
    write(root/'approved-sources',data)

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('--root',type=Path,default=Path('build/official14'))
    p.add_argument('--names',type=Path,default=Path('build/market14/names14.json'))
    p.add_argument('--start',type=date.fromisoformat)
    p.add_argument('--end',type=date.fromisoformat)
    mode=p.add_mutually_exclusive_group()
    mode.add_argument('--approve')
    mode.add_argument('--restore')
    p.add_argument('--daily',action='store_true')
    args=p.parse_args()
    if args.restore:promote(args.root,args.restore,True);raise SystemExit()
    if args.approve:promote(args.root,args.approve);raise SystemExit()
    if not args.start:p.error('--start required')
    while True:
        status=dict(at=datetime.now(timezone.utc).isoformat())
        try:
            status.update(cycle(args.root,args.start,args.end or date.today(),set(json.loads(args.names.read_bytes()))),ok=True)
        except Exception as exc:
            status.update(ok=False,error=type(exc).__name__)
            if not args.daily:raise
        finally:
            write(args.root/'health.json',encode(status))
            print(status,flush=True)
        if not args.daily:break
        time.sleep(86400 if status['ok'] else 3600)
