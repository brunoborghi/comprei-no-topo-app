# Matriz fiscal IRPF-08.v1

Ano-calendário 2025, exercício 2026, pessoa física. Referências consultadas para contenção. **Revisor fiscal pendente em todas as linhas. Nenhuma regra de apuração ou preenchimento está liberada.** O catálogo abaixo documenta a decisão do servidor. Não é uma tabela de alíquotas.

* R1 — [Receita Federal, Perguntas e Respostas IRPF 2026, versão 1.00 de 23/04/2026](https://www.gov.br/receitafederal/pt-br/centrais-de-conteudo/publicacoes/perguntas-e-respostas/dirpf/p-r-irpf-2026-v1-00-2026-04-23.pdf). Conferir bens, rendimentos, aplicações e ganhos com os documentos do contribuinte.
* R2 — [Receita Federal, Bolsa de Valores](https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/bolsa-de-valores-1/bolsa-de-valores). A classificação de day trade depende também da intermediadora. Data e ticker isolados não bastam.
* R3 — [Receita Federal, Retenções](https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/bolsa-de-valores-1/retencoes). Conferir IRRF e modalidade nas notas.
* R4 — [Portal do Investidor, títulos bancários](https://www.gov.br/investidor/pt-br/investir/tipos-de-investimentos/titulos-bancarios). Referência de produto, sem substituir norma tributária.

| Calendário / exercício | Produto e modalidade | Evento ou rendimento | Situação e decisão | Base |
|---|---|---|---|---|
| 2025 / 2026 | CDB por contrato | vencimento ou resgate total | manter encerrado no ano da saída, conferir informe e retenção | R1, R4 |
| 2025 / 2026 | CDB por contrato | saída parcial | separar contratos do mesmo banco, não usar valor retirado como rendimento | R1, R4 |
| 2025 / 2026 | RDB | posição, resgate, juros | conciliar principal, rendimento e IRRF | R1, R4 |
| 2025 / 2026 | LCI | posição e rendimento | não inferir isenção pelo nome | R1, R4 |
| 2025 / 2026 | LCA | posição e rendimento | confirmar título e titularidade | R1, R4 |
| 2025 / 2026 | Debênture comum ou incentivada | juros e amortização | falta identificação da emissão e enquadramento | R1 |
| 2025 / 2026 | Tesouro | cupom, alienação e vencimento | conferir título, custódia, datas e retenção | R1 |
| 2025 / 2026 | Ações BR à vista, fora de bolsa ou intradiária | alienação | apenas contagem mensal para revisão, sem limite automático de isenção | R1, R2, R3 |
| 2025 / 2026 | FII | alienação ou distribuição | separar venda e renda, sem compensar entre classes | R1, R3 |
| 2025 / 2026 | ETF ou BDR | alienação ou distribuição | falta subtipo, mercado, modalidade e retenção | R1, R2, R3 |
| 2025 / 2026 | Exterior, cripto, previdência e demais | posição, alienação, renda | sem enquadramento mensal presumido, conferir regime e documentação | R1 |
| Qualquer outro par | Todas | Todos | sem regra homologada. Não herdar regras de 2025 | Sem versão aprovada |

## Semântica da resposta

* incomplete indica pendência documental. unapproved indica enquadramento sem regra aprovada. As condições podem coexistir. O aviso geral prevalece mesmo em listas vazias.
* Posição zerada nos lançamentos descreve unidades internas reconciliadas até o corte. Não atesta vencimento, saldo do informe nem imposto zero. O histórico não registra a causa do vencimento de forma inequívoca.
* amountBrl nulo ou ausente e as duas últimas colunas vazias não representam zero. Não há produtor autorizado de zero **fiscal** nesta versão. Exigir comprovante conciliado e memória aprovada na 15.
* Tipo de produto só pode ser exibido conforme cadastrado. A classificação genérica Renda Fixa não identifica sozinha CDB, RDB ou debênture incentivada. Não inferir modalidade, isenção, ficha ou código por substring.
* Não há enquadramento automático de operação sem classe conhecida. Por design a seção mensal inventaria vendas registradas, inclusive as que exigem revisão do status. Não constitui guia.

## Critério de liberação na 15

Vincular cada nova regra a ato aplicável, dispositivo, vigência, exercício, produto, modalidade, natureza da renda, identificação e data da revisão fiscal, exemplos independentes e tolerância de arredondamento. Separar informe original, estimativa operacional e resultado homologado. Não habilitar regras por atualização do relógio ou do cliente.
