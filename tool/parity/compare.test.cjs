const test=require('node:test');
const assert=require('node:assert/strict');
const {compare,summary}=require('./compare.cjs');

const response={
  portfolio:{assets:[
    {ticker:'abcd11',assetClass:'FIIs'},{ticker:'EFGH3',assetClass:'Ações BR'},
    {ticker:'USAA',assetClass:'Stocks EUA'},{ticker:'RDB-X',assetClass:'Renda Fixa'},{ticker:'COIN',assetClass:'Cripto'}]},
  returns:{managementScope:{scope:'portfolio_ex_rdb',managementOnly:true,
    months:[{month:'2025-01',linkedPct:5,linkedQuality:'verified'},{month:'2025-02',linkedPct:12,linkedQuality:'estimated'},
      {month:'2025-03',linkedPct:null,linkedQuality:'unavailable'}],
    instruments:[
      {key:'ABCD11',linkedPct:10,linkedQuality:'estimated',estimates:{ex_date_income:2,known_payments_only:1},blocker:null},
      {key:'EFGH3',linkedPct:20,linkedQuality:'verified',estimates:{},blocker:null},
      {key:'USAA',linkedPct:40,linkedQuality:'estimated',estimates:{ptax:1},blocker:null},
      {key:'RDB-X',linkedPct:null,linkedQuality:'unavailable',estimates:{},blocker:'missing_close'},
      {key:'COIN',linkedPct:30,linkedQuality:'verified',estimates:{},blocker:null}],
    classes:[{key:'FIIs',linkedPct:9,linkedQuality:'partial',estimates:{},blocker:'missing_close'},
      {key:'Stocks EUA',linkedPct:40,linkedQuality:'estimated',estimates:{},blocker:null}]}}};
const reference={portfolio:10,classes:{FIIs:15,'Stocks EUA':20,Tesouro:3},
  assets:{ABCD11:13.99,efgh3:26,USAA:10,'RDB-X':8,COIN:31,ZZZZ3:1}};

test('compara por grupo, com a tolerância de cada um',()=>{
  const rows=compare(response,reference);
  const by=Object.fromEntries(rows.map(r=>[`${r.scope}:${r.key}`,r]));
  // The last month with a rate stands for the portfolio.
  assert.deepEqual([by['carteira:portfolio_ex_rdb'].ours,by['carteira:portfolio_ex_rdb'].diff,by['carteira:portfolio_ex_rdb'].status],[12,2,'dentro']);
  const daily=compare({...response,primaryManagement:{linkedPct:14.5,quality:'estimated',scope:'portfolio_including_rdb'}},reference);
  assert.deepEqual([daily[0].key,daily[0].ours,daily[0].status],['portfolio_including_rdb',14.5,'fora']);
  assert.deepEqual([by['ativo:ABCD11'].diff,by['ativo:ABCD11'].tolerance,by['ativo:ABCD11'].status],[-3.99,4,'dentro']);
  assert.deepEqual(by['ativo:ABCD11'].estimates,['ex_date_income','known_payments_only']);
  assert.deepEqual([by['ativo:EFGH3'].diff,by['ativo:EFGH3'].status],[-6,'fora']);
  assert.equal(by['ativo:USAA'].status,'moeda diferente');
  assert.deepEqual([by['ativo:RDB-X'].status,by['ativo:RDB-X'].blocker],['sem taxa','missing_close']);
  assert.deepEqual([by['ativo:COIN'].status,by['ativo:COIN'].diff],['sem tolerância',-1]);
  assert.equal(by['ativo:ZZZZ3'].status,'ausente na API');
  assert.deepEqual([by['classe:FIIs'].diff,by['classe:FIIs'].status,by['classe:FIIs'].quality],[-6,'fora','partial']);
  assert.equal(by['classe:Stocks EUA'].status,'moeda diferente');
  assert.equal(by['classe:Tesouro'].status,'ausente na API');
});

test('o resumo conta por grupo e não carrega ticker nem valor',()=>{
  const text=JSON.stringify(summary(compare(response,reference)));
  assert.deepEqual(summary(compare(response,reference)).FIIs,{dentro:1});
  assert.deepEqual(summary(compare(response,reference)).Classe,{fora:1,'moeda diferente':1,'ausente na API':1});
  for(const leak of ['ABCD11','EFGH3','13.99','26']) assert.equal(text.includes(leak),false);
});

test('ativo sem referência é listado e arquivo sem o bloco gerencial é recusado',()=>{
  assert.equal(compare(response,{}).filter(r=>r.status!=='sem referência').length,0);
  assert.throws(()=>compare({returns:{}},reference),/managementScope/);
});
