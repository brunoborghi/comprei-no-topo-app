# CntBadge

Selo de até três palavras para o estado de um dado. O texto diz tudo e a cor só reforça.

![CntBadge no tema claro: seis tons em fundo suave, só borda e ponto, um selo com ícone e o mapa de estados](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-badge-claro.png#only-light)
![CntBadge no tema escuro: seis tons em fundo suave, só borda e ponto, um selo com ícone e o mapa de estados](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-badge-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntbadge%2Festados)

## Anatomia

1. **Ponto ou ícone**, opcional.
2. **Texto.**
3. **Fundo ou borda**, conforme a variante.

## Variantes

**Por estado.** `CntBadge.status` já traz o nome, o tom e o desenho. É o caminho normal:

| Estado (`CntStatus`) | Tom | Desenho |
|---|---|---|
| Confirmado, Recebido, Em dia, Conferido, Salvo | `positive` | `dot` |
| A receber, Estimado | `info` | `outline` |
| Pendente, A conferir, Parcial, Desatualizado | `warning` | `soft` |
| Vencida, Falhou, Divergente | `negative` | `soft` |
| Mercado fechado, Sem dado, Fora da carteira | `neutral` | `dot` |
| Novo, Destaque | `brand` | `soft` |

`label` troca só a palavra: "Recebida" no lugar de "Recebido".

**Por desenho** (`variant`), quando o selo não é um desses estados:

| Variante | Quando escolher |
|---|---|
| `soft` | Precisa ser visto |
| `outline` | Ainda vai acontecer, ou é uma estimativa |
| `dot` | Estado normal, que não pede atenção |

## Quando usar e quando não usar

Use para:

- o estado de um registro, de uma cotação ou de um documento.

Não use para:

- contagem: use [CntCount](cnt-count.md);
- variação: use [CntDelta](cnt-delta.md);
- de quando é o dado: use [CntFreshness](cnt-freshness.md);
- algo que se toca: use `CntFilterChip` ou `CntChoiceChips`.

## Conteúdo

- No máximo três palavras, com o estado por extenso: "A receber".
- O ícone não aparece em `dot`.

## Acessibilidade

- **Leitor de tela:** lê o texto. O ponto e o ícone não são lidos.
- **Cor:** o texto diz o mesmo que ela. Um pouco da cor do texto entra na tinta de `soft`, para manter o contraste sobre uma linha escolhida.
- **Alto contraste:** `soft` e `outline` ganham borda na cor cheia.
- **Teclado e toque:** não é um controle.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): a cor do tom e o par suave dela, como `positive` e `positiveSoft`; no neutro, `textSecondary` e `pressed`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `caption`.
- [Medidas](../../fundamentos/_gerado/size.md): `dot`. [Raio](../../fundamentos/_gerado/radius.md): `tag`. [Espaço](../../fundamentos/_gerado/space.md): `x5` de altura mínima.

## Código

- Componente: [cnt_badge.dart](../../../../lib/core/widgets/cnt_badge.dart). Os tons estão em [cnt_tone.dart](../../../../lib/core/widgets/cnt_tone.dart).
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntBadge.status(CntStatus.expected)

CntBadge.status(CntStatus.received, label: 'Recebida')
```

## Relacionados

- [CntCount](cnt-count.md): quantos itens.
- `CntNotice`: aviso com explicação e ação.

Conferido em 2027-01-02.
