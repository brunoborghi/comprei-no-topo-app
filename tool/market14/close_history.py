"""Read raw B3 cash-market closes independently. No prices from the comparator."""
import json, zipfile
from pathlib import Path
from collections import defaultdict
from pipeline import write, encode

def scan(root):
    codes=json.loads((root/'inv14-official-private.json').read_bytes())['codes']
    series=defaultdict(dict)
    for year in range(2020,2027):
        with zipfile.ZipFile(root/f'market14/{year}.data') as archive:
            with archive.open(f'COTAHIST_A{year}.TXT') as stream:
                for row in stream:
                    if row[:2]!=b'01' or row[24:27]!=b'010' or row[2:10]>b'20261220':continue
                    symbol=row[12:24].decode('latin1').strip()
                    if symbol not in codes:continue
                    day=row[2:10].decode()
                    ym=day[:4]+'-'+day[4:6]
                    if int(row[108:121])<=0:continue
                    key=codes[symbol]
                    ref=series[key].get(ym)
                    if not ref or day>ref['day']:
                        series[key][ym]=dict(day=day,isin=row[230:242].decode().strip(),close=int(row[108:121]),factor=int(row[210:217]))
    write(root/'14-close-private.json',encode(series))
    print(len(series),sum(map(len,series.values())))
if __name__=='__main__':scan(Path('build'))
