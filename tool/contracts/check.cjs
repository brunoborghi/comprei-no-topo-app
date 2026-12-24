const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const {createHash} = require('node:crypto');
const root = path.resolve(__dirname,'../..');
const web = '../comprei-no-topo-web';
const api = '../comprei-no-topo-api';
const yaml = require(require.resolve('js-yaml',{paths:[root,path.resolve(root,web)]}));
const read = f => fs.readFileSync(path.resolve(root,f),'utf8').replaceAll('\r\n','\n');
const json = f => JSON.parse(read(f));
const dir = 'openspec/changes/stage-2-01-contracts/';
const canonical = x => JSON.stringify(x,(_,v)=>v && typeof v==='object' && !Array.isArray(v)
  ? Object.fromEntries(Object.keys(v).sort().map(k=>[k,v[k]])) : v);
const digest = x => createHash('sha256').update(canonical(x)).digest('hex');
const methods = ['get','post','put','delete','patch','head','options'];
function operations(paths){
  return Object.fromEntries(Object.entries(paths).flatMap(([p,item])=>methods
    .filter(m=>item[m]).map(m=>[m.toUpperCase()+' '+p,item[m]])));
}
function target(key){
  return key.replace(' /api/market/dumps/ingest',' /api/v1/admin/market/dumps/ingest')
    .replace(/ \/api\/market\/(macro|treasury|investor-flow|financials|dumps\/status)/,' /api/v1/intelligence/$1')
    .replace(/ \/api\/(?!v1\/)/,' /api/v1/');
}
function signatures(spec){
  const ops = operations(spec.paths);
  return Object.fromEntries(Object.entries({...ops,...spec.components.schemas,security:spec.security || [],
    schemes:spec.components.securitySchemes || {}}).map(([name,value])=>[name,digest(value)]));
}
function fields(sources){
  const rows=[['origem','contrato','campo','tipo','obrigatório','nulo explícito','enum','unidade']];
  function visit(origin,name,p,s,req){
    if(!s || typeof s!=='object') return;
    const types=[].concat(s.type||s.dart||s.firestore||s.$ref||[]);
    if(p) rows.push([origin,name,p,types.join('|'),req,types.includes('null')||s.nullable===true,
      [].concat(s.enumValues||s.enum||[]).join('|'),s['x-unit']||s.unit||'']);
    for(const [key,v] of Object.entries(s.properties||s.fields||{}))
      visit(origin,name,p?p+'.'+key:key,v,v.required===true||[].concat(s.required||[]).includes(key));
    if(s.items) visit(origin,name,p+'[]',s.items,'');
    for(const part of ['oneOf','anyOf','allOf']) (s[part]||[]).forEach((v,i)=>visit(origin,name,p+part+i,v,''));
  }
  for(const [origin,schemas] of Object.entries(sources))
    for(const name of Object.keys(schemas).sort()) visit(origin,name,'',schemas[name],'');
  return rows.map(r=>r.map(v=>'"'+String(v).replaceAll('"','""')+'"').join(',')).join('\n')+'\n';
}
function capture(file){
  const runtime=json(api+'/tests/CompreiNoTopo.Tests/contracts.runtime.json');
  const published=json(file);
  const local = {...runtime.paths};
  const staged = '/api/v1/portfolio/operations/{operationId}';
  if (!published.paths[staged]) {
    assert.deepStrictEqual(Object.keys(local[staged]).sort(), ['delete','get']);
    delete local[staged];
  }
  for(const [path,method] of [['/api/v1/portfolio/tax-report/reconcile','post'],['/api/v1/portfolio/income-evidence','get'],['/api/v1/portfolio/ledger','get'],['/api/v1/portfolio/tax-report','get'],['/api/v1/portfolio/reset/{id}','get'],['/api/v1/portfolio/reset/{id}/restore','post']]){
    if(!published.paths[path]){
      assert.deepStrictEqual(Object.keys(local[path]),[method]);
      delete local[path];
    }
  }
  const schemas={...runtime.schemas};
  const imports='/api/v1/portfolio/imports/{id}';
  if (!published.paths[imports]) {
    assert.deepStrictEqual(Object.keys(local[imports]).sort(),['get','post']);
    delete local[imports];
    for (const key of ['ImportBatch','ImportLine']) {
      assert.ok(schemas[key] && !published.components.schemas[key]);
      delete schemas[key];
    }
  }
  // Stage 19 adds optional query fields. Keep checking every previously published parameter.
  for(const [endpoint,additions] of [['news',['from','to','feedVersion']],['calendar',['feedVersion']]]){
    const route='/api/v1/market/'+endpoint;
    const prior=published.paths[route]?.get?.parameters??[];
    if(prior.some(p=>p.name==='feedVersion'))continue;
    const op=local[route].get;
    const extra=op.parameters.filter(p=>additions.includes(p.name));
    assert.deepStrictEqual(extra.map(p=>p.name),additions);
    for(const p of extra){
      assert.equal(p.in,'query');
      assert.ok(!p.required);
      assert.equal(p.schema.format,p.name==='feedVersion'?'int32':'date');
    }
    local[route]={...local[route],get:{...op,parameters:op.parameters.filter(p=>!additions.includes(p.name))}};
  }
  assert.deepStrictEqual(local,published.paths);
  assert.deepStrictEqual(schemas,published.components.schemas);
  const server=require(path.resolve(root,web,'tools/contract-surface.cjs'))();
  assert.deepStrictEqual(server,json(web+'/tools/surface.json'));
  const webSpec=yaml.load(read(web+'/openspec/contracts/openapi.yaml'));
  const webStore=json(web+'/openspec/contracts/firestore-contract.json');
  assert.equal(server.database,webStore.firebase.firestoreDatabaseId);
  const source=read(api+'/src/CompreiNoTopo.Infrastructure/Persistence/Firestore/FirestoreSharedMarketRepository.cs');
  const physical=[...source.matchAll(/Collection\("market"\).Document\("shared"\).Collection\("(\w+)"\)/g)]
    .map(m=>'/market/shared/'+m[1]);
  const flowStore=read(api+'/src/CompreiNoTopo.Infrastructure/Persistence/Firestore/FirestoreInvestorFlowStore.cs');
  if(flowStore.includes('Document("market/shared/investorFlow/daily")'))
    physical.push('/market/shared/investorFlow');
  for(const [,name] of source.matchAll(/Collection\("(reviews|confirmations)"\)/g))
    physical.push('/market/shared/corporateEvents/{ticker}/'+name);
  const series = read(api+'/src/CompreiNoTopo.Infrastructure/Persistence/Firestore/OfficialSeries.cs');
  if(series.includes('reference.Collection("seriesRevisions")'))
    physical.push('/market/shared/monthlyCloses/{ticker}/seriesRevisions');
  physical.sort();
  const [app,db]=current();
  const repo=read(api+'/src/CompreiNoTopo.Infrastructure/Persistence/Firestore/FirestorePortfolioCoverage.cs');
  const limits={pageSize:Number(repo.match(/const int PageSize = (\d+);/)?.[1])};
  assert.ok(repo.includes('OrderBy(FieldPath.DocumentId).Limit(PageSize)'));
  assert.ok(repo.includes('ordered.StartAfter(cursor)'));
  assert.ok(repo.includes('Collection("consolidated").Document("revision")'));
  assert.deepStrictEqual(limits,db.apiReadLimits);
  assert.ok(repo.includes('Collection("consolidated").Document("summary")'));
  const csv=fields({publicado:published.components.schemas,local06:{ImportBatch:runtime.schemas.ImportBatch,ImportLine:runtime.schemas.ImportLine},app:app.components.schemas,web:webSpec.components.schemas,
    firestoreApp:db.collections,firestoreWeb:webStore.collections});
  if(process.argv[2]==='--candidate') fs.writeFileSync(path.resolve(root,'build/campos.csv'),csv);
  else assert.equal(csv,read(dir+'campos.csv'));
  return {limits,fieldsDigest:digest(csv),routes:runtime.routes,physical,version:published.info.version,publicDigest:digest([published.paths,published.components.schemas]),runtimeDigest:digest([runtime.paths,runtime.schemas]),
    published:Object.keys(operations(published.paths)).sort(),server,web:signatures(webSpec),
    webFields:Object.fromEntries(Object.entries(webStore.collections).map(([k,c])=>[k,Object.keys(c.fields).sort()]))};
}
function dart(){
  const files={};
  for(const f of fs.readdirSync(path.resolve(root,'lib'),{recursive:true}).sort()){
    if(!f.endsWith('.dart')) continue;
    const refs=[...read('lib/'+f).matchAll(/['"](\/api\/[^'"?\s]+)/g)]
      .map(m=>m[1].replace(/\$\{[^}]+\}|\$\w+/g,'{}'));
    if(refs.length) files[f.replaceAll('\\','/')]=[...new Set(refs)].sort();
  }
  return files;
}
function callers(refs,key){
  const p=key.split(' ')[1].replace(/\{[^}]+\}/g,'{}');
  return Object.keys(refs).filter(f=>refs[f].includes(p)).sort().join('|');
}
function inventory(ref,spec,clients){
  const ops=operations(spec.paths);
  return [...new Set([...Object.keys(ref.routes),...Object.keys(ops),...ref.server.node,
    ...Object.keys(ref.web).filter(k=>k.includes(' /'))])].sort().map(key=>{
    const v1=target(key), policy=ref.routes[key];
    if(key!==v1) {
      assert.ok(ref.routes[v1],v1);
      assert.equal(policy,ref.routes[v1],key);
    }
    if(ops[key]?.['x-policy']) assert.equal(ops[key]['x-policy'],policy,key);
    const flutter=callers(clients,key), browser=callers(ref.server.clients,key);
    const status=[key!==v1?'alias':'',!ops[key]?(Object.keys(ops).some(o=>target(o)===key)?'via alias':'lacuna YAML app'):'',!policy?'ausente .NET':'',
      !flutter&&!browser?'sem literal cliente':''].filter(Boolean).join('|') || 'direta';
    return [key,v1,policy,ref.published.includes(key)?ref.version:'',!!ops[key],ref.server.node.includes(key),
      !!ref.web[key],flutter,browser,status];
  });
}
function storage(ref,db){
  assert.equal(db.firebase.firestoreDatabaseId,ref.server.database);
  assert.ok(read('lib/core/config/env_config.dart').includes(ref.server.database));
  for(const c of Object.values(db.collections)){
    if(c.path.startsWith('/market/') && c.physicalPath!==null)
      assert.ok(ref.physical.includes(c.path.split('/').slice(0,-1).join('/')),c.path);
  }
  assert.deepStrictEqual(db.apiReadLimits,ref.limits);
  assert.equal(db.collections.consolidatedSummary.path,'/users/{userId}/consolidated/summary');
  for(const k of ['classTargets','cerradoNotes']){
    assert.ok(db.collections.users.fields[k] && ref.webFields.users.includes(k));
  }
  return Object.fromEntries(Object.entries(db.collections).map(([k,c])=>[k,digest(c)]));
}
function exceptions(list,date){
  for(const item of list) assert.ok(item.owner && item.exit && /^\d{4}-\d\d-\d\d$/.test(item.until)
    && date<=item.until, 'Exceção incompleta ou vencida '+item.id);
}
function current(){
  return [yaml.load(read('openspec/contracts/openapi.yaml')),json('openspec/contracts/firestore-contract.json')];
}
function render(ref){
  const [spec,db]=current(),clients=dart();
  const rows=inventory(ref,spec,clients);
  const ledger=json('tool/contracts/exceptions.json');
  exceptions(ledger,new Date().toISOString().slice(0,10));
  const csv=[['operação','destino','política .NET','OpenAPI público','YAML app','Node','YAML web','Dart','Web','classificação'],...rows]
    .map(r=>r.map(v=>'"'+String(v??'').replaceAll('"','""')+'"').join(',')).join('\n')+'\n';
  const lock={ref,clients,app:signatures(spec),collections:storage(ref,db),store:digest(db),exceptions:digest(ledger)};
  return [lock,csv];
}
module.exports={render,digest,inventory,storage,current,dart,exceptions,signatures,operations};
if(require.main===module){
  const [, ,mode,file]=process.argv;
  const lock='tool/contracts/reference.json';
  const ref=file?capture(file):json(lock).ref;
  const [actual,csv]=render(ref);
  if(mode==='--candidate' && file){
    fs.mkdirSync(path.resolve(root,'build'),{recursive:true});
    fs.writeFileSync(path.resolve(root,'build/reference.json'),JSON.stringify(actual,null,2)+'\n');
    fs.writeFileSync(path.resolve(root,'build/contratos.csv'),csv);
  } else {
    assert.equal(ref.fieldsDigest,digest(read(dir+'campos.csv')));
    assert.deepStrictEqual(actual,json(lock));
    assert.equal(csv,read(dir+'contratos.csv'));
  }
  console.log(Object.keys(ref.routes).length+' rotas .NET, '+ref.published.length+' operações públicas, '+ref.server.node.length+' rotas Node');
}
