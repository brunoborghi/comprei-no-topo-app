'use strict';
// Leva o contrato visual ao widget Android, que não tem o tema do Flutter.
//
//   node tool/design/widget_tokens.cjs            confere
//   node tool/design/widget_tokens.cjs --update   grava os dois arquivos
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '../..');
const tokens = JSON.parse(fs.readFileSync(path.join(root, 'openspec/contracts/design-tokens.json'), 'utf8'));
const main = 'android/app/src/main/';
const note = 'Gerado por tool/design/widget_tokens.cjs a partir de openspec/contracts/design-tokens.json. Não editar.';

const roles = ['textPrimary', 'textSecondary', 'textTertiary', 'primary', 'positive', 'negative', 'warning',
  'pin', 'pinHalo', 'topLevel', 'borderFaint'];
const themes = ['dark', 'light', 'darkHighContrast', 'lightHighContrast'];
const styles = ['hero', 'label', 'labelStrong', 'caption', 'overline', 'axis'];

function argb(value) {
  const hex = /^#([0-9A-F]{6})$/i.exec(value);
  if (hex) return 'FF' + hex[1].toUpperCase();
  const [, r, g, b, a] = /^rgba\((\d+), (\d+), (\d+), ([\d.]+)\)$/.exec(value) || assert.fail('Cor desconhecida: ' + value);
  return [Math.round(Number(a) * 255), r, g, b].map(n => Number(n).toString(16).padStart(2, '0')).join('').toUpperCase();
}
const upper = name => name[0].toUpperCase() + name.slice(1);
const snake = name => name.replace(/[A-Z]/g, c => '_' + c.toLowerCase());
const number = value => value + 'f';

function kotlin() {
  const { hero } = tokens.typography;
  return `// ${note}
package com.compreinotopo.comprei_no_topo_app.widget

internal class WidgetColours(
${roles.map(role => `    val ${role}: Int,`).join('\n')}
)

internal class WidgetStyle(val size: Float, val weight: Int, val spacing: Float)

internal object WidgetTokens {
${themes.map(theme => `    val ${theme} = WidgetColours(
${roles.map(role => `        ${role} = 0x${argb(tokens.color[theme][role])}.toInt(),`).join('\n')}
    )`).join('\n')}

${styles.map(name => {
    const style = tokens.typography[name];
    return `    val ${name} = WidgetStyle(${number(style.sizeCompact)}, ${style.weight}, ${number(style.letterSpacing)})`;
  }).join('\n')}
    const val HERO_LARGEST = ${number(hero.size)}
    const val HERO_AXES = "'wght' ${hero.weight}, 'wdth' ${hero.variations.wdth}, 'opsz' ${hero.sizeCompact}"

${['x1', 'x1_5', 'x2', 'x3', 'x4'].map(key => `    const val SPACE_${key.toUpperCase()} = ${number(tokens.space[key])}`).join('\n')}
    const val HAIRLINE = ${number(tokens.stroke.hairline)}
    const val LINE = ${number(tokens.chart.mark?.linePrimary ?? find('linePrimary'))}
    const val PIN = ${number(tokens.size.pin)}
    const val PIN_HALO = ${number(tokens.size.pinHalo)}
    const val END_DOT = ${number(tokens.size.endDot)}
    const val MARK = ${number(tokens.size.iconMd)}
    const val ICON = ${number(tokens.size.iconXs)}
    const val ICON_STROKE = ${number(tokens.stroke.icon)}
}
`;
}
function find(key, node = tokens.chart) {
  for (const [name, value] of Object.entries(node)) {
    if (name === key) return value;
    const inner = value && typeof value === 'object' ? find(key, value) : undefined;
    if (inner !== undefined) return inner;
  }
  return undefined;
}

function colours() {
  const rows = themes.flatMap(theme => ['canvas', 'borderSubtle'].map(role =>
    `    <color name="widget${snake(upper(theme))}${snake(upper(role))}">#${argb(tokens.color[theme][role])}</color>`));
  return `<?xml version="1.0" encoding="utf-8"?>
<!-- ${note} -->
<resources>
${rows.join('\n')}
</resources>
`;
}

const files = {
  [main + 'kotlin/com/compreinotopo/comprei_no_topo_app/widget/WidgetTokens.kt']: kotlin(),
  [main + 'res/values/widget_colours.xml']: colours(),
};
for (const [file, text] of Object.entries(files)) {
  assert.ok(!/undefined|NaN/.test(text), file + ' tem token ausente');
  if (process.argv[2] === '--update') fs.writeFileSync(path.join(root, file), text);
  else assert.equal(fs.readFileSync(path.join(root, file), 'utf8').replaceAll('\r\n', '\n'), text,
    file + ' ficou para trás. Rode: node tool/design/widget_tokens.cjs --update');
}
console.log('Tokens do widget em dia');
