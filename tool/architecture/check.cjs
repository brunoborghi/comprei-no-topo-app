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

function scan(files) {
  const names = new Set(files.map(([file])=>file));
  const findings = new Set(), pairs = new Set();
  function info(file) {
    const [,area,name,layer] = file.split('/');
    return area==='features' ? {feature:name,layer} : {layer:area};
  }
  for (const [file,source] of files) {
    const from = info(file);
    for(const directive of source.matchAll(/^\s*(?:import|export)\s+([^;]+);/gm)) {
      for (const [,uri] of directive[1].matchAll(/['"]([^'"]+)['"]/g)) {
        const self = 'package:comprei_no_topo_app/';
        const dest = uri.startsWith(self) ? 'lib/'+uri.slice(self.length) :
          uri.includes(':') ? null : path.posix.join(path.posix.dirname(file),uri);
        const note = name => findings.add(name+' | '+file+' -> '+(dest||uri));
        if (!dest) {
          if (from.layer==='domain' && /^package:(flutter|material_ui|firebase_[^/]+|cloud_firestore|dio|shared_preferences)\//.test(uri)) note('domain-sdk');
          if (from.layer==='presentation' && /^package:(dio|shared_preferences|cloud_firestore|firebase_[^/]+)\//.test(uri)) note('ui-sdk');
          continue;
        }
        if (!names.has(dest)) note('unresolved');
        const to = info(dest);
        if (from.layer==='core' && !file.startsWith('lib/core/di/') && to.feature) note('core');
        if (from.layer==='domain' && ['presentation','data'].includes(to.layer)) note('domain');
        if (from.layer==='presentation' && to.layer==='data') note('ui-data');
        if (from.feature && to.feature && from.feature!==to.feature) {
          if (from.layer==='presentation' && to.layer==='presentation') note('cross-ui');
          const [a,b]=[from.feature,to.feature].sort();
          pairs.add(from.feature+'>'+to.feature);
          if (pairs.has(a+'>'+b) && pairs.has(b+'>'+a)) findings.add('cycle | '+a+' <-> '+b);
        }
      }
    }
  }
  return [...findings].sort();
}
assert.equal(scan([['lib/features/example/presentation/view.dart',"import 'package:dio/dio.dart';"]]).length,1);
const files = sources('lib','.dart');
assert.ok(files.some(([p])=>p.startsWith('lib/features/')));

const current = scan(files);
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
  if (!/^lib\/features\/[^/]+\/presentation\//.test(file)) return;
  assert.doesNotMatch(code,/\bGoogleFonts\s*\./,file+' deve usar a tipografia do tema');
  assert.doesNotMatch(code,/\bColor\s*\(\s*0x[0-9a-f]+/i,file+' deve usar a paleta do tema');
}
const view='lib/features/example/presentation/view.dart';
for (const expression of ['GoogleFonts.ibmPlexSans()', 'Color(0xff123456)', 'FirebaseFirestore.instance', `ref.collection('transactions')`]) {
  assert.throws(()=>checkUi(view,expression));
}
for (const [file,source] of files) checkUi(file,source);
