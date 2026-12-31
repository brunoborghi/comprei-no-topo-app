# Plano de execução · Flutter

A [lista de origem](pendencias.md) fixa o escopo inicial. As tarefas funcionais continuam nos arquivos correspondentes. Este plano organiza sua resolução e as lacunas de engenharia encontradas na revisão. Não há autorização implícita para ativar integrações, migrar dados ou encerrar homologação.

## 1. Esteira e padrão comum

- [x] 1.1 Medir CI e CD, conferir checks obrigatórios e registrar como comparar, reverter e acompanhar consumo no [desenho](design.md).
- [x] 1.2 Incluir OpenSpec estrito, controle de arquivos sensíveis e [critérios comuns](../../../CONTRIBUTING.md) para pessoas e assistentes.
- [x] 1.3 Distribuir os arquivos por peso, descobrir os testes Chrome e exigir relatórios de navegador, VM, imagens e integração. Bloquear crescimento dos inventários de design.
- [ ] 1.4 Anexar o primeiro PR verde na nova matriz. Conferir relatórios, segredos ausentes e nenhum deploy em PR. Observar o primeiro CD autorizado e comprovar reaproveitamento ou contingência.
- [ ] 1.5 Comparar pelo menos 20 PRs aprovados e o consumo conforme design. Ajustar pesos ou paralelismo se a fila ou o custo aumentar. Não declarar ganho permanente com uma execução.

## 2. P0 · Integridade, segurança e contrato

- [ ] 2.1 Com a captura publicada pela API irmã, reconciliar cada referência a contrato no inventário, inclusive widget, sinais de retorno e previdência. Comparar `check.cjs --api`, amostras geradas e testes de erro e nulabilidade. Guardar a revisão de cada lado. Não reimplementar o que já está na captura.
- [ ] 2.2 Testar por jornada A → logout → B com rede lenta, mídia, arquivo, cache, widget e confirmação de escrita. Assegurar revogação, máscara visual e semântica, descarte de resposta antiga e nenhum dado privado em logs. Cobrir o visitante desativado e remover a dependência obsoleta de `ContinueAsGuestUseCase` após conferir DI e chamadas.
- [ ] 2.3 Resolver todas as linhas P0 do inventário. Para extrato, patrimônio, edição, recálculo, pendências e previdência, exigir mesmo período, revisão e moeda entre tela, CSV, amostras e resposta. Testar falhas e repetição. A homologação de carteira real depende da API 2.3 e do titular.
- [ ] 2.4 Propor que distribuição de APK sem assinatura estável falhe antes da publicação. Separar debug local de release, comprovar ausência de chave em artefatos e testar o caminho sem credencial antes de alterar o fluxo.

## 3. P1 · Arquitetura, design e legibilidade

- [ ] 3.1 Revisar os 78 arquivos grandes com foco nos 12 acima de mil linhas. Separar desenho, interação, semântica e dados em `cnt_chart_plot`. Separar tokens e construção em `cnt_theme`. Dividir amostras por família. Isolar transporte, leitura e comandos em `portfolio_api_datasource`. Um PR por responsabilidade, com paridade de eventos, JSON e imagens. Documentar por que manter cada exceção.
- [ ] 3.2 Migrar as 42 ocorrências de Material no catálogo por família, com equivalência de foco, estados, dicas e densidade. Reavaliar as 12 exceções do catálogo, preservar zero literais e publicar tokens pelo gerador. Reconciliar o índice histórico de temas e navegação em `openspec/project.md` com tema, rotas e especificações atuais.
- [ ] 3.3 Tratar integralmente [o registro de design](../../../docs/design-system/pendencias.md). Na base indicada, linhas 5–129 cobrem aparelho, peso Web, gráficos, API, decisões e marca. Linhas 130–228 cobrem componentes e escolhas por tela, inclusive R-11 e R-29. Para cada linha, vincular teste, decisão do responsável ou prova de fechamento. Encaminhar campos ausentes à API 3.3.
- [ ] 3.4 Reproduzir cada suspeita do registro nas linhas 229–260. Priorizar gravação com erro, divergência de saldo, produto sem código, moeda, velas 404 e leitor de tela. Corrigir com teste ou registrar reprodução negativa. Preservar os casos já fechados.
- [ ] 3.5 Conferir linhas 261 até o fim do registro, incluindo T-12, larguras de 2560, movimento e respiro. Medir tamanho gzip contra o orçamento, p95 e pior quadro no Raio-X, Proventos e Risco. Testar redução de movimento, foco, escala de 200%, toque e teclado na matriz de navegadores e aparelhos. Documentar cada desvio aceito, com responsável e condição de revisão.
- [ ] 3.6 Resolver todas as linhas P1. Concluir recargas 1A–1D após a fundação da API, medir chamadas e concluir a onda 2 do app antes da retirada na API. Preservar fallback e pausa em segundo plano. Alertas dependem de credenciais e do contrato do servidor. Validar widget, entrada e catálogo com as evidências externas previstas.

## 4. Fecho e manutenção

- [ ] 4.1 Revisar referências externas das actions por SHA, atualizações automatizadas, análise de dependências e detecção de segredos fora do código do PR. Definir política de exceção com motivo, responsável e vencimento. Testar um caso permitido e um bloqueado por controle antes de exigir no ruleset.
- [ ] 4.2 Reconciliar todas as marcações do [inventário](pendencias.md) e as origens arquivadas da própria área. Exigir evidência ou decisão explícita por ID, sem duplicar contagens. Atualizar especificações consolidadas, validar em modo estrito e arquivar somente com as pendências transferidas e rastreáveis.
