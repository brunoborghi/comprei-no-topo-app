# Dados de mercado: plano das ondas

Entrada única das sete mudanças `dados-1` a `dados-7`. Parte do plano de implementação de dados de 29/12/2026, conferido contra a API `2505ff2`, o app `a5b0960` e a documentação da brapi e da Alpaca lida no mesmo dia. Decisões do titular do mesmo dia já aplicadas.

"Confirmado" quer dizer lido no código, na documentação oficial ou observado em chamada pública. "A confirmar" depende de sonda ou da conta do titular.

## Ondas

| Onda | Mudança | Entrega que dá para conferir | Depende de | Custo novo |
|---|---|---|---|---|
| 0 | Sondas (abaixo) | Conta da Alpaca e respostas Pro de teste | Titular | Zero |
| 1 | [dados-1-fechamentos-por-simbolo](proposal.md) | Fechamento diário por ativo no Brasil e nos EUA, sem apagar série, com lacuna visível | Nada | Zero |
| 2 | [dados-2-cotacoes-em-lote](../dados-2-cotacoes-em-lote/proposal.md) | brapi primeiro na B3, em lotes, com atraso dito na tela e saldo estimado no pregão | Onda 1 | brapi Pro |
| 3 | [dados-3-exterior](../dados-3-exterior/proposal.md) | Fechamento consolidado e cotação dos EUA pela Alpaca, SEC por campo, sete créditos em dólar | Onda 1, sonda 0.1 | Zero |
| 4 | [dados-4-proventos-brapi-v2](../dados-4-proventos-brapi-v2/proposal.md) | Valor nominal e datas da v2 comparados com o livro atual, sem duplicar | Onda 2 (cliente v2 e cota) | Já incluído no Pro |
| 5 | [dados-5-homologacao](../dados-5-homologacao/proposal.md) | Cinco pregões em paralelo, custos medidos, reversão ensaiada, liberação por função | Ondas 1 a 4, cada uma quando pronta | Zero |
| 6 | [dados-6-raio-x-de-fiis](../dados-6-raio-x-de-fiis/proposal.md) | Imóveis, vacância e carteira de cada FII no Raio-X | Cliente v2 da onda 2 | Já incluído no Pro |
| 7 | [dados-7-exposicao-por-etfs](../dados-7-exposicao-por-etfs/proposal.md) | Quanto da carteira está em cada empresa, somando o que os ETFs carregam | Cliente v2 da onda 2, sonda 0.2 | Já incluído no Pro |

As ondas 2 e 3 não dependem uma da outra. As ondas 6 e 7 são ferramentas novas: não mudam saldo nem retorno e podem vir logo depois da onda 2, sem esperar 3, 4 ou 5. A onda 5 homologa uma função por vez. Cada onda é um PR por repositório; o da API vem primeiro.

## Outras ferramentas que o Pro permite

Candidatas, sem mudança aberta. A disponibilidade foi lida na documentação, não testada.

| Ferramenta | Rota da brapi | Onde caberia no app |
|---|---|---|
| Calendário de resultados dos papéis em carteira | `/stocks/earnings-calendar` | Mercado e Raio-X |
| Compras e vendas de administradores | `/stocks/insider-transactions` | Raio-X de ações |
| Receita por atividade da empresa | `/revenue-sources` | Raio-X e exposição por setor |
| Quais fundos têm o papel e quem comprou no mês | `/funds/holders` | Raio-X de ações |
| Curva de juros do DI | `/futures/term-structure` | Mercado e renda fixa |
| Volatilidade implícita e a faixa de 52 semanas | `/options/iv-rank` | Raio-X de ações |
| Filtro de ações e de fundos | `/stocks/screener`, `/funds/screener` | Explorar |

Ordem sugerida: calendário de resultados, curva do DI, administradores. Cada uma vira mudança própria depois da onda 2.

## O que a conferência mudou no plano original

| # | Achado | Estado | Efeito |
|---|---|---|---|
| A1 | O corte por símbolo e a gravação só dos dias ausentes, marcados como feitos na [etapa 24](../stage-2-24-integrated-closure/tasks.md) e descritos em `cotacoes-e-pendencias.md`, não estão na `main`. Estão no PR 28 da API, fechado sem merge em 27/12/2026 (`codex/cotacoes-pendencias-24`). | Confirmado | A onda 1 recupera a ideia e os testes desse ramo. O ramo não serve para merge direto: depois dele, `dailyCloses` passou a guardar o Tesouro com outra regra de escrita. |
| A2 | A rotina das 21h já baixa o COTAHIST anual da B3 e lê o fechamento de **cada dia**, mas guarda só o último do mês. É preço original, sem ajuste, e cobre ações, FIIs, ETFs e BDRs. | Confirmado | O histórico diário brasileiro não precisa da brapi Pro. A brapi vira conferência dessa série. |
| A3 | `regularMarketTime` da brapi v2 é hora da atualização, não do negócio: veio cerca de 40 s antes da chamada, apesar do atraso mínimo de 15 min, e o exemplo da documentação cai num domingo. | Observado | A API não grava esse campo como `tradedAt`. |
| A4 | A v2 troca ticker antigo pelo atual sem avisar por erro (`changed: true`). Em `AXIA6` a **cotação** vem de `AXIA3`, com proporção de 1,1, enquanto o **histórico** continua o da própria `AXIA6`. | Confirmado | Resposta com `changed: true` é recusada, salvo vínculo com vigência cadastrado. |
| A5 | A série diária da brapi traz a barra do pregão em andamento, em ordem decrescente e com data à meia-noite de Brasília. `range=5d` devolveu duas barras. | Observado | Pedir por `startDate` e `endDate` e descartar o dia corrente. |
| A6 | A documentação da Alpaca se contradiz: a página de conta só de papel limita o uso à IEX; a de perguntas frequentes permite SIP histórico sem assinatura com mais de 15 min. | A confirmar | A sonda da onda 0 decide. |
| A7 | O contrato de dados da Alpaca limita a pessoa física a uso pessoal e não comercial, proíbe repasse a terceiros e proíbe entregar os dados a ferramenta de IA que os retenha. Encerrada a conta, manda apagar as cópias em cinco dias úteis. | Confirmado | Com um só usuário (D1), pode ser guardado e exibido a ele. Fica em coleção própria, fora do contexto do Gemini, e desliga sozinho se outra conta for autorizada. |
| A8 | A brapi permite exibir aos usuários do produto, guardar e derivar. Proíbe repassar como feed ou base. Declara que não é distribuidora licenciada da B3. | Confirmado | Compatível com o uso previsto. Nenhuma rota devolve a série bruta em massa. |
| A9 | Com a brapi à frente, toda cotação brasileira teria pelo menos 15 min de atraso. Hoje o Yahoo responde primeiro, com horário do negócio e sessão aberta reconhecida. | Confirmado | Aceito em D3: brapi primeiro, com o atraso escrito na tela. O Yahoo completa as faltas e é a volta rápida. |
| A10 | A rota de cobertura da brapi diz que BOVA11, IVVB11 e WRLD11 não têm carteira (`fundPortfolio: false`), e a documentação de composição usa o WRLD11 como exemplo. | Contradição | A sonda 0.2 decide a onda 7. |
| A11 | Em `/fii/properties`, `propertiesWithVacancy` conta imóveis com o campo preenchido: 36 no HGLG11, onde só 7 têm vacância acima de zero. O resto confere com o plano: 36 imóveis e 2,45% em 30/09/2026. | Observado | A onda 6 conta por conta própria. |

## Onda 0: sondas e decisões

- [ ] 0.1 Titular: criar a conta da Alpaca pelo [guia](../dados-3-exterior/conta-alpaca.md) e rodar a sonda. Anotar só o veredito em `dados-3-exterior/evidencias.md`.
- [ ] 0.2 Titular: com uma chave gratuita da brapi, rodar a [sonda](../dados-2-cotacoes-em-lote/sondas/brapi.mjs). A brapi anuncia 100 pedidos de teste com dados do Pro; a sonda gasta 20. Anotar o veredito em `dados-2-cotacoes-em-lote/evidencias.md`.

## Decisões

Tomadas pelo titular em 29/12/2026, salvo D4.

| Decisão | Resposta | Consequência |
|---|---|---|
| D1 | Por enquanto, só o titular usa o app | A Alpaca pode alimentar fechamento e tela. Autorizar outra pessoa desliga o recurso (dados-3, D3.0) |
| D2 | Assinar a brapi Pro, pelo valor nas ferramentas novas | Assinar ao começar a onda 2, depois da sonda 0.2. Antes disso o código atual não usa o que o plano oferece. A primeira assinatura tem reembolso integral em 7 dias |
| D3 | brapi primeiro nas cotações da B3, como no plano | Padrão `brapi-first` em `pilot` |
| D5 | A matriz de aceite pode mudar | Duas linhas mudam, abaixo |
| D4 | Mudança de retorno pelos fechamentos que faltavam | **Em aberto.** Fica em comparação até a aprovação por janela |

### Matriz de aceite alterada

| Cenário | Antes | Agora |
|---|---|---|
| Sessão desconhecida, horário do negócio ausente | Sem tempo real, sem alerta e sem marcar saldo | Igual |
| Sessão **conhecida** pelo calendário da B3, horário do negócio ausente (brapi) | O mesmo tratamento | O preço marca o saldo **estimado**, com o atraso na tela. Nunca vira fechamento nem entra no retorno |
| Alerta com preço atrasado | Sem alerta | Sem alerta em tempo real. O alvo aparece como "atingido, com atraso de 15 min" |

## Modos de cada recurso

Todos nascem em `legacy`. Um valor desconhecido vale `legacy` e gera aviso no log.

| Configuração | `legacy` | `compare` | `pilot` |
|---|---|---|---|
| `MarketSources:ClosesBr` | Comportamento de hoje | Coleta e grava à parte; o cálculo não lê | O cálculo lê |
| `MarketSources:ClosesUs` | Idem | Idem | Idem |
| `MarketSources:QuotesBr` | Idem | Consulta a brapi em lote e só mede | brapi primeiro; o Yahoo completa |
| `MarketSources:QuotesUs` | Idem | Consulta a IEX e só mede | A IEX preenche as faltas do Yahoo |
| `MarketSources:IncomeBr` | Leitor v1 | Lê v1 e v2, publica v1 | Publica o valor da v2 |
| `MarketSources:ClosesUsAlpaca` | Desligado | Compara com o Yahoo e guarda só o resultado | O cálculo lê a Alpaca primeiro |
| `MarketSources:FiiReports` | Desligado | Coleta e confere com a CVM | O Raio-X mostra |
| `MarketSources:FundHoldings` | Desligado | Coleta e mede cobertura | Risco e Metas mostra |

Passar de `compare` para `pilot` em `ClosesBr`, `ClosesUs` ou `ClosesUsAlpaca` muda retorno. Exige a aprovação D4 registrada na onda 5.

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
| 5. EUA: cotação da sessão pela IEX | dados-3, D3.1b |
| Proventos brasileiros | dados-4 |
| 7. FIIs e ETFs; matriz: VTI e NVDA, 12,14% | dados-6 e dados-7 |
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

[Histórico](https://brapi.dev/docs/acoes/historico) · [Cotação](https://brapi.dev/docs/acoes/cotacao) · [Dividendos](https://brapi.dev/docs/acoes/dividendos) · [Dividendos de FIIs](https://brapi.dev/docs/fiis/dividendos) · [Preços](https://brapi.dev/pricing) · [Termos](https://brapi.dev/legal/terms-of-use) · [Licença e B3](https://brapi.dev/faq/a-brapi-e-distribuidora-licenciada-da-b3) · [Atraso](https://brapi.dev/faq/qual-a-diferenca-real-no-atraso-delay-dos-dados-entre-os-planos) · [Imóveis de FIIs](https://brapi.dev/docs/fiis/imoveis) · [Composição de fundos](https://brapi.dev/docs/fundos/composicao) · [Alpaca: planos](https://docs.alpaca.markets/us/docs/about-market-data-api) · [Alpaca: conta de papel](https://docs.alpaca.markets/us/docs/paper-trading) · [Alpaca: perguntas](https://docs.alpaca.markets/us/docs/market-data-faq) · [Alpaca: barras](https://docs.alpaca.markets/us/reference/stockbars) · [Alpaca: contrato de dados](https://files.alpaca.markets/disclosures/library/Alpaca+-+Market+Data+-+Master+Services+Agreement.pdf)
