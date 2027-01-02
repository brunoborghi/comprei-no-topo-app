// API fictícia + arquivos do build. Uso: node tool/ux_sim/server.cjs [porta] [pasta]
// Cenários: GET /__cenario?nome=completo|parcial|vazio|erro|lento
const http = require('http'), fs = require('fs'), path = require('path');
const port = +process.argv[2] || 7391, root = path.resolve(process.argv[3] || 'build/ux-sim');
let scenario = 'completo';
const U = 'sim-user', now = new Date(), iso = now.toISOString(), today = iso.slice(0, 10), REV = 'SIM1';
const month = (k) => { const d = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth() - k, 1)); return d.toISOString().slice(0, 7); };
let seed = 7; const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
const round = (v, n = 2) => +v.toFixed(n);
// ticker, nome, classe, setor, moeda, qtd, pm, preço, var dia, dy, sem preço?
const A = [
  ['ITSA4','Itaúsa','Ações BR','Financeiro','BRL',1200,9.12,11.48,0.88,7.1],
  ['WEGE3','WEG','Ações BR','Bens Industriais','BRL',300,38.4,52.31,-1.24,1.5],
  ['PETR4','Petrobras PN','Ações BR','Petróleo e Gás','BRL',400,36.9,31.77,-2.05,12.4],
  ['BBAS3','Banco do Brasil','Ações BR','Financeiro','BRL',500,27.8,22.1,0.32,8.2],
  ['HGLG11','CSHG Logística','FIIs','Logística','BRL',85,161.2,158.9,0.11,8.9],
  ['MXRF11','Maxi Renda','FIIs','Papel','BRL',1500,10.35,9.62,-0.1,12.1],
  ['KNRI11','Kinea Renda Imobiliária','FIIs','Híbrido','BRL',60,139.5,147.2,0.44,8.1],
  ['IVVB11','iShares S&P 500','ETFs','Índice EUA','BRL',40,288,402.5,0.61,0],
  ['AAPL34','Apple BDR','BDRs','Tecnologia','BRL',90,52.1,71.4,1.02,0.4],
  ['VOO','Vanguard S&P 500','Stocks EUA','Índice EUA','USD',6,410,628.2,0.57,1.2],
  ['BTC','Bitcoin','Cripto','Cripto','BRL',0.035,310000,498000,-3.4,0],
  ['TESOURO IPCA+ 2035','Tesouro IPCA+ 2035','Tesouro','Título público','BRL',4.2,2180,2465,0.05,0],
  ['CDB BANCO EXEMPLO 110% CDI','CDB Banco Exemplo 110% CDI','Renda Fixa','CDB','BRL',1,20000,23480,0.04,0],
];
const fxNow = 5.42;
const KIND = {'Ações BR':'equities_br','FIIs':'fii','ETFs':'etf','BDRs':'equities_intl','Stocks EUA':'equities_intl','Cripto':'crypto'};
const prof = { profileKind:'equities_br',hasUnitPrice:true,hasQuantity:true,hasAvgPrice:true,hasDailyChange:true,hasGrossAndNetYield:false,hasScore:true,hasValuation:true,hasMultiples:true,hasDividends:true,hasAiAnalysis:true,hasLiveChart:true,tabs:['valuation','multiples','dividends_statement'] };
const fixed = (c) => c === 'Tesouro' || c === 'Renda Fixa';
function assets() {
  if (scenario === 'vazio') return [];
  return A.map(([t,name,cls,sector,cur,q,pm,p,chg,dy]) => {
    const fx = cur === 'USD' ? fxNow : 1, gap = scenario === 'parcial' && (t === 'BBAS3' || t.startsWith('CDB'));
    const inv = round(q*pm*fx), bal = gap ? 0 : round(q*p*fx), prof$ = round(bal-inv), pct = round((bal/inv-1)*100);
    return { id:t.replace(/[^A-Z0-9]/g,'_'),ownerId:U,ticker:t,name,assetClass:cls,sector,currency:cur,quantity:q,avgPrice:pm,currentPrice:gap?0:p,fxRate:fx,balanceBrl:bal,investedBrl:inv,targetPct:null,customProductId:null,
      yieldCurve:cls==='Renda Fixa'?{curveType:'pct_cdi',rateValue:110}:null,updatedAt:iso,manualBalanceBrl:null,
      displayProfile:fixed(cls)?{...prof,profileKind:cls==='Tesouro'?'treasury':'fixed_income',hasUnitPrice:false,hasDailyChange:false,hasValuation:false,hasMultiples:false,hasDividends:false,hasLiveChart:false,hasScore:false,hasGrossAndNetYield:true,tabs:['overview']}:{...prof,profileKind:KIND[cls]},
      dailyChangePct:gap?null:chg,investedNative:q*pm,balanceNative:gap?null:q*p,grossProfitBrl:gap?null:prof$,grossProfitPct:gap?null:pct,estimatedIrRatePct:fixed(cls)?17.5:null,estimatedIrBrl:fixed(cls)&&!gap?round(prof$*.175):null,
      netBalanceBrl:fixed(cls)&&!gap?round(bal-prof$*.175):null,netProfitBrl:fixed(cls)&&!gap?round(prof$*.825):null,netProfitPct:fixed(cls)&&!gap?round(pct*.825):null,variationPct:gap?null:pct,profitabilityPct:gap?null:round(pct+dy*1.6),
      totalDividendsBrl:round(bal*dy/100*1.6),profitabilityMethod:gap?'unavailable':'price_plus_income',
      pricing:{method:fixed(cls)?'curve':'last_quote',asOf:gap?'unknown':today,valueBrl:gap?null:bal,costBrl:inv,reason:gap?(cls==='Renda Fixa'?'missing_curve':'missing_price'):null,version:1,maturity:cls==='Tesouro'?'2035-05-15':cls==='Renda Fixa'?'2027-08-10':null,history:[],currency:cur,model:'pricing.v1',estimatedAfter:null},
      fixedIncome:null,sparkline:Array.from({length:20},(_,i)=>round(p*(.95+.05*i/19+rnd()*.02))) };
  });
}
function txs() {
  if (scenario === 'vazio') return [];
  const out = []; let n = 0;
  const add = (date,group,type,t,cls,q,u,total,extra={}) => out.push({id:'tx_'+(++n),ownerId:U,date,group,type,ticker:t,assetClass:cls,quantity:q,unitPrice:u,totalBrl:round(total),feesBrl:0,status:'Confirmado',notes:'',customProductId:null,yieldCurve:null,createdAt:iso,updatedAt:iso,currency:'BRL',externalId:null,eventFactor:null,...extra});
  A.forEach(([t,,cls,,cur,q,pm,,,dy],i) => {
    const fx = cur==='USD'?fxNow:1;
    add(month(22-i%6)+'-08','Negociação','Compra',t,cls,q/2,pm*.96,q/2*pm*.96*fx,{currency:cur});
    add(month(9-i%5)+'-17','Negociação','Compra',t,cls,q/2,pm*1.04,q/2*pm*1.04*fx,{currency:cur});
    if (dy > 1) for (let k = 1; k <= 12; k += cls==='FIIs'?1:3) add(month(k)+'-14','Renda',cls==='FIIs'?'Rendimento':k%2?'JCP':'Dividendo',t,cls,q,null,q*pm*fx*dy/100/(cls==='FIIs'?12:4));
  });
  add(month(2)+'-20','Negociação','Venda','WEGE3','Ações BR',40,51.2,2048);
  return out;
}
const DIV = () => {
  const entries = txs().filter(t=>t.group==='Renda').map(t=>({id:'d'+t.id,date:t.date,exDate:t.date.slice(0,8)+'02',ticker:t.ticker,assetClass:t.assetClass,type:t.type,quantity:t.quantity,unitAmountNative:round(t.totalBrl/t.quantity,4),currency:'BRL',fxRate:1,netTotalBrl:t.totalBrl,source:'market',label:t.type,status:'Pago'}));
  if (scenario !== 'vazio') { const d = new Date(now); d.setDate(d.getDate()+12); const f = d.toISOString().slice(0,10);
    entries.push({id:'f1',date:f,exDate:today,ticker:'HGLG11',assetClass:'FIIs',type:'Rendimento',quantity:85,unitAmountNative:1.1,currency:'BRL',fxRate:1,netTotalBrl:93.5,source:'market',label:'Rendimento',status:'Previsto'}); }
  const paid = entries.filter(e=>e.status==='Pago'), sum = (l)=>round(l.reduce((s,e)=>s+e.netTotalBrl,0)), total = sum(paid);
  return { totalAllTimeBrl:total,total12mBrl:total,monthlyAverage12mBrl:round(total/12),yoyGrowthPct:14.2,projectedAnnualBrl:scenario==='vazio'?0:93.5,
    monthlySeries:scenario==='vazio'?[]:Array.from({length:12},(_,i)=>month(11-i)).map(m=>{const l=paid.filter(e=>e.date.startsWith(m));const by={};l.forEach(e=>by[e.assetClass]=round((by[e.assetClass]||0)+e.netTotalBrl));return{month:m,label:m,totalBrl:sum(l),byClass:by}}),
    byTicker:[...new Set(paid.map(e=>e.ticker))].map(t=>{const l=paid.filter(e=>e.ticker===t);return{ticker:t,assetClass:l[0].assetClass,totalAllTimeBrl:sum(l),total12mBrl:sum(l),sharePct:round(sum(l)/total*100),eventsCount:l.length}}).sort((a,b)=>b.total12mBrl-a.total12mBrl),
    entries,upcomingTotalBrl:scenario==='vazio'?0:93.5,incomeBook:{version:'income.v1',fromExclusive:month(12)+'-27',through:today,complete:scenario!=='parcial',projectionMethod:'announced',rights:[]} };
};
function portfolio() {
  const as = assets(), t = txs(), bal = as.reduce((s,a)=>s+a.balanceBrl,0), inv = as.reduce((s,a)=>s+a.investedBrl,0), N = 22;
  let l = 0, c = 0, ip = 0; const pts = [], months = [];
  if (as.length) for (let i = N; i >= 0; i--) { const r = round((rnd()-.38)*4.4), cd = .92, ipca = round(.25+rnd()*.35); l=((1+l/100)*(1+r/100)-1)*100; c=((1+c/100)*(1+cd/100)-1)*100; ip=((1+ip/100)*(1+ipca/100)-1)*100;
    const w = round(bal*(.35+.65*(N-i)/N)), iv = round(inv*(.35+.65*(N-i)/N)), est = scenario==='parcial'&&i<3;
    pts.push({input:{month:month(i),balance:w,capital:iv,flow:round(inv*.65/N),weightedFlow:round(inv*.3/N),income:300,cdiPct:cd,gap:null,source:'aggregate',estimate:null,fxEvidence:null},changeBrl:100,resultBrl:round(w*r/100),returnPct:r,linkedPct:round(l),commonPortfolioPct:round(l),commonCdiPct:round(c),gap:null,linkedEstimate:false,quality:'verified',linkedQuality:'verified'});
    months.push({month:month(i),returnPct:r,linkedPct:round(l),dietzPct:round(r-.05),dietzLinkedPct:round(l-.4),ipcaPct:ipca,closingBalanceBrl:w,performanceBalanceBrl:w,quality:est?'estimated':'verified',linkedQuality:est?'estimated':'verified',provisional:i===0,estimates:est?{ledger_cost:1,known_payments_only:2}:{},blockers:{}}); }
  const classes = [...new Set(as.map(a=>a.assetClass))], last = months[months.length-1] || {};
  const m = (v,n=22)=>({value:v,n,reason:null,estimate:null});
  const row=(scope,key,i)=>({scope,key,volatility:m(round(9+i*2.3)),sharpe:m(round(.9-i*.12)),beta:m(round(.6+i*.09))});
  const cs = classes.map(k=>{const l=as.filter(a=>a.assetClass===k),b=l.reduce((s,a)=>s+a.balanceBrl,0),v=l.reduce((s,a)=>s+a.investedBrl,0);return{assetClass:k,assetCount:l.length,balanceBrl:round(b),investedBrl:round(v),weightPct:round(b/bal*100),variationPct:round((b/v-1)*100),profitabilityPct:round((b/v-1)*100+4)}});
  const dv = DIV(), partial = scenario==='parcial';
  return { ownerId:U,assets:as,transactions:t,customProducts:[],priceAlerts:[],corporateEventOverrides:[],classTargets:as.length?{'Ações BR':30,'FIIs':20,'ETFs':10,'BDRs':5,'Stocks EUA':10,'Cripto':5,'Tesouro':10,'Renda Fixa':10,'Previdência / Outros':0}:{},exportedAt:iso,
    consolidatedSummary:{totalBalanceBrl:round(bal),totalInvestedBrl:round(inv),totalProfitBrl:round(bal-inv),totalProfitPct:inv?round((bal/inv-1)*100):0,firstTransactionDate:t.length?month(22)+'-08':null,monthlyHistory:pts.map(p=>({month:p.input.month,label:p.input.month,wealthBrl:p.input.balance,investedBrl:p.input.capital})),updatedAt:iso,totalVariationPct:inv?round((bal/inv-1)*100):null,totalProfitabilityPct:round(l)||null,classSummaries:cs,monthlyProfitability:pts.map(p=>({month:p.input.month,label:p.input.month,portfolioTwrPct:p.linkedPct,cdiTwrPct:p.commonCdiPct})),dividendsSummary:dv,
      returns:{version:'returns.v1',revision:REV,through:today,method:'modified_dietz_monthly',portfolio:{scope:'portfolio',key:'BRL',points:pts,windows:[]},classes:classes.map(k=>({scope:'class',key:k,points:pts,windows:[]})),instruments:as.map(a=>({scope:'instrument',key:a.ticker,points:pts,windows:[]})),qualityVersion:1,
        dailyTwr:{method:'daily_twr',scope:'portfolio_including_rdb',managementOnly:true,revision:REV,through:today,lastQuoteDate:today,lastCdiDate:today,lastPtaxDate:today,months},managementScope:{scope:'portfolio_ex_rdb',managementOnly:true,months:months.map(x=>({...x,instruments:as.length,deferredRdb:0}))},
        primaryManagement:as.length?{method:'daily_twr',scope:'portfolio_including_rdb',series:'dailyTwr',month:month(0),returnPct:last.returnPct,linkedPct:last.linkedPct,quality:last.quality,provisional:true,comparisonMethod:'modified_dietz_monthly',comparisonPct:last.dietzPct,comparisonLinkedPct:last.dietzLinkedPct}:null,quality:partial?'estimated':'verified'},previousReturnsRevision:null,returnMethod:'modified_dietz_monthly'},
    coverage:{revision:1,projectionRevision:1,transactionCount:t.length,assetCount:as.length,rejected:0,complete:true,status:'current',targetRevision:0,lastProjectionAt:iso,importEpoch:0,restoreId:null,resetEnabled:false,resetPreview:null},managementComparison:null,
    fire:{goal:null,income:{source:'income.v1',fromExclusive:month(12)+'-27',through:today,complete:!partial,receivedBrl:dv.total12mBrl,paidCount:dv.entries.length,announcedBrl:93.5,announcedCount:1,unresolved:partial?2:0,estimatedTaxCount:0,origins:['market'],fxReferences:[]}},
    risk:as.length?{revision:REV,from:month(22),through:month(1),minimum:12,source:'modified_dietz_monthly/verified/BRL + CDI',benchmarkSource:'IBOV',portfolio:row('portfolio','BRL',1),rows:[...classes.map((k,i)=>row('class',k,i)),...as.map((a,i)=>row('instrument',a.ticker,i))],pairs:classes.flatMap((a,i)=>classes.slice(i).map((b,j)=>({scope:'class',left:a,right:b,correlation:m(j===0?1:round(.7-j*.12))}))),rates:[{key:'TESOURO IPCA+ 2035',indexer:'IPCA',maturity:'2035-05-15',source:'curve',vertex:'8y',balance:10353,duration:7.4,impact200Bp:-1532}],omittedInstruments:0}:null,
    incomeEvidence:{version:null,parent:'sim',through:today,instruments:[],transitions:[],review:[],evidence:[],revision:1,paymentHistory:null,stockPayments:[],contributions:[],liquidations:[],configuredPriceVersion:null,configuredMonthVersion:null,equityVersion:null,estimatedGrossMonths:null,managementOnly:true} };
}
const px = Object.fromEntries(A.map(a=>[a[0],a])); const IDX = {'^BVSP':['Ibovespa',161230,.42,'BRL'],'IFIX':['IFIX',3672,.08,'BRL'],'IFIX.SA':['IFIX',3672,.08,'BRL'],'^GSPC':['S&P 500',6890,.31,'USD'],'^IXIC':['Nasdaq',23410,.55,'USD'],'BRL=X':['Dólar',5.42,-.35,'BRL'],'USDBRL=X':['Dólar',5.42,-.35,'BRL'],'BTC-USD':['Bitcoin',91880,-3.4,'USD']};
const clock = (prev) => ({tradedAt:iso,collectedAt:iso,session:'REGULAR',operational:true,previousClose:prev});
const quote = (t) => { const a = px[t.replace(/\.SA$/,'')], x = IDX[t]; const p = a?a[7]:x?x[1]:42.5, c = a?a[8]:x?x[2]:.5; return {ticker:t,price:p,changePct:c,currency:a?a[4]:x?x[3]:'BRL',source:'brapi',updatedAt:iso,clock:clock(round(p/(1+c/100),4)),sparkline:Array.from({length:20},(_,i)=>round(p*(.97+.03*i/19+rnd()*.01)))}; };
const item = (a)=>({symbol:a[0],displayTicker:a[0],name:a[1],exchange:'B3',quoteType:'EQUITY',assetClass:a[2],currency:a[4],sector:a[3],price:a[7],changePct:a[8],volume:1.2e7,source:'brapi'});
const listed = A.filter(a=>!fixed(a[2])).concat([['VALE3','Vale','Ações BR','Mineração','BRL',0,0,61.2,1.1,8.4],['TAEE11','Taesa','Ações BR','Energia','BRL',0,0,36.4,.2,9.1],['XPML11','XP Malls','FIIs','Shoppings','BRL',0,0,108.3,-.3,9.9]]);
const later = (d)=>{const x=new Date(now);x.setDate(x.getDate()+d);return x.toISOString().slice(0,10)};
function tax(year) {
  const d = JSON.parse(fs.readFileSync('test/fixtures/e01/financial.json','utf8')).tax, y = now.getFullYear(), last = year<y?12:now.getMonth()+1;
  d.year=year; d.exercise=year+1; d.years=[y,y-1,y-2]; d.revision=1; d.asOf=year<y?year+'-12-31':today;
  const row=(title,detail,copy)=>({title,detail,copy});
  d.sections[0].rows=[row('WEGE3 · 40 un','Venda em '+month(2)+'-20 · resultado R$ 489,60','R$ 489,60')];
  d.sections[1].rows=[row('ITSA4 · 1.200 un','Custo R$ 10.944,00 · Grupo 03 Código 01','R$ 10.944,00'),row('HGLG11 · 85 un','Custo R$ 13.702,00 · Grupo 07 Código 03','R$ 13.702,00')];
  d.sections[2].rows=[row('HGLG11','Rendimento isento · R$ 1.219,46','R$ 1.219,46')];
  const P=d.assessment.periods[0]; d.assessment.periods=Array.from({length:last},(_,i)=>({...structuredClone(P),month:i+1}));
  d.calendar=Array.from({length:last},(_,i)=>({month:i+1,sales:i+1===now.getMonth()-1?1:0,recordedBrl:null}));
  const t=JSON.parse(d.reconciliationTemplate); t.year=year; t.revision=1; d.reconciliationTemplate=JSON.stringify(t); return d;
}
// Dois anos de velas que passam pelos preços das duas compras de txs(): a primeira num vale, a segunda num pico.
function candlePath(s, price) {
  const i = A.findIndex(a=>a[0]===s.replace(/\.SA$/,'')), ago = (d) => Math.round((now-new Date(d+'T12:00:00Z'))/864e5);
  const pts = i<0 ? [[730,price*.7],[365,price*.9],[180,price*.82],[0,price]]
    : (() => { const pm=A[i][6], b1=ago(month(22-i%6)+'-08'), b2=ago(month(9-i%5)+'-17'); return [[730,pm*1.1],[b1,pm*.96],[b2+90,pm*.93],[b2,pm*1.04],[Math.round(b2/2),pm*.95],[0,price]]; })();
  const at = (d) => { const k=Math.max(1,pts.findIndex(p=>p[0]<=d)), [x0,y0]=pts[k-1], [x1,y1]=pts[k]; return y0+(y1-y0)*(x0-d)/(x0-x1); };
  at.days = 730; return at;
}
const yearlyDps = (a) => [4,3,2,1,0].map(i=>[now.getUTCFullYear()-i, round(a[7]*a[9]/100*(1-.08*i),4)]);
// Dez exercícios fechados. O de sete anos atrás vem sem lucro nem caixa: a lacuna tem de aparecer como vão.
function financials(t) {
  if (!listed.some(a=>a[0]===t && a[2]==='Ações BR')) return null;
  const last = now.getUTCFullYear()-1, ys = Array.from({length:10},(_,i)=>last-9+i), g = (b,r,i) => round(b*r**i,3), hole = (i) => i===2;
  return { ticker:t, companyName:px[t]?.[1]||t, cvmCode:9999, source:'cvm', updatedAt:iso, fiscalYear:last, reasons:{},
    ratios:{roePct:22.4,roicPct:18.1,netMarginPct:14.6,ebitdaMarginPct:21.8,netDebtToEbitda:.4,currentLiquidity:1.9,cagrRevenue5yPct:12,cagrNetIncome5yPct:14},
    incomes:ys.map((y,i)=>({year:y,period:String(y),revenueBn:g(12,1.12,i),grossProfitBn:g(3.6,1.12,i),ebitdaBn:g(2.1,1.14,i),ebitBn:g(1.8,1.14,i),netIncomeBn:hole(i)?null:i===4?-.3:g(1.3,1.14,i),netMarginPct:hole(i)?null:12.5})),
    balances:ys.map((y,i)=>({year:y,totalAssetsBn:g(18,1.1,i),cashAndEquivalentsBn:g(4,1.05,i),grossDebtBn:g(5,1.03,i),netDebtBn:g(1,.95,i),equityBn:g(8,1.11,i)})),
    cashFlows:ys.map((y,i)=>({year:y,operatingCfBn:g(1.7,1.12,i),investingCfBn:g(-.8,1.1,i),financingCfBn:g(-.5,1.1,i),freeCashFlowBn:hole(i)?null:g(.9,1.12,i)})),
    documents:[{id:'1',date:last+1+'-03-20',category:'DFP',title:'Demonstrações financeiras de '+last,url:'https://example.com/dfp'}] };
}
// Indicadores inventados, fixos por posição na lista. Filtra, ordena e pagina como a API.
function screener(q) {
  const kind = {acoes:'Ações BR',fiis:'FIIs','fundos-listados':'FIIs'}[q.get('market')], search = (q.get('search')||'').toUpperCase(), sector = q.get('sector');
  const all = listed.filter(a=>a[2]===kind).map((a,i)=>({symbol:a[0],name:a[1],assetClass:a[2],sector:a[3],price:a[7],changePct:a[8],
    metrics:kind==='FIIs'?{pvp:round(.86+i*.05),dividendYieldPct:a[9],lastDividend:round(a[7]*a[9]/1200),equityBn:round(5.2-i*.7)}
      :{pl:round(6.4+i*3.1),pvp:round(1.1+i*.6),dividendYieldPct:a[9],roePct:round(21-i*1.9),netMarginPct:round(24-i*2.3),ebitdaMarginPct:round(36-i*2.8),netDebtToEbitda:round(.4+i*.3),evEbitda:round(4.8+i*1.4),revenueGrowthPct:round(13-i*2.1),marketCapBn:round(410/(i+1))}}));
  const value = (r,k) => r.metrics[k] ?? r[k] ?? null, by = q.get('sortBy'), dir = q.get('sortOrder')==='asc' ? 1 : -1;
  const inRange = (r) => [...q].every(([k,v])=>{ const m=/^(.+)(Min|Max)$/.exec(k); if(!m) return true; const x=value(r,m[1]); return x!==null&&(m[2]==='Min'?x>=+v:x<=+v); });
  const rows = all.filter(r=>(r.symbol.includes(search)||r.name.toUpperCase().includes(search))&&(!sector||r.sector===sector)&&inRange(r));
  if (by) rows.sort((a,b)=>{ const x=value(a,by), y=value(b,by); return dir*(typeof x==='string'?x.localeCompare(y):x-y); });
  const page = +q.get('page')||1, limit = +q.get('limit')||10;
  return {items:rows.slice((page-1)*limit,page*limit),totalCount:rows.length,page,hasMore:page*limit<rows.length,sectors:[...new Set(all.map(r=>r.sector))],source:'brapi',fetchedAt:iso};
}
function route(p, q) {
  if (p==='/api/auth/me') return {authenticated:true,authorized:true,uid:U,email:'marina.exemplo@example.com',name:'Marina Exemplo',roles:['investor'],isAdmin:false,authProvider:'sim',scopes:[]};
  if (/health$/.test(p)) return {status:'ok',ok:true,service:'sim',version:'sim'};
  if (p==='/api/v1/config') return {revision:1,values:{}};
  if (p==='/api/v1/portfolio') return portfolio();
  if (p==='/api/v1/portfolio/benchmarks') return {indices:['^BVSP','^GSPC'].map((s,i)=>({symbol:s,name:i?'S&P 500':'Ibovespa',currency:i?'USD':'BRL',returnsPct:Object.fromEntries(Array.from({length:23},(_,k)=>[month(22-k),round((rnd()-.4)*6)]))}))};
  if (p==='/api/v1/portfolio/ledger') { let r = txs().map(t=>({id:t.id,date:t.date,instrument:t.ticker,assetClass:t.assetClass,type:t.type,source:'manual',status:t.status,amountBrl:t.totalBrl})).sort((a,b)=>b.date.localeCompare(a.date));
    if (q.get('from')) r=r.filter(x=>x.date>=q.get('from')); if (q.get('to')) r=r.filter(x=>x.date<=q.get('to')); if (q.get('instrument')) r=r.filter(x=>x.instrument===q.get('instrument')); if (q.get('q')) r=r.filter(x=>x.instrument.includes(q.get('q').toUpperCase())); if (q.get('assetClass')) r=r.filter(x=>x.assetClass===q.get('assetClass'));
    const ms=[...new Set(r.map(x=>x.date.slice(0,7)))]; const s=(l)=>round(l.reduce((a,b)=>a+b.amountBrl,0));
    return {revision:1,queryId:'SIMQ',currency:'BRL',coverageStart:month(22)+'-08',complete:true,knownCount:r.length,totalCount:r.length,omitted:0,knownAmountBrl:s(r),unpriced:0,months:ms.map(m=>({month:m,count:r.filter(x=>x.date.startsWith(m)).length,amountBrl:s(r.filter(x=>x.date.startsWith(m)))})),rows:r.slice(0,40),nextCursor:null}; }
  if (p==='/api/v1/portfolio/tax-report') return tax(+q.get('year')||now.getFullYear());
  if (p==='/api/market/quotes') { const l=(q.get('tickers')||'').split(',').filter(Boolean); return {quotes:Object.fromEntries(l.map(t=>[t,quote(t)])),liveCount:l.length,requestedCount:l.length,fetchedAt:iso}; }
  if (p==='/api/market/search') { const s=(q.get('q')||'').toUpperCase(); return {items:listed.filter(a=>a[0].includes(s)||a[1].toUpperCase().includes(s)).map(item)}; }
  if (p==='/api/market/catalog') { const mk=q.get('market'); const s=(q.get('search')||'').toUpperCase(); const l=listed.filter(a=>(!mk||mk==='todos'||(mk.includes('fii')?a[2]==='FIIs':true))&&(a[0].includes(s)||a[1].toUpperCase().includes(s))); return {items:l.map(item),sectors:[...new Set(l.map(a=>a[3]))],status:'complete',nextCursor:null,unknownCount:0,totalCount:l.length,brapiTokenConfigured:true,fetchedAt:iso}; }
  if (p==='/api/market/screener') return screener(q);
  if (p.startsWith('/api/market/profile/')) { const t=decodeURIComponent(p.split('/').pop()), a=listed.find(x=>x[0]===t)||px[t]; if(!a) return null; const f=a[2]==='FIIs'; return {ticker:t,name:a[1],assetClass:a[2],sector:a[3],exchange:'B3',currency:a[4],price:a[7],changePct:a[8],fiftyTwoWeekHigh:a[7]*1.2,fiftyTwoWeekLow:a[7]*.75,dy12m:a[9],fundamentals:{pl:f?null:9.8,pvp:f?.94:1.7,lpa:f?null:a[7]/9.8,vpa:a[7]/1.7,valorMercadoBi:f?4.1:112,liquidezMediaM:88,roePct:f?null:17.3,dividendYieldPct:a[9]},sparkline:quote(t).sparkline,annualDps5y:fixed(a[2])?[]:yearlyDps(a).map(y=>y[1]),events:fixed(a[2])?[]:yearlyDps(a).filter(y=>y[1]>0).map(([y,v])=>({id:t+y,ticker:t,kind:'dividend',exDate:y+'-05-10',paymentDate:y+'-06-10',amountPerShare:v,label:'Dividendo',source:'brapi'})),source:'brapi',brapiEnhanced:true,fetchedAt:iso}; }
  if (p.startsWith('/api/market/financials/')) return financials(decodeURIComponent(p.split('/').pop()));
  if (p==='/api/market/candles') { const s=q.get('symbol'), z=quote(s), at=candlePath(s,z.price), n=at.days; let v=at(n); const bars=[]; for(let i=n;i>=0;i--){const o=v;v=i?at(i)*(1+(rnd()-.5)*.02):z.price;bars.push({time:Math.floor((now-i*864e5)/1000),open:round(o),high:round(Math.max(o,v)*1.008),low:round(Math.min(o,v)*.992),close:round(v),volume:Math.round(1e6+rnd()*4e6)});} return {symbol:s,resolvedSymbol:s,name:(px[s]||IDX[s]||[s,s])[px[s]?1:0],exchange:'B3',currency:z.currency,clock:clock(),seriesChangePct:12.1,regularMarketPrice:z.price,previousClose:round(z.price/(1+z.changePct/100)),changePct:z.changePct,dayHigh:z.price*1.01,dayLow:z.price*.985,range:q.get('range'),interval:q.get('interval'),isIntraday:false,fetchedAt:iso,bars}; }
  if (p==='/api/market/news') return {items:[['Copom mantém a Selic e sinaliza cautela com a inflação','Macro',[]],['Petrobras aprova pagamento de dividendos','Proventos',['PETR4']],['WEG anuncia expansão de fábrica de transformadores','Empresas',['WEGE3']],['Fundos imobiliários de logística reduzem vacância','FIIs',['HGLG11']]].map((n,i)=>({id:'n'+i,title:n[0],publisher:'Fonte Exemplo',language:'pt',collectedAt:iso,canonicalUrl:'https://example.com/'+i,publishedAt:new Date(now-i*72e5).toISOString(),category:n[1],relatedTickers:n[2],source:'rss'})),total:4,coverage:{status:scenario==='parcial'?'partial':'complete'}};
  if (p==='/api/market/calendar') return {items:[['HGLG11',12,'Rendimento HGLG11','Proventos'],['PETR4',20,'Dividendo PETR4','Proventos'],[null,24,'Reunião do Copom','Macro']].map((e,i)=>({id:'c'+i,eventDate:later(e[1]),date:later(e[1]),source:'b3',confirmation:'confirmed',recordDate:today,exDate:today,paymentDate:later(e[1]),title:e[2],category:e[3],ticker:e[0]})),total:3,coverage:{status:'complete'}};
  if (p==='/api/market/macro') return {source:'bcb',updatedAt:iso,referenceDate:today,rateSources:{},currentRates:{selicPct:14.25,cdiPct:14.15,ipca12mPct:4.1,usdBrl:5.42},focus:[['IPCA','%',4.1,3.8],['Selic','%',12.25,10.5],['PIB','%',1.9,1.8],['Câmbio','R$',5.5,5.55]].map(f=>({id:f[0],indicator:f[0],unit:f[1],y2026:f[2],y2027:f[3],y2028:f[3],y2029:f[3],weeklyDelta:-.02,trend4w:'Queda'})),yieldCurves:[12,24,60,120].map((k,i)=>({maturityMonths:k,label:k/12+'a',preRatePct:13.6-i*.2,ipcaRealRatePct:7.6-i*.1,impliedInflationPct:5.6,provenance:{}})),history8w:[1,2,3,4,5,6,7,8].map(i=>({week:'S'+i,ipca2026:4.1+i*.01,ipca2027:3.8,selic2026:12.25,selic2027:10.5,pib2026:1.9,pib2027:1.8,cambio2026:5.5,cambio2027:5.55}))};
  if (p==='/api/market/treasury') return {source:'tesouro',updatedAt:iso,bonds:[['Tesouro Selic 2029','SELIC','SELIC + 0,05%',.05,17850],['Tesouro IPCA+ 2035','IPCA','IPCA + 7,42%',7.42,2465],['Tesouro Prefixado 2032','PRE','13,61%',13.61,470]].map((b,i)=>({id:'b'+i,name:b[0],category:b[1],provenance:{},maturityDate:'2032-01-01',annualRateLabel:b[2],annualRatePct:b[3],unitPriceBrl:b[4],minInvestmentBrl:b[4]/100,liquidity:'D+1',priceKind:'reference',indexer:b[1]}))};
  if (p==='/api/market/investor-flow') return {source:'b3',range:q.get('range'),updatedAt:iso,retained:false,complete:true,frequency:'daily',referenceDate:today,sessionCount:20,totalsMn:{foreignMn:4210,institutionalMn:-3120,individualMn:-640,othersMn:-450},series:Array.from({length:20},(_,i)=>({date:later(i-20),foreignMn:round((rnd()-.4)*900),institutionalMn:round((rnd()-.6)*700),individualMn:round((rnd()-.5)*200),othersMn:round((rnd()-.5)*90)}))};
  if (p==='/api/market/events') return {eventsByTicker:{},tickersCount:0,totalEvents:0,range:q.get('range'),brapiTokenConfigured:true,fetchedAt:iso};
  if (p==='/api/ai/status') return {available:true,configured:true};
  return null;
}
const mime={'.html':'text/html; charset=utf-8','.js':'text/javascript','.json':'application/json','.wasm':'application/wasm','.png':'image/png','.svg':'image/svg+xml','.otf':'font/otf','.ttf':'font/ttf','.css':'text/css'};
http.createServer((req,res)=>{
  const u=new URL(req.url,'http://localhost');
  if(u.pathname==='/__cenario'){scenario=u.searchParams.get('nome')||scenario;res.end(scenario);return;}
  if(u.pathname.startsWith('/api/')){
    const send=(c,b)=>{res.writeHead(c,{'content-type':'application/json'});res.end(JSON.stringify(b));};
    setTimeout(()=>{ if(scenario==='erro'&&u.pathname!=='/api/auth/me')return send(503,{error:'Serviço temporariamente indisponível.'});
      if(req.method!=='GET')return send(501,{error:'A simulação não grava.'});
      const b=route(u.pathname,u.searchParams); if(!b)console.log('404',req.method,req.url); b?send(200,b):send(404,{error:'Não encontrado',code:'not_found'}); },scenario==='lento'?6000:60);
    return; }
  let f=path.join(root,decodeURIComponent(u.pathname)); if(!f.startsWith(root)||!fs.existsSync(f)||fs.statSync(f).isDirectory())f=path.join(root,'index.html');
  res.writeHead(200,{'content-type':mime[path.extname(f)]||'application/octet-stream','cache-control':'no-store'}); fs.createReadStream(f).pipe(res);
}).listen(port,'127.0.0.1',()=>console.log('http://localhost:'+port));
