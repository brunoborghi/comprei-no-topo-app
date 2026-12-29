# Reconciliação nacional

## Context

[Versão E](../2026-12-29-stage-2-14-portfolio-returns/publicacao.md). A versão E deixou eventos sem data, naturezas ambíguas e valores divergentes.

## Decisions

O reconciliador SHALL vincular cada parcela por instrumento, natureza, posição e data de pagamento com proveniência. As 1.259 linhas são referência posterior ao cálculo. Preservar posição, valor e fórmula originais.

## Risks

Há parcelas simultâneas. Nesse caso, a chave inclui identificação oficial da parcela e impede associação por valor aproximado.

## Rollback

Manter a versão anterior, interromper promoção e reprocessar projeções dependentes após revisão.
