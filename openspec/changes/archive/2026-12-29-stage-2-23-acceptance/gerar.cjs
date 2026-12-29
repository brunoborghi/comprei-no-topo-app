const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const read=f=>fs.readFileSync(path.join(__dirname,f),'utf8').replaceAll('\r','');
const json=f=>JSON.parse(read(f));
const check=process.argv.includes('--check');
function emit(f,s){
 const file=path.join(__dirname,f);
 if(check)assert.ok(read(f)===s,'Regenerar '+f);
 else fs.writeFileSync(file,s);
}
const plan=new Map(read('../2026-12-29-stage-2-01-contracts/plano.md').split('\n').filter(l=>/^\| \d\d \| P/.test(l)).map(l=>{const [,key,p,,deps]=l.split('|').map(s=>s.trim());return [key,{p,deps}]}));
// As mudanças ficam em archive/ com a data do arquivamento na frente do nome.
const nome=s=>s.replace(/^\d{4}-\d\d-\d\d-/,'');
const sources=fs.readdirSync(path.dirname(__dirname)).filter(s=>/^stage-2-(0[1-9]|1\d[a-e]?|2[012])-/.test(nome(s)));
const domain=read('dominios.txt').trim().split('\n').map(l=>l.split('|'));
assert.deepEqual(domain.map(r=>r[0]).sort(),sources.map(s=>nome(s).split('-')[2]).sort());
const open=dir=>read('../'+dir+'/tasks.md').split('\n').flatMap((line,i)=>{
 const m=line.match(/^\s*- \[ \] (\S+) (.+)/);
 return m?[{id:m[1],text:m[2].replaceAll('](aceites.md)','](../2026-12-29-stage-2-14-portfolio-returns/publicacao.md)').replaceAll('|','/'),line:i+1}]:[];
});
const evidence = read('segmentos.log.txt');
assert.equal(evidence.match(/^VERIFIED23 20000 3 200000$/gm)?.length,2);
for(const phase of ['clearing','restoring']) assert.ok(evidence.includes('STOP23 20000 '+phase+' 25'));
assert.ok(evidence.includes('COPY23 20000 51 7764990'));
const p0=json('p0.json');
assert.deepEqual(Object.keys(p0),domain.filter(([id])=>plan.get(id.slice(0,2)).p==='P0').map(([id])=>id));
const leitura=json('23-p0-coverage.json');
assert.equal(leitura.length,14);
assert.equal(leitura.at(-1).size,20000);
for(const r of leitura){
 assert.equal(r.mapped,r.size);
 assert.equal(r.rejected,0);
 assert.equal(r.invested,r.expected);
}
const matrix=[],details=[];
for(const [id,product,criteria,recovery] of domain){
 const dir=sources.find(s=>nome(s).split('-')[2]===id);
 const items=open(dir);
 const {p,deps}=plan.get(id.slice(0,2));
 const status=id.startsWith('14')?'Financeiro suspenso':['08','15'].includes(id)?'Fiscal impedido':'Homologação pendente';
 const ref=id.startsWith('14')?'../2026-12-29-stage-2-14-portfolio-returns/publicacao.md':'../'+dir+'/evidencias.md';
 assert.ok(read(ref).length);
 matrix.push('| '+[p,'['+id+']('+ref+')',product,deps,items.map(i=>i.id).join(', ')||'Revalidar',id==='05' ? '[Segmentação](segmentos.md) · '+p0[id] : p0[id] ? '[P0 R1](rodada-p0.md) · '+p0[id] : status,criteria,recovery].join(' | ')+' |');
 for(const i of items)details.push('| ['+id+' · '+i.id+'](../'+dir+'/tasks.md#L'+i.line+') | '+i.text+' |');
}
const phases=fs.readdirSync(path.dirname(__dirname)).filter(s=>nome(s).startsWith('ux-phase-'));
assert.equal(phases.length,5);
const legacy=phases.sort().flatMap(dir=>open(dir).map(i=>'| [UX '+dir.match(/phase-(\d)/)[1]+' · '+i.id+'](../'+dir+'/tasks.md#L'+i.line+') | '+i.text.replace(/\]\((?!https?:).*?\)/g,']')+' |'));
const avaliar = require('./aceite.cjs');
const resultados = ['versao;produto;plataforma;variante;estado;motivo'];
for (const [produto] of domain) {
 for (const plataforma of ['API','Flutter Web','Web React','Flutter nativo']) {
  const escopo = {versao:'RC23.1',produto,plataforma,variante:'integrada'};
  const r = avaliar(escopo);
  resultados.push([...Object.values(escopo),r.estado,r.motivo].join(';'));
 }
}
emit('aceite-inicial.csv',resultados.join('\n')+'\n');
const csv=['versao;plataforma;perfil;largura;altura;tema;estado;evidencia'];
for(const platform of ['Web React','Flutter Web','Flutter nativo']){
 for(const role of ['sem sessão','comum','administrador autorizado']){
  for(const width of [360,390,1200,1440]){
   for(const theme of ['Papel quente','Grafite sóbrio']){
    csv.push(['RC23.1',platform,role,width,width===390?844:width===1200?900:'a registrar',theme,'Não executado',''].join(';'));
   }
  }
 }
}
emit('plataformas.csv',csv.join('\n')+'\n');
emit('matriz.md',`# Matriz única de aceite · RC23.1

[Homologação de 20 mil](segmentos.md) · [Rodada 1 · integridade e recuperação](rodada-p0.md) · **Liberação retida.** 22 changes principais, cinco desdobramentos, ${details.length} caixas abertas incluindo subtarefas. Existem também ${legacy.length} itens de UX ainda abertos nos arquivos das fases. As contagens são de rastreabilidade e podem representar o mesmo impedimento. Revalidar indica checklist de origem fechado, sem aprovação automática da candidata.

[Resultados por plataforma](evidencias.md) · [Situação inicial por produto](aceite-inicial.csv) · [Agenda de ambientes](plataformas.csv) · [Comparativo](custos.md) · [Reversão](reversao.md) · [Retomada financeira](../2026-12-29-stage-2-14-portfolio-returns/publicacao.md)

Prioridade e dependências seguem o plano da 01. Para 14a–e aplicam-se as dependências da frente 14. O identificador leva à evidência anterior. A coluna de pendências aponta para a transcrição integral abaixo.

| Ordem | ID | Produto | Depende de | Abertas | Estado | Critério adicional da candidata | Contenção |
|---|---|---|---|---|---|---|---|
${matrix.join('\n')}

## Pendências da etapa 2 por tarefa

| Origem | Critério ainda aberto |
|---|---|
${details.join('\n')}

## Pendências herdadas da experiência

| Origem | Verificação |
|---|---|
${legacy.join('\n')}

## Protocolo por produto

Cruzar cada produto com as linhas aplicáveis de plataformas.csv. Registrar a execução em cópia por versão, com variante, altura real, dispositivo, papel, resultado, identificador da evidência anonimizada e responsável. Não marcar visual autenticado a partir de teste de widget. Sem sessão deve exibir a barreira de login. Usuário comum não pode confirmar ações administrativas. Só executar escrita em massa isolada. Para nativo, registrar SO e aparelho efetivo ou justificar a inaplicabilidade de uma largura. Cobrir entrada, espera, skeleton, vazio, parcial, erro, retomada, máscara, teclado, foco, retorno e troca de usuário. A ausência de um ambiente mantém a linha pendente.
`);
const baseline=json('../2026-12-29-stage-2-01-contracts/benchmark.json'),candidate=json('23-benchmark.json');
const key=x=>[x.size,x.count,x.warm].join('/');
assert.equal(candidate.length,20);
assert.deepEqual(candidate.map(key),baseline.map(key));
const times=candidate.map((c,i)=>{
 const b=baseline[i];
 assert.equal(c.runs,30);assert.equal(c.callsPerRun,b.callsPerRun);assert.equal(c.returnedRecords,b.returnedRecords);
 return '| '+[c.size,c.count,c.warm?'sim':'não',c.callsPerRun,c.returnedRecords,b.bytes,c.bytes,c.bytes-b.bytes,b.p95,c.p95,((c.p95/b.p95-1)*100).toFixed(1)+'%'].join(' | ')+' |';
});
const emulator=json('23-coverage.json');
assert.equal(emulator.at(-1).size,20000);
assert.equal(emulator.length,14);
for(const row of emulator){assert.equal(row.invested,row.expected);assert.equal(row.mapped,row.size);assert.equal(row.rejected,0)}
emit('custos.md',`# Comparativo de leitura · RC23.1

[Impacto da recuperação segmentada](segmentos.md) · [Base original](../2026-12-29-stage-2-01-contracts/benchmark.json) · [Candidata](23-benchmark.json) · [Emulador](23-coverage.json)

Mesmo PortfolioBaselineTests, repositório simulado, 30 amostras após três aquecimentos, sem rede. Bytes de snapshot serializado antes de enriquecimentos HTTP. Modelo de registros retornados e chamadas sem alteração por cenário. Com resumo e sem resumo são ramos forçados, não taxa de acerto de cache. O recorte de 5.000 para tamanhos maiores é controle de comparação e não atende ao aceite integral.

| Massa | Entregues | Resumo | Chamadas | Registros | Bytes 01 | Bytes 23 | Δ bytes | p95 01 ms | p95 23 ms | Δ p95 |
|---|---|---|---|---|---|---|---|---|---|---|
${times.join('\n')}

## Firestore Emulator · ensaio separado

| Tamanho | Páginas | Revisões conferidas | Mapeados | Rejeitados | Investido esperado e observado | Bytes | ms |
|---|---|---|---|---|---|---|---|
${emulator.map(r=>'| '+[r.size,r.pages,r.revisionChecks,r.mapped,r.rejected,r.invested,r.bytes,r.ms].join(' | ')+' |').join('\n')}

Mudaram campos de cobertura, projeções e contratos desde a 01. O ramo frio inclui reconstrução local. Os tempos variam com carga e JIT. Investigar regressões com processo isolado e telemetria de produção antes de estabelecer limite. Não equiparar registros modelados a leituras cobradas. Taxa real de cache, custo mensal e p95 remoto não mensurados. Nova despesa exige aprovação prévia. O emulador inclui massa distinta com posição de referência adicional.
`);
console.log({changes:domain.length,open:details.length,ux:legacy.length,environments:csv.length-1});
