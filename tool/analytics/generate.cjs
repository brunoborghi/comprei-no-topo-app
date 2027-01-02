'use strict';
// Gera do catálogo os eventos do app (Dart), os do widget (Kotlin) e a lista que
// a API copia para os testes dela.
//
//   node tool/analytics/generate.cjs            confere
//   node tool/analytics/generate.cjs --update   grava os arquivos
//
// `--update` também acrescenta os eventos novos a `events`, em baseline.json. Ele
// nunca tira um nome de lá: é assim que a regra V11 percebe um evento que sumiu.
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '../..');
const contract = 'openspec/contracts/analytics-events.json';
const baselineFile = 'tool/analytics/baseline.json';
const paths = {
  events: 'lib/core/analytics/cnt_events.g.dart',
  screens: 'lib/core/analytics/cnt_screens.g.dart',
  kotlin: 'android/app/src/main/kotlin/com/compreinotopo/comprei_no_topo_app/widget/WidgetEvents.kt',
  server: 'tool/analytics/server-events.json',
};
const note = `Gerado por tool/analytics/generate.cjs a partir de ${contract}. Não editar.`;
const read = file => fs.readFileSync(path.join(root, file), 'utf8').replaceAll('\r\n', '\n');

const words = text => String(text).split(/[^A-Za-z0-9]+/).filter(Boolean);
const upper = text => text[0].toUpperCase() + text.slice(1);
const pascal = text => words(text).map(upper).join('');
const camel = text => pascal(text).replace(/^./, c => c.toLowerCase());
/// "chart_style_change" → "chart_style": o nome do controle.
const control = name => name.replace(/_change$/, '');
/// Os eventos de um controle, com `value` como único parâmetro (T8).
const isControl = event => /_change$/.test(event.name) && event.params.length === 1 && event.params[0] === 'value';

// Palavras que não servem de nome num enum Dart.
const taken = new Set(['assert', 'break', 'case', 'catch', 'class', 'const', 'continue', 'default', 'do', 'else', 'enum',
  'extends', 'false', 'final', 'finally', 'for', 'if', 'in', 'is', 'new', 'null', 'rethrow', 'return', 'super', 'switch',
  'this', 'throw', 'true', 'try', 'var', 'void', 'while', 'with', 'id', 'index', 'values', 'name', 'hashCode']);
function member(value) {
  const name = camel(value);
  return /^\d/.test(name) || taken.has(name) ? 'v' + upper(name) : name;
}
const quote = text => `'${String(text).replaceAll('\\', '\\\\').replaceAll("'", "\\'").replaceAll('$', '\\$')}'`;

/// Os valores de um parâmetro num evento. Nulo quando a lista é aberta.
function valuesOf(catalog, event, name) {
  const own = event.values?.[name];
  if (own) return Array.isArray(own) ? own : null;
  const {values} = catalog.params[name] ?? {};
  return Array.isArray(values) ? values : null;
}
const typeNames = {op: 'TxOp', tx_type: 'TransactionTypeTag', items_bucket: 'CntBucket'};
/// O tipo Dart de um parâmetro num evento.
function typeOf(catalog, event, name) {
  const {type, values} = catalog.params[name];
  if (values === 'screens') return 'CntScreen';
  if (values === 'surfaces') return 'CntSurface';
  if (type === 'bool' || type === 'int') return type;
  if (Array.isArray(event.values?.[name])) return pascal(name === 'value' ? control(event.name) : event.name) + pascal(name);
  if (Array.isArray(values)) return typeNames[name] ?? pascal(name) + 'Tag';
  return 'String';
}

function dartEnum(name, values) {
  const names = values.map(member);
  assert.equal(new Set(names).size, names.length, name + ' tem nomes repetidos');
  return `enum ${name} {
${values.map((value, i) => `  ${names[i]}(${quote(value)})`).join(',\n')};

  const ${name}(this.id);
  final String id;
}
`;
}

function dartEvents(catalog) {
  const app = catalog.events.filter(event => event.origin === 'app' && event.status !== 'retired');
  const enums = new Map();
  for (const event of app) for (const name of event.params) {
    const type = typeOf(catalog, event, name), values = valuesOf(catalog, event, name);
    if (!values || ['String', 'bool', 'int'].includes(type)) continue;
    if (enums.has(type)) assert.deepEqual(enums.get(type), values, type + ' tem duas listas');
    enums.set(type, values);
  }
  const convert = (event, name) => {
    const variable = camel(name), type = typeOf(catalog, event, name);
    const optional = event.optional?.includes(name);
    switch (catalog.params[name].type) {
      case 'ticker': return `?_ticker(${variable})`;
      case 'domain': return `?_domain(${variable})`;
      case 'bool': return optional ? `?${variable}?.toString()` : `${variable}.toString()`;
      case 'int': return optional ? `?${variable}` : variable;
      default:
        if (type === 'String') return `?_id(${variable})`;
        return optional ? `?${variable}?.id` : `${variable}.id`;
    }
  };
  const methods = app.map(event => {
    const args = event.params.map(name => {
      const type = typeOf(catalog, event, name);
      return event.optional?.includes(name) ? `${type}? ${camel(name)}` : `required ${type} ${camel(name)}`;
    });
    const head = `  /// ${event.when}${/[.!?]$/.test(event.when) ? '' : '.'}\n  static CntEvent ${camel(event.name)}(`;
    if (!args.length) return `${head}) => const CntEvent._(${quote(event.name)}, {});\n`;
    return `${head}{\n${args.map(arg => `    ${arg},`).join('\n')}\n  }) => CntEvent._(${quote(event.name)}, {
${event.params.map(name => `    ${quote(name)}: ${convert(event, name)},`).join('\n')}\n  });\n`;
  });
  return `// ${note}
// dart format off
part of 'cnt_event.dart';

/// Os eventos do catálogo que o app envia. Não há outro jeito de criar um.
abstract final class CntEvents {
  /// Abre uma marca de tempo no observador. Não é enviado.
  static CntEvent markStart(String key) => CntEvent._mark(key);

  /// O evento de um controle local, com o valor escolhido. Valor fora da lista do
  /// catálogo não sai do aparelho.
  static CntEvent optionChange(CntOption option, String value) {
    final known = option.accepted == null || option.accepted!.contains(value);
    assert(known, '$value não está no catálogo de \${option.event}');
    return CntEvent._(option.event, {if (known) 'value': ?_id(value)});
  }

${methods.join('\n')}}

/// As propriedades do usuário do catálogo, com os valores aceitos.
enum CntUserProperty {
${catalog.userProperties.map(({name, values}) => `  ${member(name)}(${quote(name)}, {${values.map(quote).join(', ')}})`).join(',\n')};

  const CntUserProperty(this.id, this.accepted);
  final String id;
  final Set<String> accepted;
}

${[...enums].map(([name, values]) => dartEnum(name, values)).join('\n')}
// O que não tem a forma do tipo fica fora do evento: o nome de um produto sem
// código, por exemplo, não é um ticker.
final _tickerShape = RegExp(r'^[A-Z0-9.\\-=^]{1,20}$');
String? _ticker(String? value) {
  final code = value?.trim().toUpperCase();
  return code != null && _tickerShape.hasMatch(code) ? code : null;
}

final _domainShape = RegExp(r'^[a-z0-9-]+(\\.[a-z0-9-]+)+$');
String? _domain(String? value) {
  final host = value?.trim().toLowerCase();
  return host != null && host.length <= ${catalog.limits.paramValue} && _domainShape.hasMatch(host) ? host : null;
}

String? _id(String? value) => value == null || value.isEmpty
    ? null
    : value.length > ${catalog.limits.paramValue}
    ? value.substring(0, ${catalog.limits.paramValue})
    : value;
`;
}

function dartScreens(catalog) {
  const list = values => `{${values.map(quote).join(', ')}}`;
  const view = catalog.screenView;
  const options = catalog.events.filter(event => event.origin === 'app' && event.status !== 'retired' && isControl(event));
  return `// ${note}
// dart format off

/// O evento de tela, enviado por \`Analytics.screen\`.
abstract final class CntScreenView {
  static const event = ${quote(view.name)};
${view.params.map(name => `  static const ${camel(name)} = ${quote(name)};`).join('\n')}
}

/// As telas do catálogo. [id] é o nome enviado.
enum CntScreen {
${catalog.screens.map(({screen, tabs, gated}) => `  ${member(screen)}(${quote(screen)}${tabs.length ? `, tabs: ${list(tabs)}` : ''}${gated ? ', gated: true' : ''})`).join(',\n')};

  const CntScreen(this.id, {this.tabs = const {}, this.gated = false});
  final String id;
  final Set<String> tabs;

  /// O administrador pode desligar a tela.
  final bool gated;

  /// Da rota (\`GoRouterState.name\`) para a tela.
  static const byRoute = <String, CntScreen>{
${catalog.screens.filter(({route}) => route).map(({route, screen}) => `    ${quote(route)}: ${member(screen)},`).join('\n')}
  };

  /// "travessia/topos". Aba fora do catálogo não entra no nome.
  String named([String? tab]) => tabs.contains(tab) ? '$id/$tab' : id;

  /// "fire/indisponivel".
  String get unavailable => '$id/indisponivel';
}

/// As camadas do catálogo.
enum CntSurface {
${catalog.surfaces.map(({id, kind}) => `  ${member(id)}(${quote(id)}${kind === 'layer' ? '' : ', sends: false'})`).join(',\n')};

  const CntSurface(this.id, {this.sends = true});
  final String id;

  /// Falso na confirmação e no Raio-X, que é tela: não enviam \`surface_open\`.
  final bool sends;
}

/// Os controles locais, um evento por controle.
enum CntOption {
${options.map(event => {
    const values = valuesOf(catalog, event, 'value');
    return `  ${member(control(event.name))}(${quote(event.name)}${values ? `, ${list(values)}` : ''})`;
  }).join(',\n')};

  const CntOption(this.event, [this.accepted]);
  final String event;

  /// Nulo quando a lista é aberta, como a de anos.
  final Set<String>? accepted;
}

/// O que a troca de uma aba mede.
sealed class CntTrack {
  const CntTrack();

  /// A aba é o conteúdo da tela: a troca envia \`screen_view\`.
  const factory CntTrack.tab(CntScreen screen) = CntTabTrack;

  /// A troca envia o evento do controle.
  const factory CntTrack.option(CntOption option) = CntOptionTrack;

  /// A aba está na URL: quem mede é o roteador.
  static const CntTrack url = CntUrlTrack();

  /// Não mede. Cada uso conta em tool/analytics/baseline.json.
  static const CntTrack none = CntNoTrack();
}

final class CntTabTrack extends CntTrack {
  const CntTabTrack(this.screen);
  final CntScreen screen;
}

final class CntOptionTrack extends CntTrack {
  const CntOptionTrack(this.option);
  final CntOption option;
}

final class CntUrlTrack extends CntTrack {
  const CntUrlTrack();
}

final class CntNoTrack extends CntTrack {
  const CntNoTrack();
}
`;
}

function kotlin(catalog) {
  const events = catalog.events.filter(event => event.origin === 'android' && event.status !== 'retired');
  const names = [...new Set(events.flatMap(event => event.params))];
  return `// ${note}
package com.compreinotopo.comprei_no_topo_app.widget

internal object WidgetEvents {
${events.map(event => `    /** ${event.when.replace(/\.?$/, '.')} */\n    const val ${event.name.toUpperCase()} = "${event.name}"`).join('\n')}

${names.map(name => `    const val PARAM_${name.toUpperCase()} = "${name}"
    val ${name.toUpperCase()}_VALUES = setOf(${valuesOf(catalog, events.find(event => event.params.includes(name)), name).map(value => `"${value}"`).join(', ')})`).join('\n')}
}
`;
}

function server(catalog) {
  const events = catalog.events.filter(event => event.origin === 'server' && event.status !== 'retired').map(event => ({
    name: event.name, userId: event.userId === true, when: event.when,
    params: Object.fromEntries(event.params.map(name => {
      const {type} = catalog.params[name], values = valuesOf(catalog, event, name);
      return [name, {type, required: !event.optional?.includes(name), ...(values ? {values} : {})}];
    })),
  }));
  return JSON.stringify({note, version: catalog.version, events}, null, 2) + '\n';
}

const outputs = catalog => ({
  [paths.events]: dartEvents(catalog), [paths.screens]: dartScreens(catalog),
  [paths.kotlin]: kotlin(catalog), [paths.server]: server(catalog),
});
/// Arquivos que não correspondem ao catálogo.
function stale(catalog, current = file => fs.existsSync(path.join(root, file)) ? read(file) : null) {
  return Object.entries(outputs(catalog)).filter(([file, text]) => current(file) !== text).map(([file]) => file);
}
module.exports = {outputs, stale, paths, contract, baselineFile, read, root, camel, member, control, isControl};

if (require.main === module) {
  const catalog = JSON.parse(read(contract));
  const baseline = JSON.parse(read(baselineFile));
  const added = catalog.events.map(event => event.name).filter(name => !baseline.events.includes(name));
  if (process.argv.includes('--update')) {
    for (const [file, text] of Object.entries(outputs(catalog))) {
      fs.mkdirSync(path.dirname(path.join(root, file)), {recursive: true});
      fs.writeFileSync(path.join(root, file), text);
    }
    if (added.length) {
      baseline.events.push(...added);
      fs.writeFileSync(path.join(root, baselineFile), JSON.stringify(baseline, null, 2) + '\n');
    }
  } else {
    const late = [...stale(catalog), ...(added.length ? [`${baselineFile} (${added.join(', ')})`] : [])];
    if (late.length) {
      console.error('Fora de dia com o catálogo. Rode node tool/analytics/generate.cjs --update:\n' + late.join('\n'));
      process.exit(1);
    }
  }
  console.log(`Medição gerada do catálogo: ${catalog.events.length} eventos, ${catalog.screens.length} telas, ${catalog.surfaces.length} camadas`);
}
