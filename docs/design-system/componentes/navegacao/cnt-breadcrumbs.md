# CntBreadcrumbs

Trilha que mostra onde a pessoa está e volta a um nível anterior.

![CntBreadcrumbs no tema claro: três níveis e, no celular, a trilha longa com os níveis do meio escondidos](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-breadcrumbs-claro.png#only-light)
![CntBreadcrumbs no tema escuro: três níveis e, no celular, a trilha longa com os níveis do meio escondidos](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-breadcrumbs-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntbreadcrumbs%2Festados)

## Anatomia

1. **Níveis anteriores**, cada um com um toque que volta a ele.
2. **Separador** entre os níveis.
3. **Página atual**, em destaque. Não é um link.

## Variantes

Uma forma só. Quando a trilha não cabe numa linha, os níveis do meio vão para um menu de reticências.

## Estados

| Estado | O que muda |
|---|---|
| Cursor em cima de um nível | Véu cinza |
| Foco | Anel |
| Falta de largura | Ficam o primeiro nível, as reticências e a página atual |

## Quando usar e quando não usar

Use para:

- página a dois ou mais níveis de um destino do menu.

Não use para:

- página que já está no menu: o título basta;
- voltar à carteira a partir do planejamento: use [CntPortfolioBackLinks](cnt-portfolio-back-links.md);
- trocar de aba: use [CntUnderlineTabs](cnt-underline-tabs.md).

## Conteúdo

- Cada nível repete o título da página que ele abre.

## Acessibilidade

- **Teclado:** Tab percorre os níveis anteriores e o menu; Enter e Espaço abrem.
- **Leitor de tela:** a página atual é lida como cabeçalho. O menu se chama "Níveis intermediários".
- **Alvo de toque:** ao menos 44 px por nível.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `textPrimary`, `textSecondary`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `body`, e `bodyStrong` na página atual.
- [Medidas](../../fundamentos/_gerado/size.md): `touch`.
- [Raio](../../fundamentos/_gerado/radius.md): `control`.

## Código

- Componente: [cnt_controls.dart](../../../../lib/core/widgets/cnt_controls.dart)
- História: [navigation_stories.dart](../../../../lib/widgetbook/stories/navigation_stories.dart)

```dart
CntBreadcrumbs(
  path: const ['Carteira', 'Meus ativos', 'WEGE3'],
  onNavigate: (level) => openLevel(level),
)
```

`onNavigate` recebe a posição do nível na trilha, a partir de zero.

## Relacionados

- [CntActionMenu](../acoes/cnt-action-menu.md): a lista dos níveis do meio.

Conferido em 2027-01-02.
