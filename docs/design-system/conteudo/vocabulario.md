# Vocabulário

Para quem dá nome a um indicador, coluna ou botão. Ao fim, você sabe qual palavra usar, onde ela está escrita e como explicá-la a quem não a conhece.

## A regra

O rótulo é o **termo de mercado**: DY, P/L, Volatilidade anual. Quem investe o encontra em qualquer lugar, e quem está começando aprende a palavra certa.

O termo só vale se corresponder ao cálculo do app. Se o cálculo é outro, o nome descreve o que foi calculado. Por isso o app diz "Distância do topo", e não "drawdown": a conta usa o saldo, e não a rentabilidade.

O nome em linguagem comum não some. Ele fica na ajuda e na busca: quem procura "oscilação" encontra a volatilidade.

## Onde está cada termo

Todos estão em `CntTerm`, no arquivo [cnt_terms.dart](../../../lib/core/copy/cnt_terms.dart). Nenhuma tela escreve o nome ou a explicação por conta própria. Cada termo traz:

| Parte | Para quê | Exemplo |
|---|---|---|
| `label` | O rótulo comum | Yield on Cost |
| `shortLabel` | Coluna e espaço curto | YoC |
| `technical` | O outro nome: aparece na ajuda e vale na busca | Rendimento sobre o custo |
| `help` | A explicação, em uma ou duas frases | Proventos dos últimos 12 meses divididos pelo que você pagou nas posições atuais. |
| `calculation` | A conta, quando é do app | Proventos recebidos em 12 meses ÷ valor investido × 100 |

Mais exemplos de par, rótulo e outro nome: "Beta" e "Reação à bolsa", "VaR mensal" e "Perda em mês ruim", "Patrimônio alvo" e "Quanto você precisa juntar". A lista completa é o arquivo. O significado de cada um para o leitor está no [glossário](../../produto/glossario.md).

## Mostrar a ajuda

[CntTermHelp](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcnttermhelp%2Festados) abre a explicação a partir do próprio nome. No celular ela vem num painel, e nas demais larguras, num balão. "Como calculamos" só aparece quando o app faz a conta.

- A sigla tem ajuda na primeira vez em que aparece na tela.
- Uma vez basta: não repita o botão em cada linha de uma lista.
- Uma tela com vários termos pode juntá-los numa ajuda só, com `showCntTermsHelp`.

## Criar ou mudar um termo

1. Procure no arquivo. O conceito pode já existir com outro nome.
2. Confira a conta no código antes de dar o nome.
3. Escreva a ajuda para quem nunca investiu. Diga o que o número significa, e não a fórmula.
4. A fórmula, se houver, vai em `calculation`.
5. O termo fala da carteira ou de um ativo? O texto precisa servir aos dois, ou são dois termos. "Queda máxima" tem dois, porque a conta do ativo é mensal.
6. Atualize o [glossário](../../produto/glossario.md).

Conferido em 2027-01-02.
