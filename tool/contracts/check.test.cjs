const test=require('node:test');
const assert=require('node:assert/strict');
const {inventory,storage,current,dart,exceptions,signatures}=require('./check.cjs');
const {ref,app,collections}=require('./reference.json');
const clients=dart();

test('remoção e restauração da cópia anterior mantêm clientes, método, versão e política',()=>{
  const [spec]=current();
  const original=inventory(ref,spec,clients);
  const old=structuredClone(spec);
  for(const p of ['/api/v1/portfolio/reconcile','/api/v1/portfolio/assets/{ticker}/valuation','/api/v1/admin/market/catalog/{ticker}'])
    delete old.paths[p];
  const rows=inventory(ref,old,clients);
  assert.equal(rows.length,original.length);
  for(const k of ['POST /api/v1/portfolio/reconcile','PUT /api/v1/portfolio/assets/{ticker}/valuation']){
    const matches=rows.filter(r=>r[0]===k);
    assert.equal(matches.length,1);
    const row=matches[0];
    assert.deepEqual(row.slice(2,5),['AllowlistedInvestor','3.0.0',false]);
    assert.match(row[5],/portfolio_api_datasource/);
    assert.match(row[6],/lacuna/);
  }
  for(const p of Object.keys(spec.paths)) old.paths[p]??=spec.paths[p];
  assert.deepEqual(inventory(ref,old,clients),original);
  assert.deepEqual(signatures(old),app);
});
test('alias conserva autorização e aponta para a rota de inteligência',()=>{
  const [spec]=current(),other=structuredClone(ref);
  const key='GET /api/market/macro';
  assert.equal(inventory(ref,spec,clients).find(r=>r[0]===key)[1],'GET /api/v1/intelligence/macro');
  other.routes[key]='no-policy';
  assert.throws(()=>inventory(other,spec,clients),/macro/);
});
test('rejeita caminho lógico e detecta troca de unidade',()=>{
  const [,db]=current();
  const c=db.collections.marketSnapshots,physical=c.path;
  c.path=c.logicalPath;
  assert.throws(()=>storage(ref,db),/market\/snapshots/);
  c.path=physical;
  assert.deepEqual(storage(ref,db),collections);
  db.collections.consolidatedSummary.fields.totalBalanceBrl.unit='centavos';
  assert.notDeepEqual(storage(ref,db),collections);
});
test('método, obrigatoriedade, nulabilidade, enum e segurança alteram as assinaturas',()=>{
  for(const mutate of [
    s=>{s.paths['/api/v1/portfolio'].patch=s.paths['/api/v1/portfolio'].get;},
    s=>{s.components.schemas.UpdateAssetValuationRequest.required=['name'];},
    s=>{s.components.schemas.UpdateAssetValuationRequest.properties.name.type='string';},
    s=>{s.components.schemas.UpdateAssetValuationRequest.properties.yieldCurve.properties.curveType.enum.push('legacy');},
    s=>{s.security=[];}
  ]){
    const [spec]=current();
    mutate(spec);
    assert.notDeepEqual(signatures(spec),app);
  }
});
test('prazo vencido exige revisão',()=>{
  assert.throws(()=>exceptions(require('./exceptions.json'),'2027-04-01'),/vencida/);
});

test('captura real protege resposta, autoridade e endpoints fiscais',()=>{
  const {verifyRuntime}=require('./check.cjs');
  const runtime=require('./contracts.runtime.json'), published=require('./published.json');
  verifyRuntime(runtime,published,ref);
  for(const mutate of [
    x=>{delete x.paths['/api/v1/portfolio/tax-report/inputs'];},
    x=>{x.paths['/api/v1/portfolio'].get.parameters[0].required=true;},
    x=>{delete x.schemas.PortfolioSnapshot.properties.incomeEvidence;},
    x=>{x.routes['GET /api/v1/portfolio/summary']='no-policy';},
    x=>{x.paths['/api/v1/portfolio/positions'].get.parameters[0].required=false;},
    x=>{delete x.schemas.RiskMetric.properties.estimate;},
    x=>{x.routes['GET /api/v1/portfolio/benchmarks']='no-policy';},
    x=>{delete x.paths['/api/v1/portfolio/income-evidence'].get.responses[200].content;},
    x=>{x.routes['GET /api/v1/market/options/{ticker}']='AdminInvestor';},
    x=>{x.routes['POST /api/v1/admin/alerts/evaluate']='AllowlistedInvestor';},
    x=>{delete x.paths['/api/v1/market/ownership/{ticker}'].get.responses[404].content;},
    x=>{x.paths['/api/v1/market/news'].get.parameters.find(p=>p.name==='eventTypes').required=true;},
    x=>{delete x.schemas.ManagementMonth.properties.evidence;},
    x=>{x.routes['GET /api/v1/portfolio/widget']='no-policy';},
    x=>{delete x.paths['/api/v1/portfolio/widget'].get.responses[304];},
    x=>{delete x.paths['/api/v1/portfolio/widget'].get.responses[200].content;},
    x=>{x.routes['POST /api/v1/ai/letters']='no-policy';},
    x=>{delete x.paths['/api/v1/ai/explanations'].post.responses[409];},
    x=>{delete x.paths['/api/v1/ai/market-briefing'].post.responses[429].content;}
  ]){
    const candidate=structuredClone(runtime);
    mutate(candidate);
    assert.throws(()=>verifyRuntime(candidate,published,ref));
  }
});
test('sincronização não vira operação do investidor e alias preserva política',()=>{
  const [spec]=current();
  const rows=inventory(ref,spec,clients);
  const sync=rows.find(r=>r[0]==='POST /api/v1/admin/market/sync-fundamentals');
  assert.match(sync[7],/MarketJob OIDC/);
  assert.equal(sync[5],'');
  assert.equal(rows.find(r=>r[0]==='GET /api/market/fundamentals/{ticker}')[1],
    'GET /api/v1/market/fundamentals/{ticker}');
});

test('a captura ativa é autônoma e exige o banco nomeado do Flutter',()=>{
  for (const retired of ['server','web','webFields']) assert.ok(!(retired in ref));
  const [,db]=current();
  db.firebase.firestoreDatabaseId='(default)';
  assert.throws(()=>storage(ref,db));
});

test('E03 mantém autorização, 410 e ausência de consumidor nas cinco operações retiradas',()=>{
  const [spec]=current();
  const rows=inventory(ref,spec,clients).filter(row=>row[6].includes('desativada E03'));
  assert.equal(rows.length,5);
  for(const [key,,policy,,,client] of rows){
    assert.equal(policy,'AdminInvestor');
    assert.equal(client,'');
    const path=key.slice(5);
    assert.throws(()=>inventory(ref,spec,{...clients,'legacy.dart':[path.replace('{ticker}','{}')]}));
    const candidate=structuredClone(spec);
    candidate.paths[path].post.responses['200']={description:'ok'};
    assert.throws(()=>inventory(ref,candidate,clients));
  }
});

test('recibos preservados sem consumidor e leituras de diagnóstico protegidas',()=>{
  const [spec,db]=current();
  const rows=inventory(ref,spec,clients);
  for(const name of ['GET /api/market/dumps/status','GET /api/v1/intelligence/dumps/status',
    'GET /api/v1/admin/market/dividends/{ticker}/sources','GET /api/v1/admin/system/status']){
    const row=rows.find(r=>r[0]===name);
    assert.equal(row[2],name.includes('/admin/')?'AdminInvestor':'AllowlistedInvestor');
    assert.ok(row[4]);
    if(!name.endsWith('/system/status')) assert.equal(row[5],'');
  }
  assert.throws(()=>storage({...ref,physical:[...ref.physical,'/market/shared/corporateEvents/{ticker}/confirmations']},db));
});

test('E05 exige titular, intenção e revisão e recusa campos de autoridade vindos do app',()=>{
  const {verifyRuntime}=require('./check.cjs');
  const runtime=require('./contracts.runtime.json'), published=require('./published.json');
  const path='/api/v1/portfolio/custom-products';
  const [spec,store]=current();
  assert.ok(spec.paths[path].post.parameters.every(p=>p.required));
  assert.equal(spec.components.schemas.CreateCustomProduct.additionalProperties,false);
  for(const mutate of [
    x=>{delete x.paths[path];}, x=>{x.routes['POST '+path]='no-policy';},
    x=>{x.paths[path].post.parameters[0].required=false;},
    x=>{x.schemas.CreateCustomProduct.properties.ownerId={type:'string'};},
    x=>{x.schemas.OperationReceipt.properties.signature={type:'string'};}
  ]){
    const changed=structuredClone(runtime);
    mutate(changed);
    assert.throws(()=>verifyRuntime(changed,published));
  }
  for(const name of ['assets','customProducts','transactions','corporateEventOverrides'])
    assert.equal(store.collections[name].sdkAccess,'denied');
});

test('boletim recebe journey e devolve journeyNote, os dois opcionais',()=>{
  const {verifyRuntime}=require('./check.cjs');
  const runtime=require('./contracts.runtime.json'), published=require('./published.json');
  const [spec]=current();
  const op=spec.paths['/api/ai/market-briefing'].post;
  const body=op.requestBody.content['application/json'].schema, journey=body.properties.journey;
  assert.ok(!(body.required || []).includes('journey'));
  assert.deepEqual(Object.keys(journey.properties).sort(),
    ['crossing','nextStepPct','overcome','pins','playful','streakMonths']);
  assert.equal(journey.properties.pins.maxItems,8);
  assert.deepEqual(journey.properties.pins.items.required,['kind','date']);
  // Nenhum campo leva valor em reais, quantidade nem nome de degrau.
  assert.deepEqual(Object.keys(journey.properties.pins.items.properties).sort(),['count','date','kind','pct','ticker']);
  const answer=spec.components.schemas.AiMarketBriefing;
  assert.equal(answer.properties.journeyNote.type,'string');
  assert.equal(answer.properties.journeyNote.maxLength,280);
  assert.ok(!answer.required.includes('journeyNote'));
  for(const mutate of [
    x=>{delete x.schemas.MarketBriefingRequest.properties.journey;},
    x=>{x.schemas.MarketBriefingRequest.required=['journey'];},
    x=>{x.schemas.MarketBriefingRequest.properties.saldo={type:'number'};},
    x=>{delete x.schemas.MarketBriefingRequest.properties.headlines;}
  ]){
    const changed=structuredClone(runtime);
    mutate(changed);
    assert.throws(()=>verifyRuntime(changed,published));
  }
});

test('extrato de previdência e produto por contrato: delta da API aprovado campo a campo, com contrato e consumidor',()=>{
  const {verifyRuntime}=require('./check.cjs');
  const runtime=require('./contracts.runtime.json'), published=require('./published.json');
  const [spec]=current();
  const path='/api/v1/portfolio/statements/';
  const rows=inventory(ref,spec,clients).filter(r=>r[0].startsWith('POST '+path));
  assert.equal(rows.length,3);
  for(const row of rows){
    assert.equal(row[2],'AllowlistedInvestor');
    assert.equal(row[4],true);
    assert.equal(row[5],'features/portfolio/data/datasources/plan_statement_api.dart');
    assert.equal(row[6],'direta');
  }
  for(const mutate of [
    x=>{x.routes['POST '+path+'import']='no-policy';},
    x=>{delete x.paths[path+'import'].post.responses['428'];},
    x=>{delete x.paths[path+'preview'];},
    x=>{x.paths[path+'migrations/{id}/revert'].post.parameters[0].required=false;},
    x=>{x.paths[path+'extra']=x.paths[path+'preview'];},
    x=>{x.schemas.CreateCustomProduct.required=[...(x.schemas.CreateCustomProduct.required || []),'iof'];},
    x=>{x.schemas.CreateCustomProduct.properties.maturity={type:'string'};}
  ]){
    const changed=structuredClone(runtime);
    mutate(changed);
    assert.throws(()=>verifyRuntime(changed,published));
  }
});

test('BRAPI: consumo, trocas de código e leituras de fundamentos seguem a captura campo a campo',()=>{
  const {verifyRuntime,operations}=require('./check.cjs');
  const runtime=require('./contracts.runtime.json'), published=require('./published.json');
  const [spec]=current();
  const names=['SystemStatusResponse','SharedMarketSnapshot','DumpStatusSummary','DumpDatasetMeta','BrapiUsage','TickerRenameNotice','TickerRename',
    'CvmFinancialsPayload','CvmRatios','CvmIncomeRow','CvmBalanceRow','CvmCashFlowRow','CvmDocumentItem','ReadingUnavailable',
    'FiiReading','FiiIndicators','FiiMonth','FiiVacancy','FiiVacancyPoint','FiiProperty','FiiAllocations','FiiAllocation',
    'ScreenerReading','ScreenerItem','ScreenerRefusal','ExposureReading','ExposureCompany','ExposureSlice','ExposureFund',
    'FundamentalsComparison','IndicatorComparison','IssuerOrigins','ClosesComparison','ComparedCloses','CloseDifference','SourceNotice'];
  // A captura aceita número também como texto. O contrato do app fica só com o número.
  const shape=s=>{
    if(s.$ref) return s.$ref;
    if(s.oneOf) return s.oneOf.map(shape).sort();
    const types=[].concat(s.type || []), numeric=types.some(t=>t==='integer' || t==='number');
    return [types.filter(t=>!(numeric && t==='string')).sort(),s.items && shape(s.items),
      s.additionalProperties && shape(s.additionalProperties)];
  };
  for(const name of names){
    const app=spec.components.schemas[name], api=runtime.schemas[name];
    assert.deepEqual(app.required,api.required,name);
    assert.deepEqual(Object.keys(app.properties),Object.keys(api.properties),name);
    for(const key of Object.keys(api.properties)) assert.deepEqual(shape(app.properties[key]),shape(api.properties[key]),name+'.'+key);
  }
  for(const [name,key] of [['OfficialIndicators','checks'],['PortfolioSnapshot','sourceNotices']])
    assert.deepEqual(shape(spec.components.schemas[name].properties[key]),shape(runtime.schemas[name].properties[key]),name+'.'+key);
  const ops=operations(spec.paths);
  for(const [route,policy] of [['GET /api/v1/market/financials/{ticker}','AllowlistedInvestor'],['GET /api/v1/market/fii/{ticker}','AllowlistedInvestor'],
    ['GET /api/v1/market/screener','AllowlistedInvestor'],['GET /api/v1/portfolio/exposure','AllowlistedInvestor'],
    ['GET /api/v1/admin/market/fundamentals/compare','AdminInvestor'],['GET /api/v1/admin/market/closes/compare','AdminInvestor']]){
    assert.equal(ops[route]['x-policy'],policy);
    assert.equal(ops[route].responses['404'].$ref,'#/components/responses/ReadingUnavailable',route);
  }
  for(const mutate of [
    x=>{x.routes['GET /api/v1/portfolio/exposure']='no-policy';},
    x=>{x.routes['GET /api/v1/admin/market/fundamentals/compare']='AllowlistedInvestor';},
    x=>{x.routes['GET /api/v1/admin/market/closes/compare']='AllowlistedInvestor';},
    x=>{delete x.paths['/api/v1/market/fii/{ticker}'].get.responses['404'];},
    x=>{x.paths['/api/v1/market/screener'].get.parameters.pop();},
    x=>{x.paths['/api/v1/intelligence/financials/{ticker}'].get.parameters.pop();},
    x=>{delete x.paths['/api/v1/admin/system/status'].get.responses['200'].content;}
  ]){
    const changed=structuredClone(runtime);
    mutate(changed);
    assert.throws(()=>verifyRuntime(changed,published));
  }
});

test('configuração: as oito rotas seguem a captura campo a campo e o banco fica fechado ao app',()=>{
  const {verifyRuntime,operations}=require('./check.cjs');
  const runtime=require('./contracts.runtime.json'), published=require('./published.json');
  const [spec,store]=current();
  const names=['ClientSettingsResponse','MarketSessionsView','MarketSession','AdminSettingsResponse','SettingItem','SaveSettingsRequest',
    'SettingsConflictResponse','SettingsRefusedResponse','SettingError','SettingsHistoryResponse','SettingsRevisionItem','SettingChangeItem',
    'BrapiUsageResponse','BrapiUsageDay','BrapiUsageByUse','AiUsageResponse','AiUsageDay','AiUsageEntry','AccessListsResponse','AccessEntry','SaveAccessRequest'];
  const shape=s=>{
    if(s.$ref) return s.$ref;
    if(s.oneOf) return s.oneOf.map(shape).sort();
    const types=[].concat(s.type || []), numeric=types.some(t=>t==='integer' || t==='number');
    return [types.filter(t=>!(numeric && t==='string')).sort(),s.items && shape(s.items)];
  };
  for(const name of names){
    const app=spec.components.schemas[name], api=runtime.schemas[name];
    assert.deepEqual(app.required,api.required,name);
    assert.deepEqual(Object.keys(app.properties),Object.keys(api.properties),name);
    for(const key of Object.keys(api.properties)) assert.deepEqual(shape(app.properties[key]),shape(api.properties[key]),name+'.'+key);
  }
  const ops=operations(spec.paths), routes=Object.keys(ops).filter(k=>/ \/api\/v1\/(config|admin\/(config|usage|access))/.test(k));
  assert.equal(routes.length,8);
  for(const route of routes){
    assert.equal(ops[route]['x-policy'],route.includes('/admin/')?'AdminInvestor':'AllowlistedInvestor',route);
    for(const status of Object.keys(operations(runtime.paths)[route].responses)) assert.ok(ops[route].responses[status],route+' '+status);
  }
  for(const name of ['systemConfig','systemConfigRevisions','systemAccess']) assert.equal(store.collections[name].sdkAccess,'denied');
  for(const mutate of [
    x=>{x.routes['GET /api/v1/admin/config']='AllowlistedInvestor';},
    x=>{x.routes['PUT /api/v1/admin/access']='no-policy';},
    x=>{delete x.paths['/api/v1/admin/config'].put.responses['409'].content;},
    x=>{delete x.paths['/api/v1/admin/config'].put.responses['422'];},
    x=>{delete x.paths['/api/v1/config'].get.responses['304'];},
    x=>{x.paths['/api/v1/admin/usage/brapi'].get.parameters[0].required=true;}
  ]){
    const changed=structuredClone(runtime);
    mutate(changed);
    assert.throws(()=>verifyRuntime(changed,published));
  }
});

test('carta e explicação não têm campo para valor em reais nem quantidade',()=>{
  const [spec]=current(), schemas=spec.components.schemas;
  const finding=schemas.LetterFinding.properties;
  assert.deepEqual(Object.keys(finding).sort(),['id','kind','metrics','otherSubject','subject']);
  assert.equal(finding.metrics.additionalProperties,false);
  assert.deepEqual(Object.keys(finding.metrics.properties).sort(),
    ['correlation','days','gapPp','limit','months','pct','targetPct']);
  assert.deepEqual(Object.keys(schemas.WriteLetterRequest.properties).sort(),['findings','journey','playful']);
  assert.deepEqual(Object.keys(schemas.ExplainRequest.properties).sort(),['facts','question','revision']);
});
