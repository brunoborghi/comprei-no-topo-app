# Marca Travessia no Android: ícone adaptativo e abertura

## Por quê

A mudança `marca-travessia` foi arquivada com a tarefa 11 aberta: "ícone adaptativo do Android, hoje inexistente". O ícone adaptativo existe. `mipmap-anydpi-v26/ic_launcher.xml` aponta para três vetores em `drawable/`, e eles ainda desenham o logotipo antigo, com o quadrado em gradiente violeta.

O Android 8 em diante usa o ícone adaptativo e ignora os PNG de `mipmap-*`, que foram os que a `marca-travessia` trocou. Na prática, quase todo aparelho segue mostrando a marca antiga no lançador. A abertura do Android 12 em diante usa `ic_splash_brand.xml`, que também é a marca antiga.

A especificação `app-branding-and-splash` ficou para trás no mesmo ponto: pede "violet gradient background" no ícone e diz que o logotipo não pode mudar de desenho.

## O que muda

1. **Ícone adaptativo.** `ic_launcher_foreground.xml` desenha a Travessia no peso padrão, a 0,88 dp por unidade da grade de 64. É a mesma proporção dos PNG publicados (símbolo a 79% da área visível), e o ponto mais distante fica a 28 dp do centro, dentro da zona segura de 33 dp. `ic_launcher_background.xml` é `#0E0E12` liso.
2. **Ícone temático.** `ic_launcher_monochrome.xml` traz a linha e o alfinete no peso pequeno, sem o topo antigo, que some quando o sistema pinta tudo de uma cor.
3. **Abertura.** `ic_splash_brand.xml` traz a mesma marca, sem fundo próprio, a 176 dp dentro do vetor de 288 dp.
4. **Especificação.** O requisito do ícone adaptativo deixa de pedir gradiente. O da entrada passa a dizer que o logotipo e a abertura são os da Travessia. Entram dois requisitos: o do logotipo e o dos ícones do iOS e da Web, que a `marca-travessia` implementou sem especificar.
5. **Favicon oficial.** `assets/branding/favicon.svg` fica igual a `web/favicon.svg`. Tinha ficado com o logotipo antigo. A regra 08 deixa de citar `#120E20`.
6. **Catálogo e documentos.** Fundamentos, Marca, mostra os quatro pesos por tamanho. `docs/design-system/marca/` traz a definição do logotipo e os SVG de origem.

## O que não muda

`CntBrandMark`, os testes, a abertura da Web, os PNG dos ícones e as imagens de referência. Nenhuma prancha com imagem de referência muda. `design-tokens.json`, rotas e cálculos.

## Impacto

- `android/app/src/main/res/drawable/ic_launcher_foreground.xml`, `ic_launcher_background.xml`, `ic_launcher_monochrome.xml`, `ic_splash_brand.xml`.
- `assets/branding/favicon.svg`, `.agents/rules/08-ux-motion-logos-and-deeplinks.md`.
- `lib/widgetbook/foundations.dart`.
- `docs/design-system/marca/`, `componentes.md`, `tokens.md`, `pendencias.md`.
- Especificação `app-branding-and-splash`.
