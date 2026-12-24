"""Reconcile published liquidation components separately from personal tax cost."""
from decimal import Decimal as D
from pathlib import Path
from collections import Counter
from pipeline import encode,write,digest
from coverage_fii import read
import json

def run(root):
    # FNET 1247180, amortization table and narrative. All values per original unit.
    cash,units,total,factor=map(D,('4.306051918','73.78706886','78.09312078','0.884794245'))
    if (cash+units).quantize(D('.00000001'))!=total:raise ValueError('liquidation total')
    ledger=read(root/'14-ledger-private.json')
    event,=[e for e in ledger['events'] if e['ticker']=='IRDM11' and e['kind']=='Amortizacao']
    if D(event['rate'])!=cash or event['record']!='2025-11-27':raise ValueError('notice')
    book=json.loads((root/'inv14-import.json').read_bytes(),parse_float=D)
    original=[t for t in book if t['ticker']=='IRDM11' and t['date']<=event['record']]
    if not original or any(t['type']!='Compra' or t['currency']!='BRL' for t in original):raise ValueError('unresolved basis')
    n=sum(t['quantity'] for t in original)
    cost=sum(t['totalBrl']+t['feesBrl'] for t in original)
    def leg(symbol,kind,day):
        t,=[t for t in book if t['date']==day and t['group']=='Conversão' and t['ticker']==symbol and t['type']==kind]
        return t['quantity']
    receipt=leg('IRIM15','Compra','2025-12-02')
    if n!=leg('IRDM11','Venda','2025-12-02') or receipt!=leg('IRIM15','Venda','2025-12-10') or receipt!=leg('IRIM11','Compra','2025-12-10'):
        raise ValueError('transfer')
    if receipt!=int(n*factor):raise ValueError('factor')
    detail=dict(originalUnits=n,bookCost=cost,cashGross=n*cash,receiptValue=n*units,
        theoreticalUnits=n*factor,wholeUnits=receipt,fraction=n*factor-receipt)
    write(root/'14-liquidation-private.json',encode({k:str(v) for k,v in detail.items()}))
    report=read(root/'inv14-official-private.json')['report']
    http=read(root/'14-http.json')
    before=read(root/'before-bases-private.json')['report']
    def missing(r):return {(s['Key'],p['Input']['Month']) for s in r['Instruments'] for p in s['Points'] if p['Gap']=='missing_close'}
    if missing(report)-missing(before):raise ValueError('regressed')
    info=read(root/'14-history.json')
    closes=Counter(p['check'] for s in info['added'].values() for p in s.values())
    control=read(root/'14-cost-control/inv14-official.json')['matched']
    if len(control)!=1259 or control!=read(root/'inv14-official.json')['matched']:raise ValueError('control')
    out=dict(http=http,previousPoints=26,missingBefore=len(missing(before)),missingNow=len(missing(report)),
        prices=closes,hashes=info['hashes'],paymentStatus=Counter(x['status'] for x in control),
        liquidation=dict(document=1247180,notice=event['id'],xmlHash=event['hash'],cash=str(cash),unitsValue=str(units),
        total=str(total),factor=str(factor),fractionPending=n*factor!=receipt,bookReconciled=True,taxCertified=False))
    write(root/'14-bases.json',encode(out))
    print(out['prices'],out['liquidation'])

if __name__=='__main__':run(Path('build'))
