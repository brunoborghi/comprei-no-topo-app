'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const {check, missing, repository, enumValues, blocFiles} = require('./check.cjs');
const {outputs, stale, paths} = require('./generate.cjs');

const real = repository();
/// O repositório de verdade com uma alteração. Só o que muda é copiado.
function changed(change) {
  const input = {
    ...real, catalog: structuredClone(real.catalog), coverage: structuredClone(real.coverage),
    baseline: structuredClone(real.baseline), lib: new Map(real.lib), kotlin: new Map(real.kotlin),
    tests: new Map(real.tests), changes: [...real.changes],
    builds: {...real.builds, workflows: new Map(real.builds.workflows)}, late: [], open: {planned: true, pending: true},
  };
  change(input);
  return check(input);
}
const event = (input, name) => input.catalog.events.find(item => item.name === name);
function fails(findings, rule, ...texts) {
  assert.ok(findings.length, 'nenhum achado');
  assert.deepEqual(findings.filter(line => !line.startsWith(rule + ' ')), []);
  for (const text of texts) assert.ok(findings.some(line => line.includes(text)), `${text} em ${findings.join('\n')}`);
}
const view = 'lib/features/example/presentation/view.dart';

test('o repositório passa', () => assert.deepEqual(check(real), []));

test('V1: limites e nomes do GA4', () => {
  fails(changed(input => {
    for (let i = 0; i < 26; i++) input.catalog.params['p' + i] = {type: 'bool'};
    event(input, 'logout').params = Array.from({length: 26}, (_, i) => 'p' + i);
  }), 'V1', 'logout: mais de 25');
  for (const name of ['Logout', 'ga_logout', '1logout', 'l'.repeat(41)])
    fails(changed(input => input.catalog.events.push({...event(input, 'logout'), name})), 'V1', name);
  // Recusado em qualquer situação, antes de alguém escrever o código.
  for (const status of ['planned', 'active', 'retired']) {
    const findings = changed(input => input.catalog.events.push({...event(input, 'logout'), name: 'app_exception', status}));
    assert.ok(findings.includes('V1 evento app_exception: nome reservado pelo GA4'), status);
  }
  fails(changed(input => { input.catalog.params.session_id = {type: 'id'}; }), 'V1', 'parâmetro session_id: nome reservado');
  fails(changed(input => { input.catalog.params._origin = {type: 'id'}; }), 'V1', 'parâmetro _origin: prefixo reservado');
  fails(changed(input => { input.catalog.userProperties[0].name = 'first_open_time'; }), 'V1', 'propriedade first_open_time: nome reservado');
});

test('V2: parâmetro desconhecido, proibido ou de tipo aberto', () => {
  fails(changed(input => { input.catalog.params.amount = {type: 'int'}; }), 'V2', 'amount: nome proibido', 'int é só para');
  fails(changed(input => { input.catalog.params.note = {type: 'string'}; }), 'V2', 'tipo string');
  fails(changed(input => event(input, 'logout').params.push('mood')), 'V2', 'mood não está em params');
  fails(changed(input => event(input, 'surface_open').params.push('kind')), 'V2', 'falta a lista de kind');
  fails(changed(input => {
    event(input, 'logout').params = ['value'];
    event(input, 'logout').values = {value: 'id'};
  }), 'V2', 'value é só dos eventos _change');
});

test('V3: dimensões, métricas e propriedades', () => {
  // O catálogo cresce: o teste conta a partir do que ele tem.
  const dimensions = Object.values(real.catalog.params).filter(param => param.dimension).length;
  const over = real.catalog.limits.eventDimensions + 1;
  fails(changed(input => {
    for (let i = dimensions; i < over; i++) input.catalog.params['flag_' + i] = {type: 'bool', dimension: true};
  }), 'V3', over + ' dimensões');
  fails(changed(input => { input.catalog.limits.eventMetrics = 1; }), 'V3', '2 métricas');
  fails(changed(input => { input.catalog.limits.userProperties = 15; }), 'V3', '16 propriedades');
});

test('V4: rota, destino ou aba sem tela', () => {
  const router = 'lib/app/router/app_router.dart';
  fails(changed(input => input.lib.set(router, input.lib.get(router) + "\nfinal x = GoRoute(path: '/nova', name: 'nova');")), 'V4', 'a rota nova');
  fails(changed(input => { input.catalog.screens = input.catalog.screens.filter(({screen}) => screen !== 'fire'); }), 'V4', 'AppDestination.fire');
  fails(changed(input => input.catalog.screens.find(({screen}) => screen === 'travessia').tabs.pop()), 'V4', 'retrospectiva (JourneyTab)');
  fails(changed(input => input.lib.delete('lib/features/journey/presentation/models/journey_tabs.dart')), 'V4', 'JourneyTab não foi encontrado');
});

test('V5: arquivo gerado para trás', () => {
  const catalog = structuredClone(real.catalog), written = outputs(real.catalog);
  assert.deepEqual(stale(catalog, file => written[file]), []);
  catalog.events.find(({name}) => name === 'logout').name = 'sign_out';
  const late = stale(catalog, file => written[file]);
  assert.deepEqual(late, [paths.events]);
  fails(changed(input => { input.late = late; }), 'V5', paths.events);
});

test('V6: SDK e medição fora do lugar', () => {
  for (const name of ['analytics', 'crashlytics'])
    fails(changed(input => input.lib.set(view, `import 'package:firebase_${name}/firebase_${name}.dart';`)), 'V6', view);
  fails(changed(input => input.lib.set(view, "sdk.logEvent(name: 'x');")), 'V6', 'logEvent');
  const domain = 'lib/features/example/domain/service.dart';
  for (const uri of ['package:comprei_no_topo_app/core/analytics/cnt_event.dart', '../../../core/analytics/cnt_event.dart'])
    fails(changed(input => input.lib.set(domain, `import '${uri}';`)), 'V6', domain);
  assert.deepEqual(changed(input => input.lib.set('lib/core/analytics/data/sink.dart',
    "import 'package:firebase_analytics/firebase_analytics.dart';\nfinal x = sdk.logEvent(name: 'x');")), []);
});

test('V7: Bloc ou Cubit sem decisão', () => {
  const bloc = 'lib/features/example/presentation/bloc/example.dart';
  const add = input => input.lib.set(bloc, 'final class ExampleCubit\n    extends Cubit<int> {}');
  const entry = value => changed(input => { add(input); input.coverage[bloc] = value; });
  fails(changed(add), 'V7', bloc);
  fails(entry({status: 'measured', events: []}), 'V7', 'por quais eventos');
  fails(entry({status: 'measured', events: ['inventado']}), 'V7', 'inventado');
  fails(entry({status: 'exempt', reason: ' '}), 'V7', 'qual motivo');
  fails(entry({status: 'pending', wave: 2}), 'V7', 'sem decisão');
  fails(changed(input => { input.coverage[bloc] = {status: 'pending', wave: 3}; }), 'V7', 'não tem Bloc');
  fails(changed(input => { input.open.pending = false; }), 'V7', 'sem decisão (pending)');
  assert.deepEqual(entry({status: 'measured', events: ['logout']}), []);
});

test('V8: evento ativo sem uso ou sem teste', () => {
  const active = (name, lib, proof, native) => changed(input => {
    event(input, name).status = 'active';
    if (lib) input.lib.set(view, lib);
    if (native) input.kotlin.set('Widget.kt', native);
    if (proof) input.tests.set('test/x_test.dart', `import '../core/analytics/cnt_event.dart';\n${proof}`);
  });
  fails(active('logout'), 'V8', 'ninguém o envia', 'não tem teste');
  fails(active('logout', '// CntEvents.logout()', "'logout'"), 'V8', 'ninguém o envia');
  fails(active('logout', 'log(CntEvents.logout());'), 'V8', 'não tem teste');
  fails(changed(input => {
    event(input, 'logout').status = 'active';
    input.lib.set(view, 'log(CntEvents.logout());');
    input.tests.set('test/x_test.dart', "find.text('logout');");
  }), 'V8', 'não tem teste');
  assert.deepEqual(active('logout', 'log(CntEvents.logout());', "expect(name, 'logout');"), []);
  assert.deepEqual(active('chart_style_change', 'track: .option(.chartStyle)', 'CntOption.chartStyle'), []);
  assert.deepEqual(active('widget_added', null, "'widget_added'", 'log(WidgetEvents.WIDGET_ADDED)'), []);
  assert.deepEqual(active('notice_sent'), []);
  fails(changed(input => { input.open.planned = false; }), 'V8', 'logout continua planejado');
});

test('V9: confirmação ou aba sem medição fora da linha de base', () => {
  for (const code of ['surface: CntSurface.confirm', 'surface: .confirm'])
    fails(changed(input => input.lib.set(view, code)), 'V9', 'CntSurface.confirm: 1 usos');
  for (const code of ['track: CntTrack.none', 'track: .none'])
    fails(changed(input => input.lib.set(view, code)), 'V9', 'CntTrack.none: 1 usos');
  assert.deepEqual(changed(input => {
    input.lib.set(view, 'surface: CntSurface.confirm');
    input.baseline['CntSurface.confirm'] = 1;
  }), []);
});

test('V10: proposta sem medição', () => {
  const proposal = text => changed(input => input.changes.push(['nova', text]));
  fails(proposal(null), 'V10', 'nova');
  fails(proposal('# Nova\n\n## Por quê\n\n- x'), 'V10', 'não tem a seção');
  fails(proposal('## Medição\n\nDepois.\n\n## Impacto\n\n- x'), 'V10', 'não lista eventos');
  fails(proposal('## Medição\n\nSem medição nova:\n\n## Impacto'), 'V10', 'não lista eventos');
  assert.deepEqual(proposal('## Medição\n\nSem medição nova: nenhuma tela ou ação muda.'), []);
  assert.deepEqual(proposal('## Medição\n\n**Sem medição nova:** só contrato.\n\n## Impacto'), []);
  assert.deepEqual(proposal('## Medição\n\n- `logout`, sem parâmetros.'), []);
});

test('V11: evento que sumiu do catálogo', () => {
  fails(changed(input => { input.catalog.events = input.catalog.events.filter(({name}) => name !== 'logout'); }), 'V11', 'logout');
  assert.deepEqual(changed(input => { event(input, 'logout').status = 'retired'; }), []);
});

test('V12: medição ligada fora dos builds de produção', () => {
  const workflow = (file, edit) => changed(input =>
    input.builds.workflows.set(file, edit(input.builds.workflows.get(file) ?? '')));
  fails(workflow('ci-pr.yml', source => source + '\n        run: flutter build web --dart-define=ANALYTICS=on\n'), 'V12', 'ci-pr.yml liga');
  fails(workflow('ci-pr.yml', source => source + '\n          ANALYTICS: on\n'), 'V12', 'ci-pr.yml liga');
  fails(workflow('novo.yml', () => 'run: flutter build apk --dart-define=ANALYTICS=on'), 'V12', 'novo.yml liga');
  for (const file of ['deploy-web-render.yml', 'build-android-apk.yml'])
    fails(workflow(file, source => source.replace('ANALYTICS=on', '')), 'V12', `${file} não passa`);
  fails(changed(input => { input.builds.simulation = 'void main() {}'; }), 'V12', 'ux_sim');
  fails(changed(input => { input.builds.widgetbook = 'await configureDependencies();'; }), 'V12', 'widgetbook/main.dart');
});

test('evento retirado e de servidor não geram código no app', () => {
  const catalog = structuredClone(real.catalog);
  assert.match(outputs(catalog)[paths.events], /CntEvent logout\(/);
  catalog.events.find(({name}) => name === 'logout').status = 'retired';
  const files = outputs(catalog);
  assert.doesNotMatch(files[paths.events], /CntEvent logout\(|notice_sent|widget_added/);
  assert.deepEqual(JSON.parse(files[paths.server]).events.map(({name}) => name),
    ['notice_sent', 'server_job_completed', 'server_job_failed']);
});

test('--console lista só o que falta registrar', () => {
  const left = missing(real.catalog, {dimensions: ['area'], metrics: ['duration_ms'], userProperties: []});
  const dimensions = Object.values(real.catalog.params).filter(param => param.dimension).length;
  assert.equal(left.dimensions.length, dimensions - 1);
  assert.ok(!left.dimensions.includes('area'));
  assert.deepEqual(left.metrics, ['query_length']);
  assert.equal(left.userProperties.length, 16);
});

test('leitura de enums e de Blocs', () => {
  const source = "enum Tab {\n  /// Uma, com {chave}.\n  a('x, y', [1, 2]),\n  b.of('z');\n\n  const Tab(this.id);\n}";
  assert.deepEqual(enumValues(source, 'Tab').map(({name}) => name), ['a', 'b']);
  assert.equal(enumValues(source, 'Ta'), null);
  assert.deepEqual(blocFiles(new Map([['lib/a.dart', 'class A extends ArrangeCubit {}'], ['lib/b.dart', '// class B extends Cubit<int>'],
    ['lib/widgetbook/c.dart', 'class C extends Cubit<int> {}']])), ['lib/a.dart']);
});
