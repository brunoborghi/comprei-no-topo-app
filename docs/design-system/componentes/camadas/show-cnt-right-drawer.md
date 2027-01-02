# showCntRightDrawer

O painel lateral: um detalhe ou um formulário sem sair da tela. No celular, vira uma folha que sobe de baixo.

![showCntRightDrawer no tema claro: o painel no computador, a folha no celular e um segundo painel sobre o primeiro](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/show-cnt-right-drawer-claro.png#only-light)
![showCntRightDrawer no tema escuro: o painel no computador, a folha no celular e um segundo painel sobre o primeiro](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/show-cnt-right-drawer-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fcamadas%2Fshowcntrightdrawer%2Festados)

## Anatomia

1. **Véu** sobre a página.
2. **Cabeçalho**, sempre à vista: título, subtítulo e fechar. Quando o conteúdo passa por baixo, aparece um divisor.
3. **Conteúdo** (`body`), com rolagem própria.
4. **Rodapé** (`footer`), opcional, sempre à vista: o lugar de `CntActionBar`.

**De onde vem a sombra.** De `CntElevation.floating`, a camada mais alta, com a borda forte do tema. O canto arredondado fica só do lado que aparece.

## Variantes

| Largura mínima (`size`) | Quando escolher |
|---|---|
| `sm`, 560 px | Detalhe e formulário. É o padrão |
| `md`, 640 px | Conteúdo com duas colunas |
| `lg`, 720 px | Tabela ou gráfico largo |

`maxWidth` limita o painel que não ganha nada com mais espaço. `scrollBody` falso entrega a rolagem ao conteúdo.

**Largura da tela**

| Janela | Forma |
|---|---|
| 768 px ou mais | Painel à direita, com metade da janela, de 560 a 960 px. Deixa sempre à vista ao menos a faixa da barra lateral recolhida |
| Menos de 768 | Folha inferior, com alça. Tem a altura do conteúdo, até 90% da tela |

Girar o aparelho ou mudar a janela troca a forma sem perder o que foi digitado nem a posição da rolagem.

## Estados

| Estado | O que muda |
|---|---|
| Segundo nível | Cobre o primeiro, sem outro véu, e traz "Voltar" no lugar de fechar |
| Com alteração (`unsaved`) | Fechar por qualquer caminho pergunta "Descartar alterações?" |
| Com o teclado aberto | O painel sobe, e o rodapé fica acima do teclado |
| Folha arrastada para baixo | Fecha. Solta no começo, volta ao lugar |

## Quando usar e quando não usar

Use para:

- o detalhe de um item da lista;
- um formulário, mesmo longo.

Não use para:

- uma pergunta de sim ou não: use [CntActionDialog](cnt-action-dialog.md);
- uma lista que só existe no celular: use [showCntSheet](show-cnt-sheet.md);
- um conteúdo que já tem título e fechar: use [showCntAdaptivePanel](show-cnt-adaptive-panel.md);
- um terceiro nível. Dois é o limite.

## Conteúdo

- O título é o nome do item ou da tarefa: "WEGE3", "Registrar compra".
- O rodapé tem uma ação principal.

## Acessibilidade

- **Teclado:** o foco entra no painel e o Tab não sai dele. Esc fecha. Ao fechar, o foco volta a quem abriu.
- **Leitor de tela:** o título é lido ao abrir. O véu tem o nome "Fechar painel".
- **Alvo de toque:** o fechar tem ao menos 44 px.
- **Texto ampliado e tela baixa:** o cabeçalho e o rodapé rolam por dentro, e o fechar continua à vista.
- **Movimento reduzido:** abre e fecha na hora.

## Tokens

- [Elevação](../../fundamentos/_gerado/elevation.md): `CntElevation.floating`. [Raio](../../fundamentos/_gerado/radius.md): `overlay`.
- [Medidas](../../fundamentos/_gerado/size.md): `drawerMin`, `drawerMax`, `drawerFraction` e `sidebarRail`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `scrim`, `overlay`, `borderStrong`, e `borderControl` na alça.
- [Tipografia](../../fundamentos/_gerado/typography.md): `pageTitle`, `sectionTitle` na densidade compacta, e `caption`.
- [Movimento](../../fundamentos/_gerado/motion.md): `slow` para entrar e `base` para sair. [Espaço](../../fundamentos/_gerado/space.md): `x2`, `x3`, `x4`, `x5` e `x6`.

## Código

- Componente: [cnt_layers.dart](../../../../lib/core/widgets/cnt_layers.dart)
- História: [layer_stories.dart](../../../../lib/widgetbook/stories/layer_stories.dart)

```dart
showCntRightDrawer<void>(
  context: context,
  title: 'WEGE3',
  subtitle: 'WEG · Ações BR',
  body: details,
  footer: actions,
  unsaved: form.changed,
)
```

## Relacionados

- [showCntSheet](show-cnt-sheet.md): folha em qualquer largura.
- [showCntAdaptivePanel](show-cnt-adaptive-panel.md): a mesma camada, sem cabeçalho.
- [showCntDialog](show-cnt-dialog.md): decidir ou confirmar.

Conferido em 2027-01-02.
