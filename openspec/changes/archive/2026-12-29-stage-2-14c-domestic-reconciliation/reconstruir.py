"""Execute inside build/market14. No investor inputs."""
import hashlib,json
from pathlib import Path
from datetime import date
from decimal import Decimal
from pypdf import PdfReader

def document(source):
    path=Path('novos')/(source['protocol']+'.pdf')
    if hashlib.sha256(path.read_bytes()).hexdigest()!=source['sha256']:
        raise ValueError('review revision '+path.name)
    return ' '.join(' '.join(p.extract_text() for p in PdfReader(path).pages).split())

def build():
    old=Path('release14e.txt').read_text().strip()
    data=Path(old+'.json').read_bytes()
    if hashlib.sha256(data).hexdigest()!=old:raise ValueError('baseline')
    events=json.loads(data)
    for row in json.loads(Path(__file__).with_name('avisos.json').read_bytes()):
        record,pay=row['record'],row['payment']
        if date.fromisoformat(pay)<date.fromisoformat(record):raise ValueError('dates')
        document(row['recordSource'])
        text=document(row['paymentSource'])
        for kind in ('div','jcp'):
            rate=Decimal(row[kind])
            if not rate:continue
            if row[kind].replace('.',',') not in text:raise ValueError('review rate')
            source=row['paymentSource']
            events.append(dict(Ticker=row['ticker'],Record=record,Pay=pay,Rate=float(rate),Jcp=kind=='jcp',
                Source='cvm-ipe',Id='-'.join([source['protocol'],row['ticker'],record,kind]),
                Revision=1,Hash=source['sha256'],RecordHash=row['recordSource']['sha256'],
                RecordSource=row['recordSource']['protocol']))
    pins=json.loads(Path(__file__).with_name('revisoes.json').read_bytes())
    def source(day):
        name,=[p for p in pins if day in p]
        if hashlib.sha256(Path(name).read_bytes()).hexdigest()!=pins[name]:raise ValueError('review '+name)
        return Path(name).stem,pins[name]
    for day in ['16022022','18022021','23022026']:source(day)
    for day,record,pay,amount in [
        ('08022021','2021-02-11','2021-02-25','0.47480752377'),
        ('02082021','2021-08-11','2021-08-23','0.52087499717'),
        ('07022022','2022-02-10','2022-02-23','0.91715446701'),
        ('08082022','2022-08-17','2022-08-29','1.03604452820')]:
        protocol,pin=source(day)
        events.append(dict(Ticker='BBSE3',Record=record,Pay=pay,Rate=float(amount),Jcp=False,Source='cvm-ipe',Id=protocol+'-div',Revision=1,Hash=pin))
    # The issuer separates the declared principal from monetary adjustment.
    adjustments=[]
    for day,record,amount,adjustment in [
        ('13032024','2023-11-21','0.67267350','0.01596994'),
        ('15052024','2024-04-25','0.55015787','0.02237057'),
        ('15052024','2024-05-02','0.84962838','0.03454767'),
        ('13062024','2024-04-25','0.55015787','0.02733727'),
        ('13062024','2024-05-02','0.84962838','0.04221792')]:
        protocol,pin=source(day)
        pay='2024-'+day[2:4]+'-20'
        event,=[e for e in events if e['Ticker']=='PETR4' and e['Record']==record and e['Pay']==pay and not e['Jcp']]
        if event['Source']!='ri':raise ValueError('unexpected prior')
        event.update(Original=dict(event),Source='cvm-ipe',Hash=pin,Revision=event['Revision']+1,Rate=float(amount),Protocol=protocol)
        adjustments.append(dict(record=record,payment=pay,adjustment=adjustment,protocol=protocol))
    Path('ajustes14f.json').write_text(json.dumps(adjustments))
    protocol,pin=source('429650')
    text=' '.join(PdfReader('galg429650.pdf').pages[4].extract_text().split())
    if not all(x in text for x in ('GALG11','0,082','07/03/2023','28/02/2023')):raise ValueError('GALG11')
    events.append(dict(Ticker='GALG11',Record='2023-02-28',Pay='2023-03-07',Rate=0.082,Jcp=False,
                       Isin='BRGALGCTF009',Source='fundosnet',Id='report-429650-p5',Revision=1,Hash=pin))
    if len({(x['Ticker'],x['Record'],x['Pay'],x['Jcp']) for x in events})!=len(events):raise ValueError('overlap')
    data=json.dumps(sorted(events,key=lambda x:x['Id']),sort_keys=True).encode()
    key=hashlib.sha256(data).hexdigest()
    Path(key+'.json').write_bytes(data)
    Path('release14f.txt').write_text(key)
    print(key,len(events))
if __name__=='__main__':build()
