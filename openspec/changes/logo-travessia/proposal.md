# Logotipo Travessia

## Por quê

O logotipo atual é um quadrado com gradiente violeta e uma linha branca em forma de montanha. Ele tem três problemas:

1. É o único lugar do produto com gradiente, e a especificação precisa de uma regra só para isso.
2. A montanha é o grafismo que a identidade recusa ("sem curvas de nível, relevo ou montanha").
3. Não conta a história do nome. O alfinete, que é o protagonista da ilustração de entrada, vira um ponto claro sem significado.

Além disso, o ícone do iOS, os ícones da Web e o `favicon.png` ainda são o logotipo padrão do Flutter. Só o Android tinha a marca.

## O que muda (decisão do responsável em 29/12/2026: caminho "Travessia", entre cinco estudados)

1. **Símbolo novo.** A linha sobe, o alfinete rosa marca a compra, o preço cai e a linha termina acima do topo antigo, tracejado. No maior tamanho, o vale atravessado ganha a hachura dos gráficos. O símbolo fica direto sobre a superfície, sem quadrado e sem gradiente.
2. **Quatro pesos ópticos.** O traço engrossa quando o tamanho diminui: micro, pequeno, padrão e vitrine. `CntBrandMark` escolhe pelo tamanho.
3. **Cores do tema.** Linha em `primary`, alfinete em `pin`, topo antigo em `textPrimary` esmaecido. Um rosa próprio só para o fundo claro.
4. **Movimento.** A mesma duração de hoje (36 quadros, 1,2 s) e a mesma curva, com a ordem da história: sobe, marca, cai, espera, passa do topo.
5. **Ícones em todas as plataformas.** Android adaptativo, monocromático e antigo; conjunto do iOS; ícones e favicon da Web.
6. **Catálogo e documentos.** A página de `CntBrandMark` e a de Marca em Fundamentos mostram os pesos e as superfícies. A definição completa fica em `docs/design-system/marca/README.md`, com os SVG de origem.

## O que não muda

A ilustração `CntPinChart`, os recortes `CntPinArt`, `CntPin` e `CntEndDot`. O nome do produto e sua tipografia. Tamanhos e posições da marca nas telas. `design-tokens.json`: nenhuma classe publicada do tema muda. Cores de fundo da abertura e do manifesto. Rotas, contratos e cálculos.

## Impacto

- `lib/core/widgets/cnt_primitives.dart` (`CntBrandMark` e o pintor), `lib/core/theme/cnt_theme.dart` (saem `brandGradStart`, `brandGradEnd` e `brandPeakDot`; entra `brandPinOnLight`).
- `web/index.html` (abertura), `web/favicon.svg`, `web/favicon.png`, `web/icons/*`, `assets/branding/favicon.svg`.
- `android/app/src/main/res/drawable/ic_launcher_*.xml`, `ic_splash_brand.xml`, `mipmap-*/ic_launcher.png`.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png`.
- Catálogo: `brand_stories.dart`, `foundations.dart`.
- Testes que contam os traços da marca: `boot_identity_test.dart`, `loading_host_test.dart`.
- Imagens de referência de toda prancha com a marca, geradas no Linux do CI.
- Especificações `app-branding-and-splash` e `shell-and-design-system`.
- `AGENTS.md`, `.agents/rules/03` e `08`, `docs/design-system/componentes.md`, `tokens.md`, `pendencias.md`.
