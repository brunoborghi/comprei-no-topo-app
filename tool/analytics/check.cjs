'use strict';
// Medição de produto: regras V1 a V12 de `design.md`, seção 10, da mudança
// `medicao-de-produto`.
//
//   node tool/analytics/check.cjs             confere
//   node tool/analytics/check.cjs --console   lista o que falta registrar no GA4
const fs = require('node:fs');
const path = require('node:path');
const {stale, paths, contract, baselineFile, read, root, camel, member, control, isControl} = require('./generate.cjs');

// Exceções enquanto `medicao-de-produto` está aberta. A onda 9 as retira.
const openWaves = {planned: true, pending: true};

const types = ['enum', 'ticker', 'id', 'bucket', 'int', 'bool', 'domain'];
const integers = ['duration_ms', 'status_code', 'query_length'];
const forbidden = ['value_brl', 'amount', 'price', 'cost', 'quantity', 'qty', 'balance', 'total', 'email', 'name',
  'query', 'text', 'message', 'uid', 'owner'];
// Trazem um trecho proibido e não levam o dado: o tamanho da busca e a ampliação da letra.
const harmless = new Set(['query_length', 'text_scale']);
// Nomes que o GA4 guarda para si e o SDK recusa.
// https://support.google.com/analytics/answer/13316687
const reserved = new Set(['ad_activeview', 'ad_click', 'ad_exposure', 'ad_impression', 'ad_query', 'ad_reward',
  'adunit_exposure', 'app_background', 'app_clear_data', 'app_exception', 'app_install', 'app_remove', 'app_store_refund',
  'app_store_subscription_cancel', 'app_store_subscription_convert', 'app_store_subscription_renew', 'app_uninstall',
  'app_update', 'app_upgrade', 'click', 'dynamic_link_app_open', 'dynamic_link_app_update', 'dynamic_link_first_open',
  'error', 'file_download', 'first_open', 'first_visit', 'form_start', 'form_submit', 'in_app_purchase',
  'notification_dismiss', 'notification_foreground', 'notification_open', 'notification_receive', 'notification_send',
  'os_update', 'page_view', 'scroll', 'session_start', 'session_start_with_rollout', 'user_engagement',
  'video_progress', 'video_start', 'view_complete', 'view_search_results']);
const reservedParams = new Set(['cid', 'currency', 'customer_id', 'customerid', 'dclid', 'gclid', 'session_id', 'sessionid',
  'sfmc_id', 'sid', 'srsltid', 'uid', 'user_id', 'userid', 'firebase_conversion']);
const reservedProperties = new Set(['cid', 'customer_id', 'customerid', 'first_open_after_install', 'first_open_time',
  'first_visit_time', 'google_allow_ad_personalization_signals', 'last_advertising_id_reset', 'last_deep_link_referrer',
  'last_gclid', 'lifetime_user_engagement', 'non_personalized_ads', 'session_id', 'session_number', 'sessionid', 'sfmc_id',
  'sid', 'uid', 'user_id', 'userid']);

// Os enums que dão nome às abas das telas. `by` diz o que vai no nome enviado.
const tabEnums = [
  {screen: 'bussola', file: 'lib/features/insights/presentation/models/insight_tabs.dart', name: 'InsightTab', by: 'id'},
  {screen: 'travessia', file: 'lib/features/journey/presentation/models/journey_tabs.dart', name: 'JourneyTab', by: 'id'},
  {screen: 'admin', file: 'lib/features/admin/presentation/models/admin_tabs.dart', name: 'AdminTab', by: 'id'},
  {screen: 'noticias', file: 'lib/core/navigation/app_destination.dart', name: 'PanoramaSection', by: 'name'},
  // O Extrato é outra rota.
  {screen: 'proventos', file: 'lib/features/dividends/presentation/pages/dividends_ledger_page.dart', name: '_DividendsSubTab', by: 'name', except: ['extrato']},
  {screen: 'explorar', file: 'lib/features/explore_fire_tax/presentation/pages/explore_page.dart', name: '_ExploreSubTab', by: 'name'},
  {screen: 'risco', file: 'lib/features/risk_cerrado/presentation/risk_cerrado_surfaces.dart', name: 'RiskTab', by: 'name'},
  {screen: 'raio-x', file: 'lib/features/assets/presentation/widgets/security_raiox_pane_body.dart', name: '_RaioXTab', by: 'name'},
];
const routerFile = 'lib/app/router/app_router.dart';
const destinationFile = 'lib/core/navigation/app_destination.dart';
const analytics = 'lib/core/analytics/';
// V12. Só os builds de produção medem.
const production = ['deploy-web-render.yml', 'build-android-apk.yml'];
const simulation = 'tool/ux_sim/main.dart', widgetbook = 'widgetbook/main.dart';

/// Apaga comentários e mantém os textos entre aspas.
function clean(source) {
  return source.replace(
    /'''[\s\S]*?'''|"""[\s\S]*?"""|'(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*"|\/\/.*|\/\*[\s\S]*?\*\//g,
    text => text.startsWith('/') ? ' ' : text);
}

/// Os valores de um enum Dart: o nome e o trecho entre parênteses. Nulo se não existe.
function enumValues(source, name) {
  const code = clean(source);
  const start = new RegExp(`\\benum ${name}\\b[^{]*\\{`).exec(code);
  if (!start) return null;
  const found = [];
  let depth = 0, text = '', quoted = '';
  for (let at = start.index + start[0].length; at < code.length; at++) {
    const char = code[at];
    if (quoted) {
      if (char === '\\') text += code[at++];
      else if (char === quoted) quoted = '';
    } else if (char === "'" || char === '"') quoted = char;
    else if ('([{'.includes(char)) depth++;
    else if (')]}'.includes(char)) depth--;
    if (!quoted && (depth < 0 || (depth === 0 && ',;'.includes(char)))) {
      if (text.trim()) found.push(text.trim());
      if (char !== ',') break;
      text = '';
    } else text += code[at];
  }
  return found.map(item => ({name: /^\w+/.exec(item)[0], args: item.replace(/^\w+/, '')}));
}
const firstText = args => /['"]([^'"]*)['"]/.exec(args)?.[1];

function sources(dir, suffix) {
  const base = path.join(root, dir);
  if (!fs.existsSync(base)) return new Map();
  return new Map(fs.readdirSync(base, {recursive: true}).map(file => `${dir}/${file.replaceAll('\\', '/')}`)
    .filter(file => file.endsWith(suffix)).sort().map(file => [file, read(file)]));
}

const blocClass = /\bclass\s+\w+(?:<[^{]*?>)?\s+extends\s+\w*(?:Bloc|Cubit)\b/;
/// Os arquivos do app com um Bloc ou Cubit. O catálogo de componentes fica de fora.
const blocFiles = lib => [...lib].filter(([file, source]) => !file.startsWith('lib/widgetbook/') &&
  (/_(?:bloc|cubit)\.dart$/.test(file) || blocClass.test(clean(source)))).map(([file]) => file);

const count = (files, pattern) => files.reduce((sum, code) => sum + (code.match(pattern) || []).length, 0);

/// O que está errado, uma linha por achado, começando pelo número da regra.
function check({catalog, lib, kotlin = new Map(), tests = new Map(), coverage, baseline, changes, builds, late = [], open = openWaves}) {
  const findings = [];
  const note = (rule, text) => findings.push(`${rule} ${text}`);
  const {limits, params, events, screens, surfaces, userProperties} = catalog;
  const byName = new Map(events.map(event => [event.name, event]));
  const code = new Map([...lib].map(([file, source]) => [file, clean(source)]));

  // V1. Limites e nomes do GA4.
  const named = (kind, name, max, taken) => {
    if (!/^[a-z][a-z0-9_]*$/.test(name)) note('V1', `${kind} ${name}: use snake_case, começando por letra`);
    if (name.length > max) note('V1', `${kind} ${name}: passa de ${max} caracteres`);
    if (/^(?:_|firebase_|google_|ga_)/.test(name)) note('V1', `${kind} ${name}: prefixo reservado`);
    if (taken.has(name)) note('V1', `${kind} ${name}: nome reservado pelo GA4`);
  };
  if (byName.size > limits.distinctEvents) note('V1', `mais de ${limits.distinctEvents} eventos`);
  if (byName.size < events.length) note('V1', 'evento repetido no catálogo');
  for (const event of events) {
    named('evento', event.name, limits.eventName, reserved);
    if (event.params.length > limits.paramsPerEvent) note('V1', `evento ${event.name}: mais de ${limits.paramsPerEvent} parâmetros`);
    if (!['planned', 'active', 'retired'].includes(event.status)) note('V1', `evento ${event.name}: situação ${event.status}`);
    if (!['app', 'android', 'server'].includes(event.origin)) note('V1', `evento ${event.name}: origem ${event.origin}`);
    for (const key of ['capability', 'since', 'when']) if (!event[key]) note('V1', `evento ${event.name}: falta ${key}`);
  }
  for (const name of Object.keys(params)) named('parâmetro', name, limits.paramName, reservedParams);
  const long = (where, values, max) => values.filter(value => value.length > max)
    .forEach(value => note('V1', `${where}: ${value} passa de ${max} caracteres`));
  for (const {name, values} of userProperties) {
    named('propriedade', name, limits.userPropertyName, reservedProperties);
    long(`propriedade ${name}`, values, limits.userPropertyValue);
  }
  long('tela', screens.flatMap(({screen, tabs}) => [screen, ...tabs.map(tab => `${screen}/${tab}`)]), limits.paramValue);
  long('camada', surfaces.map(({id}) => id), limits.paramValue);

  // V2. Parâmetros conhecidos, de tipo fechado e sem dado pessoal.
  const private_ = name => !harmless.has(name) && forbidden.some(part => name.includes(part));
  for (const [name, {type, values}] of Object.entries(params)) {
    if (private_(name)) note('V2', `parâmetro ${name}: nome proibido`);
    if (!types.includes(type)) note('V2', `parâmetro ${name}: tipo ${type} não existe`);
    if (type === 'int' && !integers.includes(name)) note('V2', `parâmetro ${name}: int é só para ${integers.join(', ')}`);
    if (['enum', 'bucket'].includes(type) && !Array.isArray(values) && !['screens', 'surfaces', 'event'].includes(values))
      note('V2', `parâmetro ${name}: falta a lista de valores`);
    if (Array.isArray(values)) long(`parâmetro ${name}`, values, limits.paramValue);
  }
  for (const {name} of userProperties) if (private_(name)) note('V2', `propriedade ${name}: nome proibido`);
  for (const event of [...events, catalog.screenView]) {
    for (const name of event.params) {
      if (!Object.hasOwn(params, name)) note('V2', `evento ${event.name}: ${name} não está em params`);
      const own = event.values?.[name];
      if (own && own !== 'id' && !(Array.isArray(own) && own.length)) note('V2', `evento ${event.name}: lista de ${name} inválida`);
      if (params[name]?.values === 'event' && !own) note('V2', `evento ${event.name}: falta a lista de ${name}`);
      if (Array.isArray(own)) long(`evento ${event.name}`, own, limits.paramValue);
    }
    for (const name of [...event.optional ?? [], ...Object.keys(event.values ?? {})])
      if (!event.params.includes(name)) note('V2', `evento ${event.name}: ${name} não é parâmetro dele`);
    if (event.params.includes('value') && !event.name.endsWith('_change')) note('V2', `evento ${event.name}: value é só dos eventos _change`);
  }

  // V3. Dimensões, métricas e propriedades.
  const total = key => Object.values(params).filter(param => param[key]).length;
  if (total('dimension') > limits.eventDimensions) note('V3', `${total('dimension')} dimensões, de ${limits.eventDimensions}`);
  if (total('metric') > limits.eventMetrics) note('V3', `${total('metric')} métricas, de ${limits.eventMetrics}`);
  if (userProperties.length > limits.userProperties) note('V3', `${userProperties.length} propriedades, de ${limits.userProperties}`);

  // V4. Rotas e abas com nome de tela.
  const destinations = new Map((enumValues(lib.get(destinationFile) ?? '', 'AppDestination') ?? [])
    .map(({name, args}) => [name, /\bid:\s*'([^']+)'/.exec(args)?.[1]]));
  if (!destinations.size) note('V4', `AppDestination não foi encontrado em ${destinationFile}`);
  const routes = new Set(screens.map(({route}) => route).filter(Boolean));
  for (const [name, id] of destinations) if (!routes.has(id)) note('V4', `AppDestination.${name} (${id}) não está em screens`);
  for (const [, name, text] of (code.get(routerFile) ?? '').matchAll(/\bname:\s*(?:AppDestination\.(\w+)\.id|'([^']+)')/g)) {
    const id = name ? destinations.get(name) : text;
    if (!routes.has(id)) note('V4', `a rota ${id ?? name} não está em screens`);
  }
  for (const {screen, file, name, by, except = []} of tabEnums) {
    const values = enumValues(lib.get(file) ?? '', name);
    if (!values) { note('V4', `${name} não foi encontrado em ${file}. Atualize tabEnums`); continue; }
    const known = screens.find(item => item.screen === screen)?.tabs ?? [];
    for (const value of values) {
      const id = by === 'id' ? firstText(value.args) : value.name;
      if (!except.includes(id) && !known.includes(id)) note('V4', `a aba ${id} (${name}) não está em ${screen}`);
    }
  }

  // V5. Arquivos gerados.
  for (const file of late) note('V5', `${file} ficou para trás. Rode node tool/analytics/generate.cjs --update`);

  // V6. Fronteiras do SDK.
  for (const [file, source] of code) {
    if (!file.startsWith(analytics + 'data/')) {
      if (/['"]package:firebase_(?:analytics|crashlytics)\//.test(source)) note('V6', `${file} importa o SDK de medição`);
      if (/\blogEvent\s*\(/.test(source)) note('V6', `${file} chama logEvent`);
    }
    if (/^lib\/features\/[^/]+\/domain\//.test(file) && /^\s*(?:import|export)\s[^;]*core\/analytics\//m.test(source))
      note('V6', `${file} é domínio e importa a medição`);
  }

  // V7. Todo Bloc e Cubit com decisão.
  const blocs = new Set(blocFiles(lib));
  for (const file of blocs) if (!Object.hasOwn(coverage, file)) note('V7', `${file} não está em tool/analytics/coverage.json`);
  for (const [file, entry] of Object.entries(coverage)) {
    if (!blocs.has(file)) note('V7', `${file} está em coverage.json e não tem Bloc nem Cubit`);
    if (entry.status === 'measured') {
      if (!entry.events?.length) note('V7', `${file} é medido por quais eventos?`);
      for (const name of entry.events ?? []) if (!byName.has(name)) note('V7', `${file} cita ${name}, que não está no catálogo`);
    } else if (entry.status === 'exempt') {
      if (!entry.reason?.trim()) note('V7', `${file} é dispensado por qual motivo?`);
    } else if (entry.status !== 'pending' || !open.pending || !(entry.wave >= 3 && entry.wave <= 8)) {
      note('V7', `${file} está sem decisão (${entry.status})`);
    }
  }

  // V8. Evento ativo com uso e com teste.
  const generated = new Set([paths.events, paths.screens, paths.kotlin]);
  const text = files => [...files].filter(([file]) => !generated.has(file)).map(([, source]) => clean(source)).join('\n');
  const app = text([...lib].filter(([file]) => !file.startsWith('lib/widgetbook/'))), native = text(kotlin);
  // O nome solto só prova algo num teste de medição: 'login' aparece em outros.
  // Os da própria fundação citam um evento qualquer, e também não provam.
  const foundation = /^test\/(?:core\/analytics\/|app\/analytics\/analytics_gate_test)/;
  const proof = text([...tests].filter(([file, source]) =>
    file.endsWith('.kt') || /\bcore\/analytics\//.test(source) && !foundation.test(file)));
  for (const event of events) {
    if (event.status === 'planned' && !open.planned) note('V8', `${event.name} continua planejado`);
    if (event.status !== 'active' || event.origin === 'server') continue;
    const uses = [event.origin === 'android' ? `\\bWidgetEvents\\.${event.name.toUpperCase()}\\b` : `\\bCntEvents\\.${camel(event.name)}\\b`];
    if (isControl(event)) {
      const option = member(control(event.name));
      uses.push(`\\bCntOption\\.${option}\\b`, `\\boption\\(\\s*\\.${option}\\b`);
    }
    const use = new RegExp(uses.join('|'));
    if (!use.test(event.origin === 'android' ? native : app)) note('V8', `${event.name} está ativo e ninguém o envia`);
    if (!use.test(proof) && !new RegExp(`['"]${event.name}['"]`).test(proof)) note('V8', `${event.name} está ativo e não tem teste`);
  }

  // V9. O que se declarou sem medição.
  const written = [...code].filter(([file]) => !file.startsWith(analytics)).map(([, source]) => source);
  for (const [name, pattern] of [
    ['CntSurface.confirm', /\bCntSurface\.confirm\b|\bsurface:\s*\.confirm\b/g],
    ['CntTrack.none', /\bCntTrack\.none\b|\btrack:\s*\.none\b/g],
  ]) {
    const now = count(written, pattern);
    if (now !== baseline[name]) note('V9', `${name}: ${now} usos, e ${baselineFile} diz ${baseline[name]}`);
  }

  // V10. A seção "Medição" de cada proposta.
  for (const [id, proposal] of changes) {
    if (baseline.legacyChanges.includes(id)) continue;
    const section = /^## Medição[ \t]*$([\s\S]*?)(?=^## |(?![\s\S]))/m.exec(proposal ?? '')?.[1];
    if (section === undefined) note('V10', `${id}: proposal.md não tem a seção "## Medição"`);
    else if (!/^\s*(?:[-*]|\d+\.)\s+\S|^\s*\|.*\|/m.test(section) && !/Sem medição nova:[*_ \t]*[^\s*_]/.test(section))
      note('V10', `${id}: a seção "Medição" não lista eventos nem diz "Sem medição nova:" com o motivo`);
  }

  // V11. Evento não some do catálogo.
  for (const name of baseline.events) if (!byName.has(name)) note('V11', `${name} sumiu do catálogo. Use "status": "retired"`);

  // V12. A medição só liga nos builds de produção.
  for (const [file, source] of builds.workflows) {
    const passes = /\bANALYTICS\s*[=:]/.test(source.replace(/^\s*#.*$/gm, ''));
    if (production.includes(file) ? !/--dart-define=ANALYTICS=on\b/.test(source) : passes)
      note('V12', `${file} ${passes ? 'liga a medição e não é de produção' : 'não passa --dart-define=ANALYTICS=on'}`);
  }
  for (const file of production) if (!builds.workflows.has(file)) note('V12', `${file} não foi encontrado`);
  if (!/\bregisterSingleton<Analytics>\(\s*const NoopAnalytics\(\)/.test(clean(builds.simulation)))
    note('V12', `${simulation} não troca a medição por NoopAnalytics`);
  for (const [file, source] of [[widgetbook, builds.widgetbook], ...[...lib].filter(([file]) => file.startsWith('lib/widgetbook/'))])
    if (/\bFirebaseAnalyticsSink\b|\bconfigureDependencies\b|\bFirebase\.initializeApp\b/.test(clean(source)))
      note('V12', `${file} abre o Firebase no catálogo`);
  return findings;
}

/// O que falta registrar em Definições personalizadas do GA4.
function missing(catalog, registered) {
  const left = (names, known) => names.filter(name => !known.includes(name));
  const marked = key => Object.entries(catalog.params).filter(([, param]) => param[key]).map(([name]) => name);
  return {
    dimensions: left(marked('dimension'), registered.dimensions),
    metrics: left(marked('metric'), registered.metrics),
    userProperties: left(catalog.userProperties.map(({name}) => name), registered.userProperties),
  };
}

const json = file => JSON.parse(read(file));
function repository() {
  const catalog = json(contract);
  const changes = fs.readdirSync(path.join(root, 'openspec/changes'), {withFileTypes: true})
    .filter(item => item.isDirectory() && item.name !== 'archive').map(({name}) => {
      const file = `openspec/changes/${name}/proposal.md`;
      return [name, fs.existsSync(path.join(root, file)) ? read(file) : null];
    });
  return {
    catalog, changes, lib: sources('lib', '.dart'), kotlin: sources('android/app/src/main/kotlin', '.kt'),
    tests: new Map([...sources('test', '.dart'), ...sources('android/app/src/test', '.kt')]),
    builds: {
      workflows: new Map(fs.readdirSync(path.join(root, '.github/workflows')).map(file => [file, read(`.github/workflows/${file}`)])),
      simulation: read(simulation), widgetbook: read(widgetbook),
    },
    coverage: json('tool/analytics/coverage.json'), baseline: json(baselineFile), late: stale(catalog),
  };
}
module.exports = {check, missing, repository, enumValues, blocFiles, sources};

if (require.main === module) {
  if (process.argv.includes('--console')) {
    const catalog = json(contract), left = missing(catalog, json('tool/analytics/registered.json'));
    for (const [title, names] of [['Dimensões de evento', left.dimensions], ['Métricas', left.metrics], ['Dimensões de usuário', left.userProperties]]) {
      console.log(`${title} a registrar: ${names.length}`);
      for (const name of names) console.log(`  ${name}${catalog.params[name]?.metric && title === 'Métricas' ? ` (${catalog.params[name].unit})` : ''}`);
    }
  } else {
    const input = repository(), findings = check(input);
    if (findings.length) {
      console.error('Medição de produto:\n' + findings.join('\n'));
      process.exit(1);
    }
    const {events} = input.catalog, planned = events.filter(({status}) => status === 'planned').length;
    console.log(`Medição em dia: ${events.length} eventos (${planned} planejados), ${Object.keys(input.coverage).length} Blocs e Cubits`);
  }
}
