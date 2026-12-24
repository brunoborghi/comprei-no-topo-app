"""Run from Flutter root. One cycle by default. --loop refreshes daily in candidate workspace."""
import subprocess,sys,time
from pathlib import Path
here=Path(__file__).resolve().parent
base=Path('build/market14').resolve()
def cycle(refresh):
    if refresh:
        subprocess.run([sys.executable,str(here/'atualizar.py'),'--refresh'],check=True)
        subprocess.run([sys.executable,str(here/'fatos.py')],cwd=base,check=True)
    for name,args in [('vale.py',[]),('verificar.py',['--exercise'])]:
        subprocess.run([sys.executable,str(here/name),*args],cwd=base,check=True)
while True:
    cycle('--refresh' in sys.argv or '--loop' in sys.argv)
    if '--loop' not in sys.argv:break
    time.sleep(86400)
