# CntPortfolioBackLinks

Atalhos que voltam do planejamento para a carteira. Estão em Risco, Imposto e FIRE.

![CntPortfolioBackLinks no tema claro: os três atalhos em linha e empilhados no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-portfolio-back-links-claro.png#only-light)
![CntPortfolioBackLinks no tema escuro: os três atalhos em linha e empilhados no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-portfolio-back-links-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntportfoliobacklinks%2Festados)

## Anatomia

1. **Ícone de volta** e o **texto** "Voltar para".
2. **Três atalhos:** Visão geral, Ativos e Proventos, cada um com um ícone.

## Variantes

Uma forma só, sem nada para configurar:

| Largura | O que muda |
|---|---|
| A partir de 460 px | Texto e atalhos na mesma linha |
| Abaixo de 460 | O texto vai para cima dos atalhos |
| Abaixo de 350 | Os ícones somem |

## Quando usar e quando não usar

Use para:

- tela de planejamento que parte dos dados da carteira.

Não use para:

- subir um nível: use [CntBreadcrumbs](cnt-breadcrumbs.md);
- seguir um dado da tela: use [CntPathList](cnt-path-list.md).

Os destinos são fixos. No catálogo os atalhos aparecem, mas não abrem nada, porque não há rotas.

## Acessibilidade

- **Teclado:** Tab percorre os três atalhos; Enter e Espaço abrem.
- **Leitor de tela:** lê o texto e o nome de cada atalho, como botão.
- **Escala:** os atalhos quebram de linha quando não cabem.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `label`.
- [Medidas](../../fundamentos/_gerado/size.md): `iconSm`.

## Código

- Componente: [cnt_portfolio_back_links.dart](../../../../lib/core/widgets/cnt_portfolio_back_links.dart)
- História: [navigation_stories.dart](../../../../lib/widgetbook/stories/navigation_stories.dart)

```dart
const CntPortfolioBackLinks()
```

## Relacionados

- [CntPathList](cnt-path-list.md): caminhos calculados pelos dados.

Conferido em 2027-01-02.
