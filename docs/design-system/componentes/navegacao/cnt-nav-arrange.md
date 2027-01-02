# CntNavArrange

Painel em que a pessoa muda a ordem do menu e escolhe os destinos da barra inferior do celular.

![CntNavArrange no tema claro: o painel na ordem padrão e com ordem própria, e a moldura organizada em três larguras](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-nav-arrange-claro.png#only-light)
![CntNavArrange no tema escuro: o painel na ordem padrão e com ordem própria, e a moldura organizada em três larguras](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-nav-arrange-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntnavarrange%2Festados)

## Anatomia

1. **Ações:** Desfazer e Restaurar padrão.
2. **Lista por grupo:** os destinos na ordem atual, cada um com alça e menu.
3. **Barra inferior do celular:** Início, que é fixo, e mais três destinos.

O painel que abre em volta dá o título, "Cancelar" e "Concluir".

## Variantes

Uma forma só. `CntNavArrange.show` abre o painel por cima da tela.

## Estados

| Estado | O que muda |
|---|---|
| Item erguido | Fundo e contorno violetas |
| Sem mudança | Desfazer fica desabilitado |
| Na ordem original | Restaurar padrão fica desabilitado |
| Início, na barra inferior | Mostra "Fixo", sem alça nem menu |

## Quando usar e quando não usar

Use para:

- abrir "Organizar menu", na barra lateral ou, no celular, em "Mais".

Não use para:

- mudar os blocos de uma tela: quem faz isso é o modo Organizar, com [CntArrangeBar](cnt-arrange-bar.md);
- mudar a ordem de abas ou colunas: use [CntArrangeCells](cnt-arrange-cells.md).

As rotas e os grupos não mudam, e Administração fica fora. Só "Concluir" grava.

## Acessibilidade

- **Teclado:** na alça, Enter ou Espaço erguem o item, as setas o movem, e Enter ou Espaço o soltam. Esc devolve ao lugar.
- **Sem arrastar:** o menu de cada item move um passo por vez ou leva ao início. Na barra inferior, também troca o destino.
- **Leitor de tela:** lê o nome e a posição: "Proventos, posição 1 de 4". A mudança é anunciada.
- **Alvo de toque:** ao menos 44 px na alça e no menu.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `textPrimary`, `textSecondary`, `borderSubtle`, `primarySoft`, `primaryBorder`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `label`.
- [Medidas](../../fundamentos/_gerado/size.md): `iconMd`, `touch`.
- [Raio](../../fundamentos/_gerado/radius.md): `control`.

## Código

- Componente: [cnt_nav_arrange.dart](../../../../lib/core/widgets/cnt_nav_arrange.dart)
- História: [navigation_stories.dart](../../../../lib/widgetbook/stories/navigation_stories.dart)

```dart
CntButton.secondary(
  label: 'Organizar menu',
  onPressed: () => CntNavArrange.show(context),
)
```

## Relacionados

- [CntDesktopSidebar](cnt-desktop-sidebar.md): o menu que muda de ordem.
- [CntArrangeCells](cnt-arrange-cells.md): o mesmo gesto, em abas e indicadores.

Conferido em 2027-01-02.
