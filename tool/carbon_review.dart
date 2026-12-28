import 'dart:convert';
import 'dart:io';

// Run after carbon_matrix_test with CAPTURE_CATALOG=true and a web build.
void main() {
  final source = Directory('build/carbon-matrix');
  final target = Directory('build/widgetbook-pilot/revisao')
    ..createSync(recursive: true);
  final entries = <String>[];
  for (var id = 1; File('${source.path}/$id.txt').existsSync(); id++) {
    final title = File('${source.path}/$id.txt').readAsStringSync().trim();
    entries.add(title);
    for (final width in [390, 1200]) {
      for (final theme in ['light', 'dark']) {
        final name = '$id-$width-$theme.png';
        File('${source.path}/$name').copySync('${target.path}/$name');
      }
    }
  }
  File('${target.path}/index.html').writeAsStringSync(
    _page.replaceFirst('MATRIX_ENTRIES', jsonEncode(entries)),
  );
}

const _page = r'''<!DOCTYPE html>
<html lang="pt-BR"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Revisão visual · Comprei no Topo</title>
<style>
@font-face{font-family:Plex;src:url(../assets/assets/fonts/IBMPlexSans-Regular.ttf)}
@font-face{font-family:Plex;src:url(../assets/assets/fonts/IBMPlexSans-SemiBold.ttf);font-weight:600}
*{box-sizing:border-box}body{margin:0;background:#f4f4f4;color:#161616;font:16px Plex,Arial,sans-serif}
header{background:#161616;color:#fff;display:flex;justify-content:space-between;align-items:center;padding:14px 4vw;gap:12px;flex-wrap:wrap}
header span,small{font-size:14px}main{max-width:1580px;padding:26px 4vw;margin:auto}
h1{font:600 clamp(22px,3vw,32px) Plex,Arial,sans-serif;margin:8px 0 14px}p{margin:0 0 20px;line-height:1.45}
nav,section{display:grid;gap:16px;grid-template-columns:repeat(2,minmax(0,1fr))}nav{grid-template-columns:minmax(0,1fr) minmax(0,1fr) auto;margin-bottom:24px}
button,select,a{font:inherit;padding:12px;border:0;min-height:46px;cursor:pointer}
select{width:100%;border-bottom:1px solid #555;background:#fff;margin-top:6px;color:#161616}
button{background:#262626;color:#fff;min-width:48px}nav div{align-self:end;display:flex;gap:1px}a{display:inline-flex;align-items:center;background:#5b2bb8;color:#fff;text-decoration:none;font-size:14px;justify-content:space-between;gap:20px}
a:hover,button:hover{background:#4818a6}a:focus-visible,button:focus-visible,select:focus-visible{outline:3px solid #0f62fe;outline-offset:2px}
figure{background:#fff;margin:0;min-width:0;border:1px solid #ddd}figcaption{display:flex;justify-content:space-between;align-items:center;padding-left:16px;font-weight:600;flex-wrap:wrap;gap:8px}
img{display:block;max-width:100%;height:auto;margin:auto}article{padding:14px;background:#dedee2}footer{font-size:14px;margin-top:18px}
@media(max-width:820px){section,nav{grid-template-columns:1fr}main{padding:18px 12px}nav div{justify-content:space-between}article{padding:6px}figcaption{padding-left:8px}a{gap:6px}}
</style>
<header><strong>Comprei no Topo &nbsp; / &nbsp; Design System</strong><span>Exemplos do catálogo em duas larguras e dois temas</span></header>
<main>
<nav><label>Grupo<select id="group"></select></label><label>Exemplo<select id="example"></select></label><div><button aria-label="Anterior" id="prev">←</button><button aria-label="Próximo" id="next">→</button></div></nav>
<small id="count"></small><h1 id="heading" aria-live="polite"></h1>
<p>Compare os estados iniciais com dados fictícios. Abra a prévia no Widgetbook para testar interações, rolagem e escala do texto.</p>
<section id="matrix"></section><footer>Capturas de testes Flutter dos exemplos do Widgetbook. Os tamanhos correspondem a áreas simuladas em dp.</footer>
</main>
<script>
const entries=MATRIX_ENTRIES.map(t=>t.split(' / ')),get=id=>document.getElementById(id),group=get('group'),example=get('example');
let index=0;
for(const g of new Set(entries.map(e=>e[0])))group.add(new Option(g,g));
function openEntry(i){
index=(i+entries.length)%entries.length;
const [g,name,variant]=entries[index];group.value=g;example.replaceChildren();
entries.forEach(([a,b,d],n)=>{if(a===g)example.add(new Option(d==='Exemplo'?b:b+' · '+d,n))});example.value=index;
get('heading').textContent=variant==='Exemplo'?name:name+' · '+variant;
get('count').textContent='Exemplo '+(index+1)+' de '+entries.length;
const matrix=get('matrix');matrix.replaceChildren();
const path=encodeURIComponent(entries[index].join('/').toLowerCase().replaceAll(' ','-'));
for(const [device,width] of [['Mobile',390],['Desktop',1200]])for(const [mode,label] of [['light','Papel quente'],['dark','Grafite sóbrio']]){
const theme=mode==='dark'?'Grafite%2520s%C3%B3brio':'Papel%2520quente';
const url='../#/?path='+path+'&viewport=%7Bname%3A'+device+'%2520'+width+'%7D&theme=%7Bname%3A'+theme+'%7D';
const f=document.createElement('figure');
f.innerHTML='<figcaption>'+device+' '+width+' · '+label+'<a target="_blank" rel="noopener" href="'+url+'">Widgetbook ↗</a></figcaption><article><img alt="" src="'+(index+1)+'-'+width+'-'+mode+'.png"></article>';
f.querySelector('img').alt=get('heading').textContent+' · '+device+' · '+label;matrix.append(f);
}
history.replaceState(null,'','#'+(index+1));
}
group.onchange=()=>openEntry(entries.findIndex(e=>e[0]===group.value));example.onchange=()=>openEntry(+example.value);get('prev').onclick=()=>openEntry(index-1);get('next').onclick=()=>openEntry(index+1);openEntry((Number(location.hash.slice(1))||15)-1);
</script></html>''';
