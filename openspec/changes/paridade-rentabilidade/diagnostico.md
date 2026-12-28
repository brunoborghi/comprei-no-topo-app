# Diagnóstico (Onda 0)

Leitura de produção em 28/12/2026: código da API em `main`, documentos compartilhados de mercado no Firestore, registros do Cloud Run e a fonte pública de eventos. Nada foi alterado. Os ativos são descritos por tipo.

## 0.1 Busca de eventos com faixa de dez anos

**A fonte responde.** Consultada diretamente, a fonte de eventos devolve em menos de meio segundo, para dez anos, os proventos e os desdobramentos corretos de uma ação da B3 com desdobramento em 2021, de uma ação da B3 com bonificações e de uma ação dos EUA com desdobramento em 2022. A faixa não é o problema.

**Causa raiz encontrada: toda chamada ao brapi falha antes de sair.** Os registros do Cloud Run mostram, a cada reconciliação e a cada consulta de eventos, o erro `Request headers must contain only ASCII characters` em todas as requisições a `brapi.dev` (247 ocorrências no minuto da reconciliação). O token vai no cabeçalho `Authorization` (`MarketProxyService.Brapi.cs:26, 65, 166`). O segredo `BRAPI_TOKEN` contém um caractere fora do ASCII. O valor do segredo não foi lido.

Consequências:
- nenhum evento de fonte `brapi` existe no cache nem no livro de proventos;
- a política de novas tentativas repete cada chamada, e o `Task.WhenAll` de `GetCorporateEventsAsync` espera o brapi até o limite de 4 s do ticker;
- a reconciliação de produção levou 15,7 s, acima do orçamento de 15 s do bloco de mercado (`ReconcilePortfolioUseCase.cs:48`).

**Efeito observado no cache.** Logo após a reconciliação:
- o documento de eventos da ação com desdobramento em 2021 tinha só dez eventos da B3, o mais antigo de 2025, gravado no minuto da reconciliação. A coleta parcial substituiu o histórico (C5 confirmado);
- os documentos de duas ações gravados na véspera tinham só eventos da B3 e, por terem menos de 24 h, foram usados como completos;
- os documentos das ações que só têm eventos na fonte de mercado não tinham eventos; foram preenchidos depois, por uma consulta de cinco anos feita durante esta investigação.

A lista vazia fica em memória por 6 h sob a chave da faixa (`CorporateEvents.cs:232, 316`), o que explica a consulta de dez anos vazia e a de cinco anos preenchida no mesmo instante.

Não foi provado qual passo descarta o resultado da fonte de mercado quando ela responde e o brapi falha. A hipótese é o cancelamento do ticker aos 4 s. A Onda 1 começa por um teste que reproduz esse caso.

## 0.2 Documentos de eventos

Confirmado: nenhum documento guarda a faixa coberta. Os campos são `ticker`, `eventsCount`, `updatedAt` e `events`. Não havia desdobramento duplicado nos documentos lidos; o defeito de duplicação segue confirmado só no código.

Uma bonificação de 1% aparece no feed quatro dias antes do lançamento do livro, dentro da janela de conciliação.

## 0.3 Base dos fechamentos mensais

**A base difere por ticker, e a premissa de `retornos-cripto-e-desdobramentos` está errada para a B3.**

- Ação da B3 com desdobramento 1:3 em 2021: fechamentos de 54,62 e 51,50 nos dois meses anteriores e 17,54 no mês do evento. **Base bruta.**
- Fundo da B3 com desdobramento 1:10 em 2021: 112,00 antes e 9,68 depois. **Base bruta.**
- Ação dos EUA com desdobramento 1:20 em 2022: 109,37 antes e 116,64 depois. **Base ajustada.**
- Ação dos EUA com grupamento 10:1 em 2024: 32,90 antes e 23,65 depois. **Base ajustada.**

Nos documentos da B3, só os doze meses de 2026 têm origem registrada (`b3.raw`); os 72 anteriores não têm origem e também são brutos. Nos dos EUA, nenhum mês tem origem.

Consequência: `SplitAdjustedCloses = true` para todos os tickers é incorreto. Para a B3, a quantidade da época vezes o fechamento bruto já é o saldo certo, e nenhum fator deve ser aplicado. `RawCloseTickers` existe no contexto mas nenhum código de produção o preenche.

## 0.4 Tesouro

O snapshot `treasury` tem o alias do título do titular, com preço. O mapeamento e a coleta estão certos. O preço é rejeitado em `PortfolioConsolidationEngine.cs:416-420`, pela exigência de o histórico mensal ter o mês de corte com valor igual ao preço atual.

## 0.5 Corte de 500

O corte ocorre depois dos totais e depois da construção do relatório de retornos: `ObservedReturns.Build` recebe a lista completa (`PortfolioConsolidationEngine.cs:624-632`). Não afeta a rentabilidade. Descartado.

## Verificações adicionais

- **Renda fixa com resgates e reaplicações:** a rentabilidade por cota do próprio ativo fica a menos de 1 ponto da referência; o resumo gerencial mensal fica 9 pontos acima. O Dietz mensal é a causa (C9 confirmado).
- **Previdência:** a curva está só no cadastro do ativo; nenhum lançamento tem curva (C8 confirmado).
- **PTAX:** a data da última PTAX usada coincide com a última operação em dólar. Não há defasagem.
- **Direitos sem pagamento:** o único ativo dos EUA com eventos no cache no momento da reconciliação tem todos os direitos `missing_payment`, de fonte de mercado. Os demais não têm direito algum.

## Ação que depende do titular

Regravar o segredo `BRAPI_TOKEN` no Secret Manager com o valor exato do token, sem espaço, quebra de linha ou marca de ordem de bytes, e publicar uma nova revisão do serviço. O código passa a rejeitar o token inválido na inicialização (Onda 1), mas não substitui a correção do segredo.
