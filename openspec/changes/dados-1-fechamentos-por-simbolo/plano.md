# Dados de mercado: plano das ondas

Entrada única das cinco mudanças `dados-1` a `dados-5`. Parte do plano de implementação de dados de 29/12/2026, conferido contra a API `2505ff2`, o app `a5b0960` e a documentação da brapi e da Alpaca lida no mesmo dia.

"Confirmado" quer dizer lido no código, na documentação oficial ou observado em chamada pública. "A confirmar" depende de sonda ou da conta do titular.

## Ondas

| Onda | Mudança | Entrega que dá para conferir | Depende de | Custo novo |
|---|---|---|---|---|
| 0 | Sondas e decisões (abaixo) | Conta da Alpaca, respostas Pro de teste, decisões D1 a D4 | Titular | Zero |
| 1 | [dados-1-fechamentos-por-simbolo](proposal.md) | Fechamento diário por ativo no Brasil e nos EUA, sem apagar série, com lacuna visível | Nada | Zero |
| 2 | [dados-2-cotacoes-em-lote](../dados-2-cotacoes-em-lote/proposal.md) | brapi v2 em lotes, cache entre instâncias, cota por ciclo, atraso dito na tela | Onda 1, D2 | brapi Pro |
| 3 | [dados-3-exterior](../dados-3-exterior/proposal.md) | Conferência independente dos fechamentos dos EUA, SEC por campo, sete créditos em dólar | Onda 1, D1 | Zero |
| 4 | [dados-4-proventos-brapi-v2](../dados-4-proventos-brapi-v2/proposal.md) | Valor nominal e datas da v2 comparados com o livro atual, sem duplicar | Onda 2 (cliente v2 e cota) | Já incluído no Pro |
| 5 | [dados-5-homologacao](../dados-5-homologacao/proposal.md) | Cinco pregões em paralelo, custos medidos, reversão ensaiada, liberação por função | Ondas 1 a 4, cada uma quando pronta | Zero |

As ondas 2 e 3 não dependem uma da outra. A onda 5 pode homologar uma função sem esperar as outras. Cada onda é um PR por repositório; o da API vem primeiro.

Segunda rodada, sem mudança aberta: Raio-X de FIIs e exposição indireta por ETFs. Abrir depois da homologação da onda 2.

## O que a conferência mudou no plano original

| # | Achado | Estado | Efeito |
|---|---|---|---|
| A1 | O corte por símbolo e a gravação só dos dias ausentes, marcados como feitos na [etapa 24](../stage-2-24-integrated-closure/tasks.md) e descritos em `cotacoes-e-pendencias.md`, não estão na `main`. Estão no PR 28 da API, fechado sem merge em 27/12/2026 (`codex/cotacoes-pendencias-24`). | Confirmado | A onda 1 recupera a ideia e os testes desse ramo. O ramo não serve para merge direto: depois dele, `dailyCloses` passou a guardar o Tesouro com outra regra de escrita. |
| A2 | A rotina das 21h já baixa o COTAHIST anual da B3 e lê o fechamento de **cada dia**, mas guarda só o último do mês. É preço original, sem ajuste, e cobre ações, FIIs, ETFs e BDRs. | Confirmado | O histórico diário brasileiro não precisa da brapi Pro. A brapi vira conferência dessa série. |
| A3 | `regularMarketTime` da brapi v2 é hora da atualização, não do negócio: veio cerca de 40 s antes da chamada, apesar do atraso mínimo de 15 min, e o exemplo da documentação cai num domingo. | Observado | A API não grava esse campo como `tradedAt`. |
| A4 | A v2 troca ticker antigo pelo atual sem avisar por erro (`changed: true`). Em `AXIA6` a **cotação** vem de `AXIA3`, com proporção de 1,1, enquanto o **histórico** continua o da própria `AXIA6`. | Confirmado | Resposta com `changed: true` é recusada, salvo vínculo com vigência cadastrado. |
| A5 | A série diária da brapi traz a barra do pregão em andamento, em ordem decrescente e com data à meia-noite de Brasília. `range=5d` devolveu duas barras. | Observado | Pedir por `startDate` e `endDate` e descartar o dia corrente. |
| A6 | A documentação da Alpaca se contradiz: a página de conta só de papel limita o uso à IEX; a de perguntas frequentes permite SIP histórico sem assinatura com mais de 15 min. | A confirmar | A sonda da onda 0 decide. |
| A7 | O contrato de dados da Alpaca limita a pessoa física a uso pessoal e não comercial, proíbe repasse a terceiros e proíbe entregar os dados a ferramenta de IA que os retenha. Encerrada a conta, manda apagar as cópias em cinco dias úteis. | Confirmado | Dado da Alpaca não entra em coleção compartilhada, tela ou contexto do Gemini. Serve só para conferência, até D1. |
| A8 | A brapi permite exibir aos usuários do produto, guardar e derivar. Proíbe repassar como feed ou base. Declara que não é distribuidora licenciada da B3. | Confirmado | Compatível com o uso previsto. Nenhuma rota devolve a série bruta em massa. |
| A9 | Com a brapi à frente, toda cotação brasileira teria pelo menos 15 min de atraso. Hoje o Yahoo responde primeiro, com horário do negócio e sessão aberta reconhecida. | Confirmado | A ordem vira configuração. O padrão continua Yahoo primeiro, com a brapi preenchendo as faltas em lote. Ver D3. |

## Onda 0: sondas e decisões

- [ ] 0.1 Titular: criar a conta da Alpaca pelo [guia](../dados-3-exterior/conta-alpaca.md) e rodar a sonda. Anotar só o veredito em `dados-3-exterior/evidencias.md`.
- [ ] 0.2 Titular: com uma chave gratuita da brapi, rodar a [sonda](../dados-2-cotacoes-em-lote/sondas/brapi.mjs). A brapi anuncia 100 pedidos de teste com dados do Pro; a sonda gasta 14. Anotar o veredito em `dados-2-cotacoes-em-lote/evidencias.md`.
- [ ] 0.3 Registrar as decisões abaixo.

| Decisão | Pergunta | Padrão se ninguém decidir |
|---|---|---|
| D1 | Alguém além do titular da conta Alpaca vê carteira no app? | Sim. A Alpaca fica só como conferência. |
| D2 | Assinar a brapi Pro mensal (R$ 139,99)? | Ainda não. Com o fechamento vindo da B3 e a cotação da brapi só para exibir, o ganho certo do Pro é o provento nominal e a cobertura de faltas. Decidir depois da onda 1, pela lista do que ainda faltar, e da sonda 0.2. A primeira assinatura tem reembolso integral em 7 dias. |
| D3 | Brapi antes do Yahoo nas cotações da B3? | Não. Decidir com os números da onda 5. |
| D4 | Aceitar a mudança de retorno causada pelos fechamentos que faltavam? | Não. Fica em comparação até a aprovação por janela. |

## Modos de cada recurso

Todos nascem em `legacy`. Um valor desconhecido vale `legacy` e gera aviso no log.

| Configuração | `legacy` | `compare` | `pilot` |
|---|---|---|---|
| `MarketSources:ClosesBr` | Comportamento de hoje | Coleta e grava à parte; o cálculo não lê | O cálculo lê |
| `MarketSources:ClosesUs` | Idem | Idem | Idem |
| `MarketSources:QuotesBr` | Idem | Consulta a brapi em lote e só mede | A brapi preenche as faltas |
| `MarketSources:IncomeBr` | Leitor v1 | Lê v1 e v2, publica v1 | Publica o valor da v2 |
| `MarketSources:ClosesUsCheck` | Desligado | Compara com a Alpaca e guarda só o resultado | Não existe |

Passar de `compare` para `pilot` em `ClosesBr` ou `ClosesUs` muda retorno. Exige a aprovação D4 registrada na onda 5.

## Regras comuns

- Teste de aceite antes do código. Teste existente não muda de expectativa para passar; se mudar, parar e reportar.
- Nenhum ticker, saldo, quantidade ou custo do titular em código, teste, log, commit ou PR. Nenhuma sonda usa a carteira.
- Zero, ausente, atrasado e estimado são coisas diferentes na API e na tela.
- A lista de ativos pedida a um fornecedor nunca vai junto com titular, quantidade ou peso.
- Integração contínua sem chamada real nem chave. Respostas gravadas são sintéticas.
- Chaves só no Secret Manager. Uma chave nova entra também em `secrets()` de `tools/deploy/cloud_run.py`, que confere a lista exata.
- Contrato no mesmo ciclo: captura da API, `openapi.yaml` e `firestore-contract.json`; `docs/E01.md` e `access.csv` quando houver rota, porta ou coleção nova.

Aceite comum da API: `dotnet format CompreiNoTopo.sln --verify-no-changes --no-restore`, `node tools/architecture/check.cjs`, build Release, testes unitários e integrações de `docs/E01.md`.
Aceite comum do app: `flutter analyze`, `flutter test`, `node tool/contracts/check.cjs`, `node tool/architecture/check.cjs`, `node tool/design/literals_check.cjs`.

## De onde veio cada parte

| Plano original | Onde ficou |
|---|---|
| 2. Aproveitar o código; identidade | dados-2, D2.7 |
| 3. Fechamentos por ativo | dados-1; conferência pela brapi em dados-2, D2.8 |
| 4. Ativar a brapi Pro | dados-2 |
| 5. EUA: fechamento, SEC, créditos | dados-3 |
| 5. EUA: cotação da sessão pela IEX | **Não entrou.** O contrato da Alpaca impede exibir a outras contas (A7). Yahoo continua |
| Proventos brasileiros | dados-4 |
| FIIs e ETFs, segunda rodada; matriz: VTI e NVDA, 12,14% | Sem mudança aberta; decisão em dados-5, 3.3 |
| Piloto, publicação e reversão | dados-5 |
| Matriz: lote, pulso, mercado misto, sessão indefinida, troca de titular | dados-2, tarefas 1.1, 1.2, 1.4, 2.2 e 2.3 |
| Matriz: fechamentos diferentes, câmbio, desdobramento | dados-1, tarefas 1.1, 3.1 e 3.2 |
| Matriz: provento nacional e estrangeiro | dados-4, 1.3; dados-3, 3.1 |
| Matriz: resiliência | dados-2, 1.6; dados-5, 1.4 |

## Encontro com mudanças abertas

| Mudança | Ponto comum | Regra |
|---|---|---|
| `pendencias-da-carteira`, onda 2 | `DailyTwr`, `PortfolioIssues`, `carried_price` | Publicar antes da tela da onda 1, ou reconciliar no mesmo PR. Ela já decide o que é dia de pregão. |
| `patrimonio-diario` | A série diária herda os fechamentos | Reconciliar depois da onda 1 regrava a série. Conferir o invariante com o fechamento do mês. |
| `previdencia-renda-fixa-e-sinais-twr` | `openapi.yaml` e textos dos sinais | Só conflito de texto. |
| Etapas 09, 14a, 14d, 18 e 24 | Identidade, coleta, exterior, atualidade | Estas mudanças citam as pendências. Nenhuma recebe baixa automática. |

## Fontes lidas em 29/12/2026

[Histórico](https://brapi.dev/docs/acoes/historico) · [Cotação](https://brapi.dev/docs/acoes/cotacao) · [Dividendos](https://brapi.dev/docs/acoes/dividendos) · [Dividendos de FIIs](https://brapi.dev/docs/fiis/dividendos) · [Preços](https://brapi.dev/pricing) · [Termos](https://brapi.dev/legal/terms-of-use) · [Licença e B3](https://brapi.dev/faq/a-brapi-e-distribuidora-licenciada-da-b3) · [Atraso](https://brapi.dev/faq/qual-a-diferenca-real-no-atraso-delay-dos-dados-entre-os-planos) · [Alpaca: planos](https://docs.alpaca.markets/us/docs/about-market-data-api) · [Alpaca: conta de papel](https://docs.alpaca.markets/us/docs/paper-trading) · [Alpaca: perguntas](https://docs.alpaca.markets/us/docs/market-data-faq) · [Alpaca: barras](https://docs.alpaca.markets/us/reference/stockbars) · [Alpaca: contrato de dados](https://files.alpaca.markets/disclosures/library/Alpaca+-+Market+Data+-+Master+Services+Agreement.pdf)
