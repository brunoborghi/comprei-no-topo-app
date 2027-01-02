'use strict';
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '../..');
const baseline = path.join(__dirname, 'baseline.json');
function sources(dir, suffix) {
  return fs.readdirSync(path.join(root, dir), {recursive:true})
    .map(s=>dir+'/'+s.replaceAll('\\','/'))
    .filter(s=>s.endsWith(suffix) && !/\/(bin|obj|build|\.dart_tool)\//.test(s))
    .sort().map(file=>[file, fs.readFileSync(path.join(root,file),'utf8')]);
}

// Only these composition files may wire features. Never exempt the entire directory.
const composition = new Set([
  'lib/core/di/injection.dart',
  'lib/core/di/injection.config.dart',
  'lib/core/di/register_module.dart',
]);
// The sample wallet. It composes views like the catalog does, and only the
// catalog and the signed-out page can show it.
const showcase = 'lib/shared/showcase/';
const showcaseReader = file => file.startsWith(showcase) || file.startsWith('lib/widgetbook/') ||
  file==='lib/app/landing.dart' || file.startsWith('lib/app/landing/');
function scan(files) {
  const names = new Set(files.map(([file])=>file));
  const findings = new Set(), graph = new Map();
  function info(file) {
    const [,area,name,layer] = file.split('/');
    // These widgets consume the portfolio contract even if their caller
    // never names the feature directly. Keep that edge in cycle checks.
    if (area==='shared' && name==='portfolio') return {feature:'portfolio',layer:'shared'};
    return area==='features' ? {feature:name,layer} : {layer:area};
  }
  for (const [file,source] of files) {
    const from = info(file);
    const portfolioContract = from.feature==='portfolio' && from.layer==='application';
    const portfolioControl = file.startsWith('lib/shared/portfolio/');
    const sharedControl = /^lib\/core\/(presentation|widgets)\//.test(file);
    const sharedPort = /^lib\/core\/(contracts|preferences)\//.test(file);
    for(const directive of source.matchAll(/(?:^|(?<=;))\s*(?:import|export|part(?:\s+of)?)\s+([^;]+);/gm)) {
      for (const [,uri] of directive[1].matchAll(/['"]([^'"]+)['"]/g)) {
        const self = 'package:comprei_no_topo_app/';
        const dest = uri.startsWith(self) ? path.posix.normalize('lib/'+uri.slice(self.length)) :
          uri.includes(':') ? null : path.posix.join(path.posix.dirname(file),uri);
        const note = name => findings.add(name+' | '+file+' -> '+(dest||uri));
        if (!dest) {
          if (portfolioContract && !/^(dart:(async|collection|core|math|typed_data)$|package:equatable\/)/.test(uri))
            note('portfolio-contract');
          if (from.layer==='domain' && /^package:(flutter|material_ui|firebase_[^/]+|cloud_firestore|dio|shared_preferences)\//.test(uri)) note('domain-sdk');
          if ((from.layer==='presentation' || sharedControl || sharedPort || portfolioControl) &&
              /^package:(dio|shared_preferences|cloud_firestore|firebase_[^/]+)\//.test(uri)) note('ui-sdk');
          continue;
        }
        if (!names.has(dest)) note('unresolved');
        if (dest.startsWith(showcase) && !showcaseReader(file)) note('showcase');
        const to = info(dest);
        // A feature owns its presentation. Other layers cannot re-export it.
        // Composition can import concrete types. DI also has stricter limits below.
        const ownUi = from.feature===to.feature && from.layer==='presentation';
        const importOnly = directive[0].trimStart().startsWith('import');
        const composingUi = importOnly && (file.startsWith('lib/app/') ||
          file.startsWith('lib/widgetbook/') || file.startsWith(showcase) || composition.has(file));
        if (to.feature && to.layer==='presentation' && !ownUi && !composingUi) note('cross-ui');
        const portfolioApi = to.feature==='portfolio' && ['domain','application'].includes(to.layer);
        if (portfolioContract && !portfolioApi && !/^lib\/core\/(contracts|error)\//.test(dest))
          note('portfolio-contract');
        if (portfolioControl && !portfolioApi && !dest.startsWith('lib/shared/portfolio/') &&
            !/^lib\/core\/(contracts|theme|widgets|presentation)\//.test(dest))
          note('portfolio-shared');
        if (from.feature==='portfolio' && from.layer==='domain' && to.layer==='application')
          note('portfolio-domain');
        if (from.feature && !portfolioControl && from.layer!=='presentation' &&
            dest.startsWith('lib/shared/portfolio/')) note('portfolio-shared');
        if (from.layer==='core' && !composition.has(file) &&
            (!dest.startsWith('lib/core/') || dest.startsWith('lib/core/di/'))) note('core');
        if ((sharedControl || sharedPort) && /^lib\/core\/(network|data)\//.test(dest)) note('core-adapter');
        if (from.feature && dest.startsWith('lib/app/')) note('feature-app');
        if (composition.has(file) && (dest.startsWith('lib/app/') ||
            /\/presentation\/(?:widgets|pages)\//.test(dest) ||
            !importOnly)) note('di-ui');
        if (from.layer==='domain' && ['presentation','data'].includes(to.layer)) note('domain');
        if (from.layer==='presentation' && to.layer==='data') note('ui-data');
        if (from.feature && to.feature && from.feature!==to.feature) {
          if (!graph.has(from.feature)) graph.set(from.feature, new Set());
          graph.get(from.feature).add(to.feature);
          if (graph.get(to.feature)?.has(from.feature)) {
            findings.add('cycle | '+[from.feature,to.feature].sort().join(' <-> '));
          }
        }
      }
    }
  }
  // Keep the direct pairs above and also detect a return path through other features.
  // A node is active only on the current path, so a shared dependency is allowed.
  const visited = new Set(), active = new Map(), stack = [];
  function visit(feature) {
    if (active.has(feature)) {
      const cycle = stack.slice(active.get(feature));
      if (cycle.length > 2) findings.add('cycle | '+[...cycle,feature].join(' -> '));
      return;
    }
    if (visited.has(feature)) return;
    active.set(feature, stack.length);
    stack.push(feature);
    for (const next of graph.get(feature) || []) visit(next);
    stack.pop();
    active.delete(feature);
    visited.add(feature);
  }
  for (const feature of graph.keys()) visit(feature);
  return [...findings].sort();
}
assert.equal(scan([['lib/features/example/presentation/view.dart',"import 'package:dio/dio.dart';"]]).length,1);
const featureFile = name => 'lib/features/'+name+'/domain/port.dart';
const edge = name => "import '../../"+name+"/domain/port.dart';";
const chain = [
  [featureFile('a'), edge('b')],
  [featureFile('b'), "export 'dart:async' if (dart.library.io) '../../c/domain/port.dart';"],
];
assert.deepEqual(scan([[featureFile('a'),edge('b')],[featureFile('b'),edge('a')]]),
  ['cycle | a <-> b']);
assert.deepEqual(scan([...chain, [featureFile('c'), edge('a')]]),
  ['cycle | a -> b -> c -> a']);
assert.deepEqual(scan([...chain, [featureFile('c'), edge('d')], [featureFile('d'), edge('b')]]),
  ['cycle | b -> c -> d -> b']);
assert.deepEqual(scan([...chain, [featureFile('c'), ''], [featureFile('d'), edge('a')+edge('c')]]), []);
const control = 'lib/core/widgets/example.dart';
for (const [directive, target] of [
  ["import '../../features/auth/presentation/a.dart';", 'lib/features/auth/presentation/a.dart'],
  ["export 'package:comprei_no_topo_app/app/cnt_command_bar.dart';", 'lib/app/cnt_command_bar.dart'],
  ["import '../di/injection.config.dart';", 'lib/core/di/injection.config.dart'],
  ["import 'dart:async'; export 'dart:math' if (dart.library.io) '../../features/a/data/b.dart';", 'lib/features/a/data/b.dart'],
  ["part '../../features/a/data/b.dart';", 'lib/features/a/data/b.dart'],
]) {
  const expected = ['core | '+control+' -> '+target];
  if (target.includes('/presentation/')) expected.push('cross-ui | '+control+' -> '+target);
  assert.deepEqual(scan([[control, directive], [target, '']]), expected);
}
const sharedCubit = 'lib/core/presentation/cubit/example.dart';
const port = 'lib/core/contracts/port.dart';
for (const file of [control, sharedCubit, port, 'lib/core/preferences/choices.dart']) {
  for (const uri of ['package:dio/dio.dart', 'package:shared_preferences/shared_preferences.dart',
                     'package:cloud_firestore/cloud_firestore.dart', 'package:firebase_auth/firebase_auth.dart']) {
    const finding = 'ui-sdk | '+file+' -> '+uri;
    assert.deepEqual(scan([[file, "import '"+uri+"';"]]), [finding]);
    assert.deepEqual(scan([[file, "export 'dart:async' if (dart.library.io) '"+uri+"';"]]), [finding]);
  }
  for (const adapter of ['lib/core/network/service.dart','lib/core/data/store.dart']) {
    const target = path.posix.relative(path.posix.dirname(file),adapter);
    assert.deepEqual(scan([[file, "import '"+target+"';"], [adapter, '']]),
      ['core-adapter | '+file+' -> '+adapter]);
  }
}
assert.deepEqual(scan([[control, "import '../contracts/port.dart';"], [port, "import 'dart:typed_data';"]]), []);
const sample = showcase+'sample.dart', sampleView = 'lib/features/a/presentation/models/view.dart';
const readsSample = "import 'package:comprei_no_topo_app/shared/showcase/sample.dart';";
assert.deepEqual(scan([[sample, "import '../../features/a/presentation/models/view.dart';"], [sampleView, '']]), []);
for (const file of ['lib/app/landing.dart','lib/app/landing/miniatures.dart','lib/widgetbook/previews.dart'])
  assert.deepEqual(scan([[file, readsSample], [sample, '']]), []);
for (const file of ['lib/app/app.dart', sampleView])
  assert.deepEqual(scan([[file, readsSample], [sample, '']]), ['showcase | '+file+' -> '+sample]);
const generated = 'lib/core/di/injection.config.dart';
const page = 'lib/features/auth/presentation/pages/profile.dart';
const bloc = 'lib/features/auth/presentation/bloc/auth_bloc.dart';
const bar = 'lib/app/cnt_command_bar.dart';
const wiring = (target, kind='import') => kind+" 'package:comprei_no_topo_app/"+target.slice(4)+"';";
assert.deepEqual(scan([[generated, wiring(bloc)], [bloc, '']]), []);
assert.deepEqual(scan([[generated, wiring(page)], [page, '']]), ['di-ui | '+generated+' -> '+page]);
assert.deepEqual(scan([[generated, wiring(bloc, 'export')], [bloc, '']]), ['cross-ui | '+generated+' -> '+bloc, 'di-ui | '+generated+' -> '+bloc]);
assert.deepEqual(scan([[page, wiring(bar)], [bar, '']]), ['feature-app | '+page+' -> '+bar]);
const otherBloc = 'lib/features/market_news/presentation/bloc/search.dart';
assert.deepEqual(scan([[page, wiring(bloc)], [bloc, '']]), []);
assert.deepEqual(scan([[bar, wiring(otherBloc)], [otherBloc, '']]), []);
assert.deepEqual(scan([[generated, wiring(otherBloc, 'part')], [otherBloc, '']]),
  ['cross-ui | '+generated+' -> '+otherBloc, 'di-ui | '+generated+' -> '+otherBloc]);
for (const source of [page, 'lib/shared/actions.dart', 'lib/features/auth/application/account.dart',
  'lib/features/market_news/data/bridge.dart', 'lib/widgetbook/previews.dart']) {
  for (const kind of ['export', 'part', 'part of']) {
    assert.deepEqual(scan([[source, wiring(otherBloc, kind)], [otherBloc, '']]),
      ['cross-ui | '+source+' -> '+otherBloc]);
  }
}
assert.deepEqual(scan([[page, "import 'dart:async' if (dart.library.io) '../../../market_news/presentation/bloc/search.dart';"],
  [otherBloc, '']]), ['cross-ui | '+page+' -> '+otherBloc]);
const portfolioView = 'lib/features/portfolio/application/view.dart';
const portfolioWidget = 'lib/features/portfolio/presentation/widgets/card.dart';
const portfolioFeed = 'lib/shared/portfolio/feed.dart';
assert.deepEqual(scan([[page, wiring(portfolioFeed)], [portfolioFeed, wiring(portfolioView)],
  [portfolioView, wiring(port)], [port, '']]), []);
assert.deepEqual(scan([[page, wiring(portfolioFeed)], [portfolioFeed, wiring(portfolioView)],
  [portfolioView, wiring(featureFile('portfolio'))], [featureFile('portfolio'), wiring(featureFile('auth'))],
  [featureFile('auth'), '']]), ['cycle | auth <-> portfolio']);
assert.deepEqual(scan([[bar, wiring(portfolioWidget)], [portfolioWidget, '']]), []);
assert.deepEqual(scan([[bar, wiring(portfolioWidget, 'export')], [portfolioWidget, '']]),
  ['cross-ui | '+bar+' -> '+portfolioWidget]);
for (const source of [wiring(portfolioWidget), wiring(portfolioWidget, 'part'),
  "export 'dart:async' if (dart.library.io) '../../../portfolio/presentation/widgets/card.dart';"]) {
  assert.ok(scan([[page, source], [portfolioWidget, '']]).includes('cross-ui | '+page+' -> '+portfolioWidget));
}
for (const [file, target, rule] of [
  [portfolioView, portfolioWidget, 'portfolio-contract'],
  [portfolioFeed, portfolioWidget, 'portfolio-shared'],
  [portfolioFeed, generated, 'portfolio-shared'],
  [portfolioView, 'lib/core/network/api.dart', 'portfolio-contract'],
  [featureFile('portfolio'), portfolioView, 'portfolio-domain'],
]) {
  assert.ok(scan([[file, wiring(target, 'export')], [target, '']]).includes(rule+' | '+file+' -> '+target));
}
assert.deepEqual(scan([[portfolioView, "import 'package:flutter/widgets.dart';"]]),
  ['portfolio-contract | '+portfolioView+' -> package:flutter/widgets.dart']);
assert.deepEqual(scan([[portfolioFeed, "import 'package:dio/dio.dart';"]]),
  ['ui-sdk | '+portfolioFeed+' -> package:dio/dio.dart']);
assert.deepEqual(JSON.parse(fs.readFileSync(baseline,'utf8')),[],'A referência precisa permanecer vazia');
function presentationRules(file,source) {
  const code=source.replace(/\/\*[\s\S]*?\*\//g,'').replace(/^\s*\/\/.*$/gm,'');
  assert.doesNotMatch(code,/\b(?:Icons\s*\.|FilterChip\b|ChoiceChip\b|SegmentedButton\b|AlertDialog\b)/,file);
  if(file.startsWith('lib/core/widgets/'))assert.doesNotMatch(code,/\bColor\s*\(\s*0[xX]/,file);
  if(/^lib\/features\/[^/]+\/presentation\//.test(file))
    assert.doesNotMatch(code,/\b(?:getIt|GetIt)\b|package:get_it\//,file);
}
for(const example of ['Icons.add','FilterChip()','ChoiceChip()','SegmentedButton<int>()','AlertDialog()','getIt<Bloc>()','GetIt.I.get<X>()']){
  assert.throws(()=>presentationRules('lib/features/x/presentation/widget.dart',example));
}
assert.throws(()=>presentationRules('lib/core/widgets/example.dart','const Color( 0xFF88AAFF)'));
presentationRules('lib/core/widgets/example.dart','CntFilterChip(icon: LucideIcons.plus)');
const files = sources('lib','.dart');
function repositoryRules(file,source) {
  if (!file.includes('/domain/repositories/')) return;
  const code = source.replace(/\/\/[^\n]*/g,'');
  assert.doesNotMatch(code, /^\s*Future\s*<(?!\s*Result\s*<)/m, file+' deve devolver Result');
}
assert.throws(()=>repositoryRules('lib/features/x/domain/repositories/r.dart','  Future<String?> get();'));
// Only the sink talks to the measurement SDKs, and the domain does not know about it.
function analyticsRules(file,source) {
  for (const [,directive] of source.matchAll(/(?:^|(?<=;))\s*(?:import|export)\s+([^;]+);/gm)) {
    if (!file.startsWith('lib/core/analytics/data/'))
      assert.doesNotMatch(directive,/['"]package:firebase_(?:analytics|crashlytics)\//,
        file+' deve medir pela porta Analytics');
    if (/^lib\/features\/[^/]+\/domain\//.test(file))
      assert.doesNotMatch(directive,/\bcore\/analytics\//,file+' é domínio e não pode conhecer a medição');
  }
}
for (const name of ['analytics','crashlytics']) {
  const sdk = `import 'package:firebase_${name}/firebase_${name}.dart';`;
  for (const file of ['lib/main.dart','lib/core/analytics/analytics.dart','lib/features/x/presentation/widget.dart'])
    assert.throws(()=>analyticsRules(file,sdk));
  analyticsRules('lib/core/analytics/data/sink.dart',sdk);
}
for (const uri of ['package:comprei_no_topo_app/core/analytics/cnt_event.dart','../../../core/analytics/cnt_event.dart']) {
  assert.throws(()=>analyticsRules(featureFile('x'),`import '${uri}';`));
  analyticsRules('lib/features/x/presentation/analytics/x_measures.dart',`import '${uri}';`);
}
for (const [file,source] of files) {
  presentationRules(file,source);
  repositoryRules(file,source);
  analyticsRules(file,source);
  assert.doesNotMatch(source, /(?:import|export)\s+['"]package:widgetbook\//,file);
}
const yaml = require('js-yaml');
const manifest = yaml.load(fs.readFileSync(path.join(root,'pubspec.yaml'),'utf8'));
for (const name of ['syncfusion_flutter_charts','csv','cupertino_icons','widgetbook']) {
  assert.ok(!Object.hasOwn(manifest.dependencies,name),name+' não deve ser dependência do app');
}
assert.ok(manifest.dev_dependencies.widgetbook, 'Widgetbook deve permanecer no catálogo de desenvolvimento');
const analysis = yaml.load(fs.readFileSync(path.join(root,'analysis_options.yaml'),'utf8'));
for(const flag of ['strict-casts','strict-inference'])assert.equal(analysis.analyzer.language[flag],true,flag);
for(const lint of ['unawaited_futures','cancel_subscriptions'])assert.equal(analysis.linter.rules[lint],true,lint);
assert.ok(files.some(([p])=>p===generated), 'Verifique a DI gerada');
assert.ok(files.some(([p])=>p.startsWith('lib/features/')));

const current = scan(files);
assert.deepEqual(current.filter(x=>x.startsWith('cross-ui | ')), [],
  'Uma apresentação não pode consumir a de outra funcionalidade. Componha a integração no app.');
assert.deepEqual(current.filter(x=>x.startsWith('portfolio-')), [],
  'Apenas a composição e a própria apresentação podem conhecer a UI de Carteira. Use os contratos públicos.');
assert.deepEqual(current.filter(x=>x.startsWith('cycle | ')), [],
  'Ciclo entre funcionalidades. Separe o contrato ou componha a integração no app.');
assert.deepEqual(current.filter(x=>x.startsWith('ui-sdk | ')), [],
  'Apresentação, controles e contratos compartilhados não podem acessar os SDKs diretamente');

assert.deepEqual(current.filter(x=>/^(core|core-adapter|di-ui|feature-app) \| /.test(x)), [],
  'Violação de fronteira entre controles compartilhados, composição e funcionalidades');
if(process.argv[2]==='--candidate'){
  console.log(JSON.stringify(current,null,2));
} else {
  const prior = new Set(JSON.parse(fs.readFileSync(baseline,'utf8')));
  const added = current.filter(x=>!prior.has(x));
  const removed = [...prior].filter(x=>!current.includes(x));
  console.log('Dependências monitoradas', current.length, 'novas', added.length, 'removidas',removed.length);
  for (const item of added) console.error('+',item);
  for (const item of removed) console.error('-',item);
  // Ratchet removals too: otherwise the same dependency could reappear on the next PR.
  if(added.length || removed.length) process.exitCode=1;
}

// The same reviewed artifact is consumed in both checkouts, including isolated CI runs.
const snapshot = fs.readFileSync(path.join(root,'tool/contracts/contracts.runtime.json'),'utf8').replace(/\r\n/g,'\n');
const digest = require('node:crypto').createHash('sha256').update(snapshot).digest('hex');
assert.equal(digest,fs.readFileSync(path.join(__dirname,'runtime.sha256'),'utf8').trim(),
  'Capture a API novamente e revise o contrato nos dois projetos');

// Check new UI work against the Flutter-owned design system and named database.
function checkUi(file, contents) {
  const code = contents.replace(/\/\*[\s\S]*?\*\//g,'').replace(/^\s*\/\/.*$/gm,'');
  assert.doesNotMatch(code,/\bFirebaseFirestore\s*\.\s*instance\b/,file+' usa banco padrão');
  assert.doesNotMatch(code,/\.collection\s*\(\s*['"](?:transactions|assets|customProducts|corporateEventOverrides|consolidated|operations|imports|portfolioBackups|taxInputs)['"]/,
    file+' deve acessar o livro pela API');
  if (file.startsWith('lib/features/portfolio/'))
    assert.doesNotMatch(code,/\bFirebaseFirestore\b/,file+' usa o SDK no livro financeiro');
  if (!/^lib\/features\/[^/]+\/presentation\//.test(file) && !file.startsWith('lib/shared/portfolio/')) return;
  if (file.startsWith('lib/features/ai_import_export/presentation/')) {
    assert.doesNotMatch(code, /package:(?:file_picker|share_plus)\/|\b(?:FilePicker|SharePlus|PlatformFile|XFile|readAsBytes|readAsByteStream|saveFile|pickFiles)\b/,
      file+' deve deixar o acesso aos arquivos no adaptador');
    if (/\/(?:widgets|pages)\//.test(file)) {
      assert.doesNotMatch(code, /\b(?:TransferFiles|ExportEncoder|AiImportExportRepository|LocalFileParserAndExporter|parseLocalFile|analyzeImportWithAi|exportPortfolio)\b/,
        file+' deve solicitar importação, IA e exportação por eventos');
    }
  }
  if (file.startsWith('lib/features/risk_cerrado/presentation/')) {
    assert.doesNotMatch(code,/\b(?:RiskCerradoCubit|RemoteCerradoNotes)\b|\bString\s+notesStatus\b/,
      file+' deve usar estados tipados e o BLoC de Risco');
    if (/\/(?:pages|widgets)\//.test(file)) {
      assert.doesNotMatch(code,/\b(?:readLocalNotes|readConfirmed|saveNotes|saveDraft|computeCerradoContribution|mergeCerradoNotes)\b/,
        file+' deve emitir eventos para editar e confirmar as notas');
    }
  }
  if (file.startsWith('lib/features/market_news/presentation/')) {
    assert.doesNotMatch(code,/\bMarketIntelligenceCubit\b/,file+' deve separar as séries de mercado');
    if (/\/(?:pages|widgets)\//.test(file)) {
      assert.doesNotMatch(code,/\b(?:fetchQuotes|fetchCandles|fetchNews|fetchMarketCalendar|fetchFocusIndicators|getMacroSnapshot|getTreasurySnapshot|getInvestorFlow|searchSymbols|brazilSeries)\b/,
        file+' deve solicitar dados por eventos');
    }
    if (file.endsWith('/live_market_bloc.dart')) {
      assert.doesNotMatch(code,/\b(?:fetchQuotes|indexQuotes|MarketQuotesRepository|MacroStripPreferences)\b/,
        file+' deve manter os índices fora do gráfico');
    }
  }
  if (file.startsWith('lib/features/explore_fire_tax/presentation/')) {
    assert.doesNotMatch(code,/\b(?:ExploreCubit|fetchCatalog|fetchAssetProfile|getCvmFinancials)\b/,
      file+' deve usar os casos de uso de catálogo, perfis e comparação');
  }
  if (file.startsWith('lib/features/dividends/presentation/')) {
    assert.doesNotMatch(code,/\b(?:DividendsLedgerCubit|fetchCorporateEvents|quantityHeldOnDate|reconcileIncome|consolidatedTransactions|incomeBook|incomeEvidence)\b/,
      file+' deve consumir o relatório de Proventos pelo BLoC');
  }
  assert.doesNotMatch(code,/\bGoogleFonts\s*\./,file+' deve usar a tipografia do tema');
  assert.doesNotMatch(code,/\bColor\s*\(\s*0x[0-9a-f]+/i,file+' deve usar a paleta do tema');
}
const transferView='lib/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
for (const sample of ["import 'package:file_picker/file_picker.dart';", "import 'package:share_plus/share_plus.dart';", 'FilePicker.pickFiles()', 'SharePlus.instance', 'file.readAsBytes()', 'file.readAsByteStream()', 'files.saveFile()', 'getIt<TransferFiles>()', 'getIt<ExportEncoder>()', 'repo.parseLocalFile()', 'repo.analyzeImportWithAi()', 'repo.exportPortfolio()']) {
  assert.throws(()=>checkUi(transferView,sample));
}
checkUi(transferView,'bloc.add(const FileExportCancelled());');
const riskView='lib/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart';
for (const sample of ['class RiskCerradoCubit {}', 'final String notesStatus;', 'repo.readLocalNotes()', 'repo.readConfirmed(owner)', 'repo.saveNotes()', 'cubit.saveDraft(notes)', 'computeCerradoContribution()', 'mergeCerradoNotes()', 'class RemoteCerradoNotes {}']) {
  assert.throws(()=>checkUi(riskView,sample));
}
checkUi(riskView,'bloc.add(const CerradoSaveRequested());');
const marketUI='lib/features/market_news/presentation/';
for (const sample of ['repo.fetchCandles()', 'repo.fetchNews()', 'repo.searchSymbols()', 'repo.getInvestorFlow()', 'repo.getTreasurySnapshot()', 'class MarketIntelligenceCubit {}']) {
  assert.throws(()=>checkUi(marketUI+'pages/live_market_page.dart',sample));
}
assert.throws(()=>checkUi(marketUI+'bloc/live_market_bloc.dart','final MarketQuotesRepository quotes;'));
checkUi(marketUI+'bloc/market_indices_bloc.dart','quotes.fetchQuotes(symbols);');
const exploreView='lib/features/explore_fire_tax/presentation/pages/explore_page.dart';
for (const sample of ['class ExploreCubit {}','repo.fetchCatalog()', 'repo.fetchAssetProfile(ticker)', 'repo.getCvmFinancials(ticker)']) {
  assert.throws(()=>checkUi(exploreView,sample));
}
checkUi(exploreView,'comparison.add(ComparisonToggled(ticker));');
const incomeView='lib/features/dividends/presentation/pages/dividends_ledger_page.dart';
for (const sample of ['repo.fetchCorporateEvents([])', 'service.quantityHeldOnDate()', 'reconcileIncome()', 'consolidatedTransactions()', 'summary?.incomeBook?.complete', 'returnReport.incomeEvidence', 'class DividendsLedgerCubit {}']) {
  assert.throws(()=>checkUi(incomeView,sample));
}
checkUi(incomeView,'final coverage = state.coverage;');
const view='lib/features/example/presentation/view.dart';
for (const expression of ['GoogleFonts.ibmPlexSans()', 'Color(0xff123456)', 'FirebaseFirestore.instance', `ref.collection('transactions')`]) {
  assert.throws(()=>checkUi(view,expression));
}
for (const [file,source] of files) checkUi(file,source);

// The report boundary is immutable and typed. Counts and BRL adjustments
// are legitimate dictionaries. JSON adapters belong to data/models.
function checkReportTypes(file, source) {
  const code = source.replace(/\/\*[\s\S]*?\*\//g,'').replace(/^\s*\/\/.*$/gm,'');
  if (file === 'lib/features/portfolio/domain/entities/portfolio_snapshot.dart') {
    for (const [field,type] of [['returnReport','ReturnReport'],['incomeBook','IncomeBook'],['fire','FireReference']]) {
      assert.match(code,new RegExp('\\bfinal\\s+'+type+'\\?\\s+'+field+'\\s*;'),file+' deve tipar '+field);
    }
  }
  if (/^lib\/features\/portfolio\/domain\/entities\/(?:portfolio_reports|management_report|risk_report|income_report|fire_reference|fire_goal)\.dart$/.test(file)) {
    assert.doesNotMatch(code,/\bdynamic\b|\bMap\b(?!\s*<\s*String\s*,\s*(?:double|int)\s*>)/,
      file+' deve receber relatórios tipados');
  }
}
const reportEntity='lib/features/portfolio/domain/entities/income_report.dart';
for (const raw of ['Map? data;', 'Map<String, dynamic> row;', 'List<Map<String, Object?>> rows;', 'dynamic data;']) {
  assert.throws(()=>checkReportTypes(reportEntity,raw));
}
checkReportTypes(reportEntity,'final Map<String, int> counts;');
for (const [file,source] of files) checkReportTypes(file,source);
