# CntLinkCard

Um item que leva a uma tela, abre um painel ou escolhe uma opção: ícone, título, apoio e seta. O toque vale no item inteiro.

![CntLinkCard no tema claro: como card, recuado sem valor, como linhas num card com uma escolhida e no celular com texto longo](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-link-card-claro.png#only-light)
![CntLinkCard no tema escuro: como card, recuado sem valor, como linhas num card com uma escolhida e no celular com texto longo](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-link-card-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntlinkcard%2Festados)

## Anatomia

1. **Ícone** num quadrado de 32 px.
2. **Título.**
3. **Subtítulo**, opcional.
4. **Valor** (`value`), opcional, à direita.
5. **Seta**, ou o sinal de escolhido.

## Variantes

| Variante | Aparência | Quando escolher |
|---|---|---|
| Card (padrão) | Superfície própria, nos tons de [CntCardSurface](cnt-card-surface.md) | Um atalho solto na página |
| `tone: inset` | Recuado, sem borda | Um atalho dentro de um card |
| `flat` | Só a linha, sem superfície | Vários itens seguidos no mesmo card, painel ou folha |

## Estados

| Estado | O que muda |
|---|---|
| Cursor em cima e pressionado | Os de [CntCardSurface](cnt-card-surface.md) |
| Escolhido (`selected`) | O ícone fica violeta sobre fundo suave, e o sinal de escolhido entra no lugar da seta |
| Desabilitado (`enabled` falso) | O item esmaece e não responde. Sem exemplo no catálogo |

## Quando usar e quando não usar

Use para:

- uma lista curta de destinos, como a folha "Mais";
- a escolha de uma opção que pede explicação, em linhas `flat`.

Não use para:

- um link no meio do conteúdo: use `CntActionLink`;
- uma ação que grava ou apaga: use [CntButton](../acoes/cnt-button.md);
- os caminhos no fim da abertura de uma página: use `CntPathList`.

## Conteúdo

- O título é o nome do destino: "Imposto de renda".
- O subtítulo diz o que há lá. Uma frase, sem ponto final.
- Texto longo quebra de linha. Nada é cortado.

## Acessibilidade

- **Teclado:** Tab chega ao item, e Enter e Espaço acionam.
- **Leitor de tela:** um botão só, com título, subtítulo e valor. Diz quando está escolhido e quando está desabilitado.
- **Alvo de toque:** o item inteiro.
- **Cor:** o item escolhido tem também o sinal, e não só a cor.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `bodyStrong` e `caption`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `elevated`, `card`, `primarySoft`, `textSecondary`.
- [Medidas](../../fundamentos/_gerado/size.md): `controlSm`. [Raio](../../fundamentos/_gerado/radius.md): `control`. [Espaço](../../fundamentos/_gerado/space.md): `x2` e `x3`.
- [Opacidade](../../fundamentos/_gerado/opacity.md): `disabled`.

## Código

- Componente: [cnt_card.dart](../../../../lib/core/widgets/cnt_card.dart). O desenho da linha vem de `CntRecord`, em [cnt_table.dart](../../../../lib/core/widgets/cnt_table.dart).
- História: [surface_stories.dart](../../../../lib/widgetbook/stories/surface_stories.dart)

```dart
CntLinkCard(
  icon: LucideIcons.receipt,
  title: 'Imposto de renda',
  subtitle: 'Apuração do mês e declaração',
  onTap: openTax,
)
```

## Relacionados

- [CntCardSurface](cnt-card-surface.md): um card clicável com conteúdo livre.
- [showCntSheet](../camadas/show-cnt-sheet.md): a folha em que estas linhas costumam aparecer.

Conferido em 2027-01-02.
