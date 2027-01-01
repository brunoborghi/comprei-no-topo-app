const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const {createHash} = require('node:crypto');
const root = path.resolve(__dirname,'../..');
const api = '../comprei-no-topo-api';
const yaml = require(require.resolve('js-yaml',{paths:[root]}));
const read = f => fs.readFileSync(path.resolve(root,f),'utf8').replaceAll('\r\n','\n');
const json = f => JSON.parse(read(f));
const dir = 'openspec/changes/archive/2026-12-29-stage-2-01-contracts/';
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
// Historical published API baseline. Keep explicit, operation-level approvals for each cut.
const retired = new Set([
  'POST /api/v1/admin/market/dumps/ingest', 'POST /api/v1/admin/market/snapshots/refresh',
  'POST /api/v1/admin/market/dividends/{ticker}/preview', 'POST /api/v1/admin/market/dividends/{ticker}/confirm'
]);
const expanded = new Set([
  'GET /api/v1/market/fundamentals/{ticker}', 'GET /api/v1/portfolio/fundamentals',
  'GET /api/v1/portfolio/benchmarks', 'GET /api/v1/portfolio/income-evidence',
  'GET /api/v1/portfolio', 'POST /api/v1/admin/market/sync-fundamentals',
  'DELETE /api/v1/portfolio/transactions/{id}',
  'GET /api/v1/admin/system/status', 'GET /api/v1/intelligence/financials/{ticker}'
]);
// Leituras de fundamentos (mudança brapi-fundamentos, onda 0). Sem dado, todas respondem 404 com o motivo.
const ticker = ['ticker','path',true], period = ['period','query',false];
// Recusas de toda rota que chama o modelo.
const asked = {429:'InsightRefusal',502:'InsightRefusal',503:null};
const readings = {
  'GET /api/v1/market/financials/{ticker}':['AllowlistedInvestor',{200:'CvmFinancialsPayload',400:null,404:'ReadingUnavailable'},[ticker,period]],
  'GET /api/v1/market/fii/{ticker}':['AllowlistedInvestor',{200:'FiiReading',400:null,404:'ReadingUnavailable'},[ticker]],
  'GET /api/v1/market/screener':['AllowlistedInvestor',{200:'ScreenerReading',400:'ScreenerRefusal',404:'ReadingUnavailable'},
    ['market','search','sector','sortBy','sortOrder','page','limit'].map(n=>[n,'query',false])],
  'GET /api/v1/portfolio/exposure':['AllowlistedInvestor',{200:'ExposureReading',404:'ReadingUnavailable',409:null,503:null},[]],
  'GET /api/v1/admin/market/fundamentals/compare':['AdminInvestor',{200:'FundamentalsComparison',404:'ReadingUnavailable'},[]],
  // Mudança brapi-fonte-principal, onda 2.
  'GET /api/v1/admin/market/closes/compare':['AdminInvestor',{200:'ClosesComparison',404:'ReadingUnavailable'},[]],
  // Mudança brapi-acompanhamento, onda 0.
  'GET /api/v1/market/ownership/{ticker}':['AllowlistedInvestor',{200:'OwnershipReading',400:null,404:'ReadingUnavailable'},[ticker]],
  'GET /api/v1/market/options/{ticker}':['AllowlistedInvestor',{200:'OptionsReading',400:null,404:'ReadingUnavailable'},[ticker]],
  'GET /api/v1/market/options/{ticker}/chain':['AllowlistedInvestor',{200:'OptionChainReading',400:null,404:'ReadingUnavailable'},
    [ticker,['expiration','query',false],['side','query',false]]],
  'POST /api/v1/admin/alerts/evaluate':['MarketJob',{200:'AlertsEvaluation',404:'ReadingUnavailable',503:null},[]],
  // Mudança widget-android. O cliente é o Kotlin da tela inicial, não o Dart.
  'GET /api/v1/portfolio/widget':['AllowlistedInvestor',{200:'PortfolioWidgetView',304:null,409:null,503:null},[]],
  // Mudança recargas-e-configuracao, onda 0.
  'GET /api/v1/config':['AllowlistedInvestor',{200:'ClientSettingsResponse',304:null},[]],
  'GET /api/v1/admin/config':['AdminInvestor',{200:'AdminSettingsResponse',503:null},[]],
  'PUT /api/v1/admin/config':['AdminInvestor',{200:'AdminSettingsResponse',400:null,409:'SettingsConflictResponse',422:'SettingsRefusedResponse',503:null},[]],
  'GET /api/v1/admin/config/history':['AdminInvestor',{200:'SettingsHistoryResponse',400:null,503:null},[['limit','query',false]]],
  'GET /api/v1/admin/usage/brapi':['AdminInvestor',{200:'BrapiUsageResponse',400:null},[['days','query',false]]],
  'GET /api/v1/admin/usage/ai':['AdminInvestor',{200:'AiUsageResponse',400:null,503:null},[['days','query',false]]],
  'GET /api/v1/admin/access':['AdminInvestor',{200:'AccessListsResponse',503:null},[]],
  'PUT /api/v1/admin/access':['AdminInvestor',{200:'AccessListsResponse',400:null,409:'SettingsConflictResponse',422:'SettingsRefusedResponse',503:null},[]],
  // Mudança jornada-de-ia, ondas 1 e 2 da API. Só os POST chamam o modelo.
  'GET /api/v1/ai/budget':['AllowlistedInvestor',{200:'AiBudgetResponse',503:null},[]],
  'GET /api/v1/ai/findings/seen':['AllowlistedInvestor',{200:'SeenFindingsResponse',503:null},[]],
  'PUT /api/v1/ai/findings/seen':['AllowlistedInvestor',{200:'SeenFindingsResponse',503:null},[]],
  'GET /api/v1/ai/letters':['AllowlistedInvestor',{200:'LettersResponse',400:'InsightRefusal',503:null},[['limit','query',false]]],
  'POST /api/v1/ai/letters':['AllowlistedInvestor',{200:'LetterResponse',201:'LetterResponse',...asked},[]],
  'POST /api/v1/ai/explanations':['AllowlistedInvestor',{200:'ExplanationResponse',409:'InsightRefusal',422:'InsightRefusal',...asked},[]],
  'GET /api/v1/ai/theses':['AllowlistedInvestor',{200:'ThesesResponse',503:null},[]],
  'PUT /api/v1/ai/theses/{ticker}':['AllowlistedInvestor',{200:'Thesis',409:'InsightRefusal',422:'InsightRefusal',503:null},[ticker]],
  'DELETE /api/v1/ai/theses/{ticker}':['AllowlistedInvestor',{204:null,503:null},[ticker]],
  'POST /api/v1/ai/theses/{ticker}/check':['AllowlistedInvestor',{200:'Thesis',404:'InsightRefusal',409:'InsightRefusal',...asked},[ticker]],
  'POST /api/v1/ai/earnings-notes/{ticker}':['AllowlistedInvestor',{200:'EarningsNoteResponse',404:'ReadingUnavailable',...asked},[ticker]]
};
// As rotas de IA publicadas ganharam o 429 com o motivo do teto do dia.
const limited = new Set(['analyze-asset','market-briefing','analyze-import'].map(n=>'POST /api/v1/ai/'+n));
// Filtros da versão 3 do feed de notícias.
const newsFilters = ['minImportance','eventTypes'];
// Esquemas publicados que ganharam o mapa evidence (tarefa 2.5 de pendencias-da-carteira).
const evidenced = new Set(['DailyTwrMonth','ManagementClass','ManagementInstrument','ManagementMonth']);
function verifyReadings(runtime,next){
  const params = op => (op.parameters || []).map(p=>[p.name,p.in,p.required===true]);
  const shapes = op => Object.fromEntries(Object.entries(op.responses).map(([status,r])=>
    [status,r.content?.['application/json'].schema.$ref.split('/').pop() ?? null]));
  for(const [route,[policy,responses,parameters]] of Object.entries(readings)){
    assert.equal(runtime.routes[route],policy,route);
    assert.deepEqual(shapes(next[route]),responses,route);
    assert.deepEqual(params(next[route]),parameters,route);
  }
  // O endereço antigo das demonstrações responde igual ao novo.
  const older=next['GET /api/v1/intelligence/financials/{ticker}'], newer=next['GET /api/v1/market/financials/{ticker}'];
  assert.deepEqual([older.parameters,older.responses],[newer.parameters,newer.responses]);
  assert.equal(shapes(next['GET /api/v1/admin/system/status'])[200],'SystemStatusResponse');
}
// Extrato de previdência (API #78). O app consome pela tela do extrato, na mudança previdencia-renda-fixa-e-sinais-twr.
const statements = {
  'POST /api/v1/portfolio/statements/preview':{200:'StatementPreview',400:null},
  'POST /api/v1/portfolio/statements/import':{200:'StatementImportResult',400:null,409:'StatementImportResult',428:null},
  'POST /api/v1/portfolio/statements/migrations/{id}/revert':{200:'StatementRevertResult',404:null,428:null}
};
function verifyStatements(runtime,next){
  for(const [route,responses] of Object.entries(statements)){
    assert.equal(runtime.routes[route],'AllowlistedInvestor',route);
    assert.deepEqual(Object.keys(next[route].responses),Object.keys(responses),route);
    for(const [status,shape] of Object.entries(responses))
      assert.equal(next[route].responses[status].content?.['application/json'].schema.$ref,
        shape?'#/components/schemas/'+shape:undefined,route+' '+status);
    assert.deepEqual((next[route].parameters || []).map(p=>[p.name,p.in,p.required]),
      route.includes('{id}')?[['id','path',true]]:[],route);
  }
}
// Correção de uma movimentação: os sete campos vão juntos e só quantidade e preço aceitam nulo.
function verifyEdit(runtime,op,route){
  assert.equal(runtime.routes[route],'AllowlistedInvestor',route);
  assert.equal(op.requestBody.content['application/json'].schema.$ref,'#/components/schemas/EditTransactionRequest');
  assert.deepEqual(Object.keys(op.responses),['200','400','404','409','422','428','503'],route);
  assert.equal(op.responses[200].content['application/json'].schema.$ref,'#/components/schemas/EditTransactionResponse');
  const {required,properties}=runtime.schemas.EditTransactionRequest;
  const names=['date','type','quantity','unitPrice','totalBrl','feesBrl','notes'];
  assert.deepEqual(Object.keys(properties),names);
  assert.deepEqual(required,names);
  assert.deepEqual(names.filter(n=>[].concat(properties[n].type).includes('null')),['quantity','unitPrice']);
}
function verifyRuntime(runtime,published,ref){
  const old=operations(published.paths), next=operations(runtime.paths);
  const catalog = 'POST /api/v1/portfolio/custom-products';
  const summary = 'GET /api/v1/portfolio/summary', positions = 'GET /api/v1/portfolio/positions';
  const wealth = 'GET /api/v1/portfolio/wealth-daily'; // change patrimonio-diario
  const edit = 'PUT /api/v1/portfolio/transactions/{id}'; // change edicao-de-lancamentos
  assert.deepEqual(Object.keys(next).sort(),[...Object.keys(old),catalog,summary,positions,wealth,edit,...Object.keys(statements),...Object.keys(readings)].sort(),
    'operações publicadas, cadastro E05, leituras E06, extrato de previdência, edição de lançamento e fundamentos');
  verifyReadings(runtime,next);
  verifyStatements(runtime,next);
  verifyEdit(runtime,next[edit],edit);
  for(const [route,shape,status] of [[summary,'PortfolioSummaryView',['200','409','503']],
    [positions,'PortfolioPositionPage',['200','400','409','503']],[wealth,'WealthDailyView',['200','400','409','503']]]){
    assert.equal(runtime.routes[route],'AllowlistedInvestor');
    assert.deepEqual(Object.keys(next[route].responses).sort(),status);
    assert.equal(next[route].responses[200].content['application/json'].schema.$ref,'#/components/schemas/'+shape);
  }
  assert.deepEqual(next[positions].parameters.map(p=>[p.name,p.in,p.required===true]),
    [['revision','query',true],['size','query',false],['after','query',false]]);
  assert.deepEqual(runtime.schemas.PortfolioPositionPage.required,['ownerId','revision','total','items','nextAfter']);
  assert.ok(!Object.hasOwn(runtime.schemas.PortfolioSummaryView.properties,'transactions'));
  assert.equal(runtime.routes[catalog],'AllowlistedInvestor');
  const op=next[catalog];
  assert.deepEqual(op.parameters.map(p=>[p.name,p.in,p.required]),[
    ['Idempotency-Key','header',true],['X-Expected-Revision','header',true]
  ]);
  assert.equal(op.requestBody.content['application/json'].schema.$ref,'#/components/schemas/CreateCustomProduct');
  assert.deepEqual(Object.keys(op.responses).sort(),['200','400','401','403','409','410','503']);
  assert.equal(op.responses['200'].content['application/json'].schema.$ref,'#/components/schemas/CreatedProductReceipt');
  const product=runtime.schemas.CreateCustomProduct;
  assert.deepEqual(Object.keys(product.properties).sort(),
    ['id','code','name','category','institution','curveType','rateValue','taxRegime','notes','iof','maturity','liquidity','payments'].sort());
  assert.deepEqual(product.required,['id','code','name','category','institution','curveType','rateValue']);
  assert.deepEqual(product.properties.iof,{type:['null','boolean']});
  for(const name of ['maturity','liquidity','payments']) assert.deepEqual(product.properties[name],{type:['null','string']},name);
  assert.ok(!Object.hasOwn(runtime.schemas.OperationReceipt.properties,'signature'));
  for(const [key,prior] of Object.entries(old)){
    const candidate=structuredClone(next[key]);
    if(retired.has(key)){
      const expected=structuredClone(prior);
      delete expected.requestBody;
      expected.responses={410:{description:'Gone'}};
      assert.deepEqual(candidate,expected,key);
      assert.equal(runtime.routes[key],'AdminInvestor',key);
      continue;
    }
    if(key==='GET /api/v1/portfolio'){
      assert.equal(runtime.routes[key],'AllowlistedInvestor');
      assert.deepEqual(candidate.parameters,[
        {name:'includeIncomeEvidence',in:'query',schema:{type:'boolean'}},
        {name:'returnsRevision',in:'query',schema:{type:'string'}},
        {name:'useProjection',in:'query',schema:{type:'boolean'}}
      ]);
      const fields=runtime.schemas.PortfolioSnapshot.properties;
      assert.deepEqual(fields.incomeEvidence.oneOf,[{type:'null'},{$ref:'#/components/schemas/IncomeEvidenceResponse'}]);
      assert.deepEqual(fields.incomeEvidenceUnavailable.type,['null','boolean']);
      assert.equal(candidate.responses[200].content['application/json'].schema.$ref,'#/components/schemas/PortfolioSnapshot');
      delete candidate.parameters;
    }
    if(key==='GET /api/v1/intelligence/financials/{ticker}')
      candidate.parameters=candidate.parameters.filter(p=>p.name!=='period');
    if(key==='GET /api/v1/market/news'){
      const added=candidate.parameters.filter(p=>newsFilters.includes(p.name));
      assert.deepEqual(added.map(p=>[p.name,p.in,p.required===true]),newsFilters.map(n=>[n,'query',false]),key);
      candidate.parameters=candidate.parameters.filter(p=>!newsFilters.includes(p.name));
    }
    if(limited.has(key)){
      assert.equal(candidate.responses[429]?.content['application/json'].schema.$ref,'#/components/schemas/InsightRefusal',key);
      delete candidate.responses[429];
    }
    if(expanded.has(key)){
      assert.ok(candidate.responses[200].content['application/json'].schema,key);
      for(const [status,response] of Object.entries(prior.responses)){
        for(const [field,value] of Object.entries(response))
          assert.deepEqual(candidate.responses[status]?.[field],value,key+' '+status);
      }
      candidate.responses=prior.responses;
    }
    assert.deepEqual(candidate,prior,key);
  }
  for(const [key,value] of Object.entries(published.components.schemas)){
    if(key==='DividendReconciliationRequest') assert.ok(!Object.hasOwn(runtime.schemas,key));
    else if(key==='MarketBriefingRequest'){
      // Nota da Travessia: a API lê journey como JSON livre e saneia. Os tipos estão no openapi.yaml.
      const {journey,...rest}=runtime.schemas[key].properties;
      assert.deepEqual(journey,{},key);
      assert.deepEqual({...runtime.schemas[key],properties:rest},value,key);
    }
    else if(evidenced.has(key)){
      const {evidence,...rest}=runtime.schemas[key].properties;
      assert.equal(evidence?.additionalProperties?.format,'int32',key);
      assert.deepEqual({...runtime.schemas[key],properties:rest},value,key);
    }
    else assert.deepEqual(runtime.schemas[key],value,key);
  }
  assert.equal(runtime.routes['POST /api/market/dumps/ingest'],'AdminInvestor');
  if(ref){
    assert.deepEqual(runtime.routes,ref.routes,'rota ou política alterada');
    assert.deepEqual(Object.keys(old).sort(),ref.published);
    assert.equal(published.info.version,ref.version);
    assert.equal(digest([published.paths,published.components.schemas]),ref.publicDigest);
    assert.equal(digest([runtime.paths,runtime.schemas]),ref.runtimeDigest);
  }
}
function capture(file){
  const runtime=json(api+'/tests/CompreiNoTopo.Tests/contracts.runtime.json');
  const published=json(file);
  verifyRuntime(runtime,published);
  assert.deepEqual(runtime,json('tool/contracts/contracts.runtime.json'),'revisar primeiro a captura .NET');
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
  // Keep the reserved logical path visible. A new writer requires explicit review.
  const daily = '/market/shared/dailyCloses';
  assert.equal(physical.includes(daily), dbPhysicalDaily(current()[1]), daily);
  const [app,db]=current();
  const repo=read(api+'/src/CompreiNoTopo.Infrastructure/Persistence/Firestore/FirestorePortfolioCoverage.cs');
  const limits={pageSize:Number(repo.match(/const int PageSize = (\d+);/)?.[1])};
  assert.ok(repo.includes('OrderBy(FieldPath.DocumentId).Limit(PageSize)'));
  assert.ok(repo.includes('ordered.StartAfter(cursor)'));
  assert.ok(repo.includes('Collection("consolidated").Document("revision")'));
  assert.deepStrictEqual(limits,db.apiReadLimits);
  assert.ok(repo.includes('Collection("consolidated").Document("summary")'));
  const csv=fields({publicado:published.components.schemas,runtime:runtime.schemas,app:app.components.schemas,
    firestoreApp:db.collections});
  fs.mkdirSync(path.resolve(root,'build'),{recursive:true});
  if(process.argv[2]==='--candidate') fs.writeFileSync(path.resolve(root,'build/campos.csv'),csv);
  else assert.equal(csv,read(dir+'campos.csv'));
  return {limits,fieldsDigest:digest(csv),routes:runtime.routes,physical:[...new Set(physical)],version:published.info.version,publicDigest:digest([published.paths,published.components.schemas]),runtimeDigest:digest([runtime.paths,runtime.schemas]),
    published:Object.keys(operations(published.paths)).sort(),database:db.firebase.firestoreDatabaseId};
}
function dart(){
  const files={};
  for(const f of fs.readdirSync(path.resolve(root,'lib'),{recursive:true}).sort()){
    if(!f.endsWith('.dart')) continue;
    const refs=[...read('lib/'+f).matchAll(/['"](\/api\/[^'"?\s]+)/g)]
      .map(m=>m[1].replace(/\$\{[^}]+\}|\$\w+/g,'{}'));
    if(refs.length) files[f.replaceAll('\\','/')]=[...new Set(refs)].sort();
  }
  // O widget da tela inicial lê a API com o app fechado, sem o Dart.
  const kotlin='android/app/src/main/kotlin/';
  for(const f of fs.readdirSync(path.resolve(root,kotlin),{recursive:true}).sort()){
    if(!f.endsWith('.kt')) continue;
    const refs=[...read(kotlin+f).matchAll(/"\$\w+(\/api\/[^"?\s]+)"/g)].map(m=>m[1]);
    if(refs.length) files[kotlin+f.replaceAll('\\','/')]=[...new Set(refs)].sort();
  }
  return files;
}
function callers(refs,key){
  const p=key.split(' ')[1].replace(/\{[^}]+\}/g,'{}');
  return Object.keys(refs).filter(f=>refs[f].includes(p)).sort().join('|');
}
function actor(key,policy){
  if(policy==='AllowlistedInvestor') return 'investidor autorizado';
  if(policy==='AdminInvestor') return 'administrador';
  if(/^POST \/api\/v1\/admin\/(market\/sync-(official|fundamentals|investor-flow)|alerts\/evaluate)$/.test(key))
    {
      assert.equal(policy,'MarketJob');
      return 'MarketJob OIDC por workflow';
    }
  if(key.endsWith('/health')) return 'saúde pública';
  if(key.includes('/oauth/') || key.includes('/.well-known/')) return 'protocolo OAuth';
  if(!policy) return 'somente especificação';
  throw Error('Operação sem ator classificado: '+key);
}
function inventory(ref,spec,clients){
  const ops=operations(spec.paths);
  return [...new Set([...Object.keys(ref.routes),...Object.keys(ops)])].sort().map(key=>{
    const v1=target(key), policy=ref.routes[key];
    if(key!==v1) {
      assert.ok(ref.routes[v1],v1);
      assert.equal(policy,ref.routes[v1],key);
    }
    if(ops[key]?.['x-policy']) assert.equal(ops[key]['x-policy'],policy,key);
    const flutter=callers(clients,key);
    if(retired.has(v1)){
      assert.equal(policy,'AdminInvestor',key);
      assert.equal(flutter,'',key+' ainda tem consumidor Flutter');
      assert.equal(ops[key]?.deprecated,true,key);
      assert.ok(ops[key]?.responses['410'] && !ops[key].responses['200'] && !ops[key].requestBody,key);
    }
    const status=[['GET /api/v1/portfolio/positions','GET /api/v1/portfolio/summary'].includes(v1)?'leitura E06':'',v1==='POST /api/v1/portfolio/custom-products'?'cadastro E05':'',retired.has(v1)?'desativada E03 (410)':'',key!==v1?'alias':'',!ops[key]?(Object.keys(ops).some(o=>target(o)===key)?'via alias':'lacuna YAML app'):'',!policy?'ausente .NET':'',
      !flutter?'sem literal cliente':''].filter(Boolean).join('|') || 'direta';
    return [key,v1,policy,ref.published.includes(key)?ref.version:'',!!ops[key],flutter,status,actor(v1,policy)];
  });
}
function dbPhysicalDaily(db){
  assert.equal(db.collections.dailyCloses.path,'/market/shared/dailyCloses/{symbol}');
  return db.collections.dailyCloses.physicalPath!==null;
}
function storage(ref,db){
  assert.equal(ref.physical.includes('/market/shared/dailyCloses'),dbPhysicalDaily(db));
  assert.equal(db.firebase.firestoreDatabaseId,ref.database);
  assert.ok(read('lib/core/config/env_config.dart').includes(ref.database));
  const receipts='/market/shared/corporateEvents/{ticker}/confirmations';
  assert.equal(db.collections.dividendconfirmations.path,receipts+'/{key}');
  assert.equal(db.collections.dividendconfirmations.historicalOnly,true);
  assert.ok(!ref.physical.includes(receipts),'Escritor ou leitor de confirmações reintroduzido');
  for(const c of Object.values(db.collections)){
    if(c===db.collections.dividendconfirmations) continue;
    if(c.path.startsWith('/market/') && c.physicalPath!==null)
      assert.ok(ref.physical.includes(c.path.split('/').slice(0,-1).join('/')),c.path);
  }
  assert.deepStrictEqual(db.apiReadLimits,ref.limits);
  assert.equal(db.collections.consolidatedSummary.path,'/users/{userId}/consolidated/summary');
  for(const k of ['classTargets','cerradoNotes']){
    assert.ok(db.collections.users.fields[k]);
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
  const csv=[['operação','destino','política .NET','OpenAPI público','YAML app','Dart','classificação','ator'],...rows]
    .map(r=>r.map(v=>'"'+String(v??'').replaceAll('"','""')+'"').join(',')).join('\n')+'\n';
  const lock={ref,clients,app:signatures(spec),collections:storage(ref,db),store:digest(db),exceptions:digest(ledger)};
  return [lock,csv];
}
module.exports={verifyRuntime,render,digest,inventory,storage,current,dart,exceptions,signatures,operations};
if(require.main===module){
  const [, ,mode,file]=process.argv;
  const lock='tool/contracts/reference.json';
  const ref=file && mode!=='--api'?capture(file):json(lock).ref;
  const runtime=json('tool/contracts/contracts.runtime.json');
  verifyRuntime(runtime,json('tool/contracts/published.json'),ref);
  if(mode==='--api'){
    assert.deepEqual(json(file || api+'/tests/CompreiNoTopo.Tests/contracts.runtime.json'),runtime,
      'captura .NET diferente da revisão consumida pelo Flutter');
  }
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
  console.log(Object.keys(ref.routes).length+' rotas .NET, '+ref.published.length+' operações públicas');
}
