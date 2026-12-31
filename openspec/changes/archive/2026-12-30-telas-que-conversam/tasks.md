# Tarefas

Oito ondas. A 1 roda sozinha. Da 2 à 7 rodam em paralelo, cada uma num ramo e num PR próprios, depois que a 1 estiver na `main`. A 8 roda por último. Os arquivos de cada onda estão em [design.md](design.md), seção 8.

**Toda onda termina com** `flutter analyze`, `flutter test`, `node tool/design/literals_check.cjs`, `node tool/design/material_check.cjs`, `node tool/design/catalog_check.cjs`, `node tool/architecture/check.cjs` e `openspec validate telas-que-conversam --strict`, tudo verde. Imagens de referência vêm do CI Linux.

**Regras:** nenhuma rota nova, nenhum token novo, nenhum cálculo em `build()`. O texto das frases é o de design.md, seção 3: mudança de texto vira pergunta em [decisoes.md](decisoes.md). Overrides de Categoria A são preservados. Todo widget `Cnt` público novo tem história e imagens clara e escura. O inventário de literais não aumenta. Uma onda do meio não edita `lib/core` nem `app_router.dart`.

**Antes de começar:** `git fetch` e conferir a distância até `origin/main`. Conferir se Q-02 e Q-03 foram respondidas; sem resposta, vale a recomendação escrita, e a onda 8 pede a revisão.

## Onda 1. Núcleo

- [x] 1.1 `CntLeadLine` em `lib/core/widgets/cnt_lead_line.dart` (design 2.1), com história, imagens clara e escura e teste: frase vazia não ocupa espaço, cabeçalho na semântica, não depende de `CntReadings`.
- [x] 1.2 `CntPathList` em `lib/core/widgets/cnt_path_list.dart`, extraído de `journey_note_header.dart` (design 2.2). A Travessia passa a usá-lo. As imagens de referência da Travessia não mudam: se mudarem, a extração está errada.
- [x] 1.3 `CntPathTarget` e `CntPathOpener` no núcleo, fornecidos em `lib/app` (design 2.3). Teste: sem o `CntPathOpener`, o caminho não aparece; com ele, o toque chama `open` com o destino certo. `node tool/architecture/check.cjs` verde.
- [x] 1.4 Funções de frase de todas as telas em `lib/core/utils/cnt_leads.dart`, com os textos de design 3 e as versões seca e descontraída em `CntVoiceCopy` onde houver. Reaproveitar `highWaterReadout` e a frase da Independência, sem duplicar.
- [x] 1.5 Teste de unidade de cada função: caso normal, cada reserva, valores ocultos, singular e plural, e a parte zero que some.
- [x] 1.6 Funções dos caminhos de design 5, puras, com os limites de 25%, 50% e 5 p.p., e teste de cada limite.
- [x] 1.7 `lib/app`: o que as ondas 3 e 5 usam para receber a contagem de compras em travessia de `JourneyTopsCubit`, no molde de `AppJourneyNextStep`. Sem a contagem pronta, devolve nulo.
- [x] 1.8 `CntTerm`: rótulo "Distância do topo" em `distanciaDoPico`, ajuda de `quedaMaxima` citando o topo, "Média mensal" e "Independência financeira" (design 7). Na Travessia, "Renda mensal média" vira "Média mensal".
- [x] 1.9 Verificar no código se "Patrimônio total", "Saldo em ativos", "Patrimônio hoje" e "Saldo da carteira" são a mesma conta. Registrar o que achou em Q-02 e aplicar a recomendação só se forem a mesma.
- [x] 1.10 `docs/design-system/padroes.md` 4.2: a frase de abertura é da página e aparece sempre; título de bloco continua substantivo curto; a frase do gráfico continua opcional. `componentes.md`: `CntLeadLine` e `CntPathList`, com a ordem de abertura de design 4.
- [x] 1.11 `AGENTS.md`, seção 4, item 5, "Vocabulário": uma linha sobre a frase de abertura e os caminhos.

## Onda 2. Visão geral e Pendências

- [x] 2.1 Visão geral: `CntLeadLine` com `highWaterReadout` como primeiro item de `lead`, acima do patrimônio. O bloco do patrimônio e dos indicadores não muda (T-02).
- [x] 2.2 A frase da distância continua também no `Semantics` do gráfico; na tela, o gráfico só a mostra com "Mostrar leitura dos gráficos", como hoje. Teste dos dois casos.
- [x] 2.3 "Progresso FIRE" vira o termo de 1.8 em `overview_sections_operations.dart`.
- [x] 2.4 Pendências: frase com as contagens.
- [x] 2.5 Teste de widget: frase presente com carteira pronta, ausente em carregando, vazio e falha; valores ocultos tiram só o valor do topo. `primeira_dobra_test.dart` continua verde em 390.
- [x] 2.6 Histórias e imagens das duas telas. Imagens: as capturas da onda 8. As telas não têm imagem de referência no repositório.

## Onda 3. Meus ativos e Raio-X

- [x] 3.1 Meus ativos: frase da maior classe acima de "Saldo em ativos". "Distância do topo" usa o termo de 1.8, também na Tabela.
- [x] 3.2 Meus ativos: `CntPathList` com compras em travessia e maior posição (design 5).
- [x] 3.3 Raio-X de ativo na carteira: frase da distância do topo e, havendo, da compra em travessia. Fora da carteira, sem frase. Trocar de ativo não anima.
- [x] 3.4 `purchase_crossings.dart`: "Em travessia há N meses" vira link para a aba Topos, por `CntPathOpener`. "Superada em N meses" continua texto.
- [x] 3.5 Testes de widget das três telas, com valores ocultos e sem a contagem de travessia.
- [x] 3.6 Histórias e imagens.

## Onda 4. Proventos e Extrato

- [x] 4.1 Proventos: frase acima de "Recebido em 2026". O total recebido continua o primeiro número e o a receber, o segundo.
- [x] 4.2 Proventos: caminhos "Próximo pagamento" e "classe que mais paga". O cartão "Próximo degrau" não muda.
- [x] 4.3 Extrato: a linha de contagem vira a frase, com a variante de filtro ativo. Caminho "N pagamentos a receber".
- [x] 4.4 Testes: ano sem renda, ano sem comparação, meses sem pagamento, filtro ativo, valores ocultos.
- [x] 4.5 Histórias e imagens.

## Onda 5. Risco e metas

- [x] 5.1 Frase da concentração em `lead`, com a reserva de menos de três posições.
- [x] 5.2 Cartão da maior queda (design 6), com o componente de gráfico que já existe. Registrar qual foi usado. Usado: `CntSummitChart`.
- [x] 5.3 "Queda máxima" sai do cartão "Volatilidade". Conferir `Volatilidade ao lado da concentração` em 1440 e 2560.
- [x] 5.4 `CntPathList` com desvio da meta, compras em travessia e maior posição.
- [x] 5.5 Testes: sem série do patrimônio, queda zero, valores ocultos, carteira vazia em toda aba (requisito existente).
- [x] 5.6 Histórias e imagens, incluindo 2560.

## Onda 6. Mercado e Panorama

- [x] 6.1 Mercado: a busca vai para `controls`, abaixo da frase. Atalhos de teclado e foco da busca continuam. A busca ficou depois da faixa de índices, e não em `controls` (T-13).
- [ ] 6.2 **Transferida em parte para a mudança da Brapi.** Mercado: frase do ativo selecionado, com as reservas. Caminho para o Raio-X quando o ativo está na carteira. **Parcial:** a frase traz só o peso, e o caminho existe. A máxima entra com a mudança da Brapi (T-12), e o requisito daqui foi reescrito sem ela.
- [ ] 6.3 **Transferida para a mudança da Brapi.** A máxima vem da cotação. Com o campo nulo, vale a reserva. Registrar para a mudança da Brapi que a frase depende desse campo. **Parcial:** `LiveQuoteEntity` não tem esse campo, ao contrário do que esta tarefa dizia. A reserva vale sempre, e o registro está em `docs/design-system/pendencias.md` (T-12).
- [x] 6.4 Panorama: frase em Notícias (manchete do resumo, com a marca de IA) e no Boletim Focus. Demais abas sem frase.
- [x] 6.5 Testes: sem resumo, sem projeção, ativo fora da carteira, troca de ativo.
- [x] 6.6 Histórias e imagens.

## Onda 7. Explorar, Independência e Imposto de Renda

- [x] 7.1 Explorar: a linha de contagem vira a frase em Buscar e em Fundos; frases do Comparador e dos Alertas.
- [x] 7.2 Independência: `CntLeadLine` com a frase de `cnt_readouts.dart` no lugar de "Prazo estimado" (T-06). A linha de premissas continua. Caminho para a aba Renda.
- [x] 7.3 Imposto de Renda: frase com a situação dos meses, acima do passo 1. Caminho para o mês com DARF a pagar.
- [x] 7.4 Testes: filtro sem resultado, comparador vazio, meta além do prazo, ano sem DARF, valores ocultos.
- [x] 7.5 Histórias e imagens.

## Onda 8. Conferência e fechamento

- [x] 8.1 Refazer as 109 capturas com `test/widgetbook/cume_telas_capture.dart` e olhar cada tela principal em 1440 e 390 (design 9).
- [x] 8.2 Uma página com antes e depois das doze telas, para o responsável rever as frases na tela, em especial as do Comparador, dos Alertas e do Boletim Focus (T-05).
- [x] 8.3 Conferir a tabela da entrada: Mercado e Risco e metas agora falam do momento que a entrada atribui a eles. Se não, vira achado.
- [x] 8.4 Quadros na Web em 2560 da Visão geral e de Risco e metas, antes e depois. Medido no simulador (`tool/ux_sim`, `--release`). Números e ressalva em `docs/design-system/pendencias.md`.
- [x] 8.5 Conferir no Chrome, com o build de produção, os links novos: Raio-X para Topos, Risco para Metas, Independência para Renda. Os três abrem a aba certa. Conferido no simulador em `--release`, com dados fictícios. O app publicado, com conta real, não foi aberto.
- [x] 8.6 `docs/design-system/pendencias.md` com o que ficou em aberto, e o registro para a mudança da Brapi das frases de Mercado, Panorama e Explorar.
- [x] 8.8 Aplicar as respostas de Q-02 a Q-21 (T-07 a T-26 em decisoes.md), com testes, documentação e requisitos.
- [x] 8.9 Aplicar as respostas de Q-22 a Q-25 (T-27 a T-30): soma do Extrato e caminho do Mercado ao lado da busca, com testes. T-29 e T-30 não mudam código.
- [x] 8.7 Aplicar os requisitos às especificações e arquivar. As tarefas 6.2 e 6.3 seguem abertas, transferidas para a mudança da Brapi.
