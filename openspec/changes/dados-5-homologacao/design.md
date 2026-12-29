# Design: homologação

## D5.1 Metas

| Verificação | Para promover | Se falhar |
|---|---|---|
| Cobertura | 98% dos fechamentos esperados até a manhã útil seguinte, em **cada** mercado, e as dez maiores posições elegíveis no corte final | Fica em `compare`; abrir a lista de faltas por motivo |
| Precisão | Toda diferença acima de uma unidade mínima explicada. Zero preço futuro, evento duplicado ou vazamento entre contas | Isolar o ativo e voltar o recurso a `legacy` |
| Retorno | Toda janela alterada com causa conhecida | Não promover |
| Resiliência | `401`, `403`, `429` de cota e de simultâneas, tempo esgotado, lote cortado, cache frio e reinício | Corrigir e repetir o ensaio |
| Custo | Dentro do orçamento aprovado; cota da brapi conferida com o painel | Reduzir frequência antes de ampliar |

Cobertura = fechamentos validados ÷ pares de ativo e pregão esperados, no universo fixado **antes** do ensaio. Saem só dias sem sessão e períodos fora da vigência do ativo. Ausência e falha contam no denominador. Bolsas fora do escopo aparecem à parte.

## D5.2 Ensaio dos 82 meses

Livro, conversões, pagamentos, CDI, PTAX, calendário e eventos congelados no mesmo corte. Duas execuções: base de hoje e base com os fechamentos novos. Para cada janela, TWR diário e Dietz, diferença e causa. Referência conhecida: revisão 9, +2,329845 p.p., só dezembro de 2026.

Lacunas internas anteriores ao corte são uma terceira execução, separada, e não acompanham a promoção.

Roda em ambiente autorizado, com os dados fora do Git. Só o agregado vai para `evidencias.md`.

## D5.3 Ordem de promoção

1. Exibição de data e motivo (onda 1, app). Não muda valor.
2. `QuotesBr` e `QuotesUs`. Mudam o saldo estimado do pregão, não o retorno.
3. `ClosesBr`, `ClosesUs` e, por fim, `ClosesUsAlpaca`. Mudam retorno: aprovação por janela.
4. `IncomeBr`. Muda renda e retorno.

Um recurso por vez, com uma reconciliação entre eles. No passo 2, a falta, a idade e a diferença de preço das duas fontes confirmam ou revertem D3. `FiiReports` e `FundHoldings` não mudam valor e podem ser promovidos a qualquer momento, cada um com o aceite da sua mudança.

## D5.4 Reversão

Voltar o modo a `legacy`, reconciliar e conferir os 82 pontos contra os hashes guardados antes da promoção. Ensaiar uma vez por recurso antes de promover o primeiro. Nenhuma restauração manual do banco; o livro de operações não é tocado.

## D5.5 O que isto não resolve

RDB, custódia, apuração fiscal e aceite financeiro da etapa 14 continuam abertos nas suas mudanças.
