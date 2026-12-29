"""Incremental public-source runner for the 2026-12-20 validation snapshot.
Run in Flutter root. Only use --refresh in a separate candidate workspace.
"""
import sys,subprocess,json,hashlib,zipfile,os
from pathlib import Path
from collections import Counter
import xml.etree.ElementTree as ET
here=Path(__file__).resolve().parent
base=Path('build/market14').resolve()
cache=base/'fnet14'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def run(name):
    subprocess.run([sys.executable,str(here/name)],cwd=base,check=True)
def fetch(url,name):
    dst=base/name
    tmp=dst.with_suffix(dst.suffix+'.part')
    subprocess.run(['curl.exe','-fsSL','--max-time','60',url,'-o',str(tmp)],check=True)
    if name.endswith('.zip'):
        with zipfile.ZipFile(tmp) as z:
            if z.testzip():raise ValueError(name)
    elif name.endswith('.pdf'):
        if not tmp.read_bytes().startswith(b'%PDF') or b'%%EOF' not in tmp.read_bytes()[-1024:]:raise ValueError(name)
    elif b'<tr' not in tmp.read_bytes().lower():raise ValueError(name)
    os.replace(tmp,dst)

if '--refresh' in sys.argv:
    if not (base/'candidate-only').exists():raise ValueError('Use a separate candidate copy')
    # Refresh indices to detect cancellations. Bodies remain cached by document ID/protocol.
    for page in cache.glob('*.json'):
        if page.stem.isdigit():page.replace(page.with_suffix('.previous'))
    for year in range(2020,2027):
        f=f'ipe_cia_aberta_{year}.zip'
        fetch('https://dados.cvm.gov.br/dados/CIA_ABERTA/DOC/IPE/DADOS/'+f,f)
    fetch('https://ri.b3.com.br/pt-br/informacoes-financeiras/historico-de-proventos/','bolsa.html')
    fetch('https://www.investidorpetrobras.com.br/acoes-dividendos-e-dividas/dividendos/','petr')
    fetch('https://api.mziq.com/mzfilemanager/v2/d/5760dff3-15e1-4962-9e81-322a0b3d0bbd/14581997-4233-3b2e-1d82-0d9c766cb7ec?origin=2','bb.pdf')
    subprocess.run(['node',str(here/'avisos.cjs')],check=True)
    for name in ['ipe.py','ipe-empresas.py','ipe-adicional.py']:run(name)

names=set(json.loads((base/'names14.json').read_bytes()))
total=json.loads((cache/'0.json').read_bytes())['recordsTotal']
seen=set()
active=Counter()
for offset in range(0,total,100):
    page=json.loads((cache/f'{offset}.json').read_bytes())
    if page['recordsTotal']!=total or len(page['data'])!=min(100,total-offset):raise ValueError('Incomplete index')
    for item in page['data']:
        if item['id'] in seen:raise ValueError('Duplicate page entry')
        seen.add(item['id'])
        if (item['nomePregao'] or '').strip() in names and item['situacaoDocumento']=='A' and item['status']=='AC':
            xml=ET.parse(cache/(str(item['id'])+'.xml'))
            if xml.find('InformeRendimentos') is None:raise ValueError('Invalid XML')
            active[item['dataEntrega'][6:10]]+=1
inputs=[here/p for p in ['historico.py','publicar-candidato.py','ipe-revisado.json','ipe-retificacoes.json','atualizar.py','auditar-base.py']]
for pattern in ['fnet14/*.json','fnet14/*.xml','*.pdf','*.txt','ipe*.zip','avisos/*.pdf','avisos/*.txt','novos/*.txt','novos/*.pdf','hist/*.json','20??.data','petr','bolsa.html','names14.json']:
    inputs.extend(p for p in base.glob(pattern) if not p.name.startswith('release'))
fingerprint=hashlib.sha256(json.dumps(sorted((p.relative_to(base).as_posix() if base in p.parents else p.name,sha(p)) for p in inputs)).encode()).hexdigest()
marker=base/'fingerprint14d.json'
old=json.loads(marker.read_bytes()) if marker.exists() else {}
release=base/'release14d.txt'
if old.get('inputs')!=fingerprint or not release.exists() or release.read_text()!=old.get('release'):
    run('historico.py')
    run('publicar-candidato.py')
    print('rebuilt')
else:print('unchanged')
key=release.read_text()
if len(key)!=64 or any(c not in '0123456789abcdef' for c in key) or sha(base/(key+'.json'))!=key:raise ValueError('Release mismatch')
audit=dict(inputs=fingerprint,release=key,index=total,active=active,certified=False)
marker.write_text(json.dumps(audit,sort_keys=True,indent=2))
run('auditar-base.py')
print(audit)
