# CntDataRow

Linha de tabela, com o recuo do cabeçalho. Realce, seleção e divisor são pintados sem mudar a largura das colunas.

![CntDataRow no tema claro: linhas normal, selecionada e última, linhas que abrem, fechada e aberta, e linhas densas sem clique](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-data-row-claro.png#only-light)
![CntDataRow no tema escuro: linhas normal, selecionada e última, linhas que abrem, fechada e aberta, e linhas densas sem clique](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-data-row-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntdatarow%2Festados)

## Anatomia

1. **Seta à esquerda**, só na linha que abre: gira ao abrir.
2. **Conteúdo**, com as colunas montadas por quem usa.
3. **Seta à direita**, na linha que leva a outro lugar: aparece com o cursor, num lugar já reservado.
4. **Divisor** embaixo.
5. **Detalhe**, sob a linha aberta, em fundo suave.

## Variantes

| Uso | Como | Quando escolher |
|---|---|---|
| Só leitura | Sem `onTap` | A linha não faz nada |
| Leva a outro lugar | `onTap` | Abre um painel ou uma tela |
| Abre o detalhe | `onTap`, `detail` e `expanded` | O detalhe é curto e cabe ali |

`dense` diminui o respiro. `arrow: false` tira a seta da direita, quando o conteúdo já traz um sinal de que abre. `bleed` muda quanto o realce passa da linha.

## Estados

| Estado | O que muda |
|---|---|
| Cursor em cima | Véu e seta à direita |
| Pressionada | Véu mais forte. A linha não encolhe |
| Foco | Anel por dentro |
| Selecionada | Fundo violeta suave e barra à esquerda |
| Aberta | A seta gira e o detalhe aparece |
| Última | `divider: false` tira o divisor |
| Valores ocultos | Nada próprio: o dinheiro das células vai em [CntAmount](cnt-amount.md) ou [CntMaskedValue](cnt-masked-value.md) |

## Quando usar e quando não usar

Use para:

- tabela a partir de 768 px, com [CntTableHeader](cnt-table-header.md) em cima;
- lista em que cada item é um [CntRecord](cnt-record.md) que se toca.

Não use para:

- a tabela densa de muitas colunas: use [CntDataGrid](cnt-data-grid.md);
- rótulo e valor: use [CntKeyValue](cnt-key-value.md).

## Conteúdo

- Use o mesmo `inset` do cabeçalho e avise nele `arrow` ou `expandable`, conforme a linha.
- Não há zebra. `index` não tem efeito: não o passe.

## Acessibilidade

- **Teclado:** com `onTap`, Tab chega à linha, e Enter e Espaço acionam.
- **Leitor de tela:** lê as células em ordem. A linha que abre diz se está aberta ou fechada.
- **Alvo de toque:** a linha inteira, com ao menos 52 px de altura, ou 44 na densidade compacta.
- **Cor:** a seleção tem também a barra à esquerda.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `hover`, `pressed`, `focus`, `primarySoft`, `primary`, `borderFaint`, `elevated`, e `borderStrong` em alto contraste.
- [Densidade](../../fundamentos/_gerado/density.md): altura mínima e respiro da linha.
- [Movimento](../../fundamentos/_gerado/motion.md): `instant`, na seta.

## Código

- Componente: [cnt_table.dart](../../../../lib/core/widgets/cnt_table.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntDataRow(
  selected: asset.id == openId,
  onTap: () => open(asset),
  child: cells(asset),
)
```

## Relacionados

- [CntTableHeader](cnt-table-header.md): os nomes das colunas.
- [CntRecord](cnt-record.md): o conteúdo da linha no celular.
- `CntDisclosure`: seção que abre, fora de uma tabela.

Conferido em 2027-01-02.
