# Achados da onda 10 (Explorar)

29/12/2026.

## Larguras usadas

Nenhum número novo. Cada mínimo sai de uma quebra que a tela já tinha, e cresce com o texto. O responsável pode trocar qualquer um (D7 do inventário).

| Bloco | Mínimo por item | De onde vem |
|---|---|---|
| Filtros | 299 | A coluna quando o painel passa a duas, em 670. Vai de 1 para 2 e 4 colunas, com até 392 por campo |
| Cartões do comparador | 216 | O cartão quando quatro cabem em 900. Os que há dividem a linha toda |
| Condição e preço do alerta | 269 | O campo quando os três dividiam 840 |
| Alertas em duas colunas | 520 | A largura em que o comparador já punha dois cartões lado a lado. É a escolha menos direta das quatro |

- Lista de ativos e fundos: até a área de uma janela de 1440 as colunas crescem juntas. Depois, só a do nome (EX-14).
- Com texto grande, a tabela volta a aparecer quando a área a comporta. Antes, qualquer texto acima de 114% virava lista.
- O formulário de alerta fica numa coluna de até 680, com par só em condição e preço (D4).

## Escolhas de formato

- **DY com uma casa** na lista, nos fundos, nos filtros e no comparador (EX-03). O gráfico "DY e ROE" ainda usa duas, fixas em `CntFundamentalsBarChart`. `padroes.md` 4.1 não cita o DY. A lista, os fundos e os filtros já usavam uma, e o comparador usava duas.
- **Valor de mercado com uma casa** no comparador ("R$ 233,1 bi"), que é o formato de `CntFormat.brlCompact`. Antes eram duas.
- "Liquidez média financeira" virou "Liquidez", como na aba de fundos.

## Para um PR de fundamentos

- **O gráfico "DY e ROE" escreve "s/d"** onde a tabela mostra travessão. Vem de `CntFundamentalsBarChart`.
- **`CntMarketValue` ainda escreve "N/D".** `ExploreValue`, em `explore_asset_list.dart`, mostra o travessão enquanto isso. Quando o componente mudar (V-09), ele sai.
- **"N/D" em `lib/widgetbook/analysis_preview.dart`.** A história de `AssetComparison` passa o texto pronto. Agora o ausente é `null`.
- **Siglas sem termo em `CntTerm`:** LPA, VPA, margem EBITDA e CAGR ficam sem ajuda no comparador. Volatilidade anual e Beta têm termo, mas o texto fala da carteira, e não de um ativo.
- **`CntQueryPanel` não aceita a causa da falha.** A aba Buscar ativos continua sem ela (EX-09).

## Aberto

- **Causa da falha em Fundos (EX-09).** O estado guarda só que falhou. A tela diz a causa apenas quando a lista venceu. O resto pede um campo em `explore_catalog_bloc.dart`, fora da lista desta onda.
- **Origem do erro de alertas (EX-05).** `PriceAlertsState` tem um erro só. A tela separa salvar, excluir e carregar pelo que ela mesma pediu. Um erro de gravação de uma visita anterior aparece com o próprio texto e "Tentar de novo", que recarrega os alertas.
- **Catálogo:** "Ver gráfico" e o toque num alerta pedem a rota de Mercado, que as histórias não têm.
