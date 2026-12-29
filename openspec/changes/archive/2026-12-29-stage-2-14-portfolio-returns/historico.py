"""Run inside build/market14. No investor cash flow or comparator input."""
from collections import Counter,defaultdict
from datetime import date,datetime
from decimal import Decimal
from pathlib import Path
from hashlib import sha256
import re,json,xml.etree.ElementTree as ET

def digest(p):
    return sha256(p.read_bytes()).hexdigest()

def br(s):
    return datetime.strptime(s,'%d/%m/%Y').date().isoformat()

def distributions(xml):
    root=ET.fromstring(xml)
    general=root.find('DadosGerais')
    info=root.find('InformeRendimentos')
    for p in info.findall('Provento') or [info]:
        ticker=(p.findtext('CodNegociacao') or general.findtext('CodNegociacaoCota') or '').strip().upper()
        isin=(p.findtext('CodISIN') or general.findtext('CodISINCota') or '').strip().upper()
        for r in p.findall('Rendimento'):
            if not len(r): continue
            yield ticker,isin,r.findtext('DataBase'),r.findtext('DataPagamento'),r.findtext('ValorProvento') or r.findtext('ValorProventoCota')

def main():
    stats=Counter()
    groups=defaultdict(list)
    audit=[]
    amort=[]
    folder=Path('fnet14')
    docs={}
    seen=set()
    names=set(json.loads(Path('names14.json').read_text()))
    for page in sorted(folder.glob('*.json')):
        for x in json.loads(page.read_bytes())['data']:
            stats['indexed']+=1
            if x['id'] in seen:raise ValueError('Documento repetido entre páginas')
            seen.add(x['id'])
            if (x['nomePregao'] or '').strip() not in names:continue
            if x['situacaoDocumento']!='A' or x['status']!='AC':
                stats['inactive']+=1
                continue
            docs[x['id']]=x
    def add(ticker,record,pay,value,jcp,source,key,revision,raw,**extra):
        if not record or not pay or not value or date.fromisoformat(record)>date.fromisoformat(pay) or not Decimal(value).is_finite() or Decimal(value)<=0:
            stats['invalid']+=1
            return
        if record>'2026-12-20' or record<'2020-01-01':
            stats['outside']+=1
            return
        groups[ticker,record,pay,jcp].append(dict(Ticker=ticker,Record=record,Pay=pay,Rate=float(value),Jcp=jcp,Source=source,Id=key,Revision=revision,Hash=digest(raw),**extra))
    for key,x in sorted(docs.items()):
        file=folder/f'{key}.xml'
        if not file.exists():
            stats['missing']+=1
            continue
        stats['documents']+=1
        xml=file.read_bytes()
        if not ET.fromstring(xml).findall('.//Rendimento/DataBase'):stats['without_income_date']+=1
        root=ET.fromstring(xml)
        for entry in root.findall('.//Amortizacao'):
            if entry.findtext('DataBase'):
                amort.append(dict(id=key,version=x['versao'],date=entry.findtext('DataBase'),payment=entry.findtext('DataPagamento'),hash=digest(file)))
                stats['amortizations']+=1
        try:
            for ticker,isin,record,pay,value in distributions(xml):
                if not re.fullmatch('[A-Z0-9]{4}11',ticker) or not re.fullmatch('BR'+ticker[:4]+'CTF[0-9]{3}',isin):
                    stats['identity_review']+=1
                    continue
                add(ticker,record,pay,value,False,'fundosnet','fnet-'+str(key),int(x['versao']),file,Isin=isin,Delivery=x['dataEntrega'])
        except (ValueError,ArithmeticError,ET.ParseError,AttributeError):
            stats['parse_error']+=1
    ri=Path('petr')
    pdfs={p.stem:p.read_text(encoding='utf8') for p in Path().glob('009512IPE*.txt') if b'%%EOF' in p.with_suffix('.pdf').read_bytes()[-1024:]}
    stats['cvm_texts']=len(pdfs)
    active=False
    for i,tr in enumerate(re.findall(r'<tr\b[^>]*>(.*?)</tr>',ri.read_text(encoding='utf8'),re.S|re.I)):
        row=' '.join(re.sub('<[^>]*>',' ',tr).split())
        if 'PN – PETR4' in row:
            active=True
            continue
        if not active:continue
        if 'U$S' in row:break
        if 'PAGO' not in row:continue
        m=re.search(r'PAGO ([\d/]+) ([\d/]+) ([\d/]+) R\$ *([\d,]+) R\$ *[\d, ]+ (Dividendos|JCP)',row)
        if not m:
            stats['ri_review']+=1
            continue
        pay,announcement,record,value,kind=m.groups()
        mentions=[k for k,v in pdfs.items() if value in v and k.startswith('009512IPE'+pay.replace('/',''))]
        add('PETR4',br(record),br(pay),value.replace(',','.'),kind=='JCP','ri','ri-petr4-'+str(i),1,ri,Announcement=br(announcement),CvmCandidates=sorted(mentions))
    # Reviewed Petrobras IPE notices. Total includes JCP. No Selic or ADR inference.
    for item in json.loads(Path(__file__).with_name('ipe-revisado.json').read_text()):
        protocol=item['protocol']
        raw=Path(protocol+'.pdf')
        if protocol not in pdfs or digest(raw)!=item['sha256']:
            stats['ipe_revision_review']+=1
            continue
        total=Decimal(item['total'])
        interest=Decimal(item['jcp'])
        assert total>interest>=0
        for kind,value in [('div',total-interest),('jcp',interest)]:
            if value:
                add('PETR4',item['record'],item['payment'],str(value),kind=='jcp','cvm-ipe',protocol+'-'+kind,1,raw,Protocol=protocol)
    # Reconcile declared per-share values against subsequent issuer notices,
    # excluding the separately itemized monetary adjustment.
    for change in json.loads(Path(__file__).with_name('ipe-retificacoes.json').read_text()):
        protocol=change['protocol']
        raw=Path(protocol+'.pdf')
        for kind in ('div','jcp'):
            rate=change[kind]
            if not rate:continue
            rows=groups['PETR4',change['record'],change['payment'],kind=='jcp']
            if len(rows)!=1 or rows[0]['Source']!='ri' or protocol not in pdfs or digest(raw)!=change['sha256']:
                raise ValueError('Revisar documentos antes de substituir a declaração '+protocol)
            old=rows[0]
            rows[0]={**old,'Source':'cvm-ipe','Id':protocol+'-'+change['payment']+'-'+kind,
                     'Hash':change['sha256'],'Rate':float(rate),'Original':old,'Revision':2}
            stats['revised']+=1
    events=[]
    for key,rows in sorted(groups.items()):
        if len(rows)!=1:
            audit.extend(rows)
            stats['ambiguous_rows']+=len(rows)
            continue
        events.extend(rows)
    stats.update(e['Source'] for e in events)
    stats['ri_same_day_value']=sum(bool(e.get('CvmCandidates')) for e in events)
    for name,data in [('amort',amort),('events',events),('review',audit),('stats',stats)]:
        Path(name+'14.json').write_text(json.dumps(data,sort_keys=True,indent=1),encoding='utf8')
    print(stats)
if __name__=='__main__':main()
