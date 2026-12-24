import csv,zipfile,io,subprocess,re,pathlib
from pypdf import PdfReader
for year in range(2020,2027):
 name=f'ipe_cia_aberta_{year}'
 path=pathlib.Path(name+'.zip')
 if not path.exists():subprocess.run(['curl.exe','-fsS','https://dados.cvm.gov.br/dados/CIA_ABERTA/DOC/IPE/DADOS/'+path.name,'-o',str(path)],check=True)
 with zipfile.ZipFile(path) as z:
  for row in csv.DictReader(io.TextIOWrapper(z.open(name+'.csv'),encoding='latin1'),delimiter=';'):
   if row['Codigo_CVM'] not in ('12653','21490','14664','20257','4170','23159') or row['Categoria']!='Aviso aos Acionistas' or not re.search('jcp|dividendo|remuneraç|provento|pagamento de juros',row['Assunto'],re.I):continue
   url=row['Link_Download']
   if not url.startswith('https://www.rad.cvm.gov.br/ENET/') or not re.fullmatch('[0-9IPE-]+',row['Protocolo_Entrega']):continue
   pathlib.Path('novos').mkdir(exist_ok=True)
   pdf=pathlib.Path('novos')/pathlib.Path(row['Protocolo_Entrega']+'.pdf')
   if not pdf.exists():subprocess.run(['curl.exe','-fsS','--max-time','20',url,'-o',str(pdf)])
   if pdf.exists() and pdf.read_bytes().startswith(b'%PDF') and b'%%EOF' in pdf.read_bytes()[-1024:]:
    pdf.with_suffix('.txt').write_text('\n'.join(p.extract_text() for p in PdfReader(pdf).pages),encoding='utf8')
    print(year,pdf)
