'use strict';
// Quadros na Web em 2560 (tarefas 1.14 e 16.5). Usa a compilação de
// `tool/ux_sim` em `build/ux-sim`, com dados fictícios.
//
//   node medir-quadros.cjs <pasta para o perfil e as capturas> [largura] [altura] [execuções]
const {spawn}=require('child_process'),fs=require('fs'),path=require('path'),http=require('http');
const root=process.argv[2];
const [W,H,RUNS]=[+process.argv[3]||2560,+process.argv[4]||900,+process.argv[5]||3];
// Nome, rota, ponto da rolagem e, se preciso, onde clicar antes. Os pontos são
// os de 2560 por 900.
const SCREENS=[
 ['visao','/visao-geral',2200,600],
 ['ativos','/ativos',1400,600,[2397,288]],
 ['raiox','/ativos?ticker=WEGE3',2100,600],
 ['mercado','/mercado',1400,250],
 ['proventos','/proventos',2350,600],
];
const PORT=9337;
const chrome=spawn('C:/Program Files/Google/Chrome/Application/chrome.exe',['--headless=new',`--remote-debugging-port=${PORT}`,`--user-data-dir=${root}/chrome-prof`,`--window-size=${W},${H}`,'--no-first-run','--disable-extensions','about:blank'],{stdio:'ignore'});
const server=spawn(process.execPath,['tool/ux_sim/server.cjs','7391','build/ux-sim'],{stdio:'ignore'});
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
const get=u=>new Promise((ok,no)=>http.get(u,r=>{let b='';r.on('data',d=>b+=d).on('end',()=>ok(b))}).on('error',no));
(async()=>{
 let tabs;for(let i=0;i<40;i++){try{tabs=JSON.parse(await get(`http://127.0.0.1:${PORT}/json`));break}catch{await sleep(250)}}
 const ws=new WebSocket(tabs.find(t=>t.type==='page').webSocketDebuggerUrl);await new Promise(r=>ws.onopen=r);
 let id=0;const wait={};ws.onmessage=m=>{const d=JSON.parse(m.data);if(wait[d.id]){wait[d.id](d);delete wait[d.id]}};
 const cmd=(method,params={})=>new Promise(r=>{wait[++id]=r;ws.send(JSON.stringify({id,method,params}))});
 const ev=async e=>(await cmd('Runtime.evaluate',{expression:e,awaitPromise:true,returnByValue:true})).result?.result?.value;
 await cmd('Page.enable');
 await cmd('Emulation.setDeviceMetricsOverride',{width:W,height:H,deviceScaleFactor:1,mobile:false});
 await cmd('Page.addScriptToEvaluateOnNewDocument',{source:`(()=>{const raf=window.requestAnimationFrame.bind(window);window.__w=[];window.__b=[];
  window.requestAnimationFrame=cb=>raf(t=>{const a=performance.now();cb(t);window.__w.push([a,performance.now()-a])});
  let last=0;const beat=t=>{if(last)window.__b.push(t-last);last=t;raf(beat)};raf(beat)})()`});
 const p=(a,q)=>{a=[...a].sort((x,y)=>x-y);return a.length?a[Math.min(a.length-1,Math.floor(a.length*q))]:NaN};
 for(const [name,route,x,y,click] of SCREENS){
  for(let run=0;run<RUNS;run++){
   await cmd('Page.navigate',{url:'about:blank'});
   await cmd('Page.navigate',{url:'http://localhost:7391/?theme=dark#'+route});await sleep(5000);
   if(click){for(const type of ['mousePressed','mouseReleased'])await cmd('Input.dispatchMouseEvent',{type,x:click[0],y:click[1],button:'left',clickCount:1});await sleep(1500)}
   if(run===0){const s=await cmd('Page.captureScreenshot',{format:'png'});fs.writeFileSync(`${root}/m_${name}_${W}.png`,Buffer.from(s.result.data,'base64'))}
   await ev('window.__w.length=0;window.__b.length=0');
   for(const d of [-2500,2500]){const g=await cmd('Input.synthesizeScrollGesture',{x,y,yDistance:d,speed:2000,gestureSourceType:'mouse',preventFling:true});if(g.error)console.log(g.error)}
   const {w,b,u}=await ev('({w:__w.map(v=>v[1]),b:__b.slice(),u:location.href})');
   const f=n=>n.toFixed(1);
   console.log([name,run+1,'quadros '+w.length,'mediana batida '+f(p(b,.5)),'p95 trabalho '+f(p(w,.95)),'maior '+f(Math.max(...w)),'perdidas '+b.filter(v=>v>25).length,u.split('#')[1]].join(' | '));
  }}
 await cmd('Browser.close').catch(()=>{});
})().catch(e=>console.log(e)).finally(()=>{chrome.kill();server.kill();process.exit()});
