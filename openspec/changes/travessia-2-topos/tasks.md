# Tarefas

## 0. Aprovação visual (antes de qualquer outra tarefa)
- [x] 0.1 Ler `../travessia-1-motor-e-retrospectiva/direcao-visual.md` e, em `../travessia-1-motor-e-retrospectiva/prototipo/`, `Main.dc.html` (abas Linha e Topos) e `Lembranca.dc.html`.
- [x] 0.2 `CntCrossingFrame` e a extensão de `CntSummitChart` (alfinetes `CntJourneyPin`, faixas por ano, leitura mês a mês), com história e imagens de referência.
- [x] 0.3 Abas Linha e Topos e a linha de lembrança montadas com os dados fictícios do protótipo, sem velas e sem carteira.
- [x] 0.4 Capturas em `evidencias/etapa-0/`: 390, 768 e 1440 px, claro e escuro, com e sem valores ocultos, nas duas vozes.
- [x] 0.5 **Parar e pedir a aprovação do responsável.** As tarefas 1 em diante só começam depois dela.

## 1. Domínio de Ativos
- [ ] 1.1 `readCrossings` com as cinco situações de `design.md` 1. Um teste por linha da tabela, mais: desdobramento entre a compra e hoje, volta em menos de 30 dias, posição encerrada.
- [ ] 1.2 `readDrops` com as regras de `design.md` 2. Testes: episódio aberto não gera nada, venda parcial no meio, dois episódios seguidos, compra durante a queda.

## 2. Motor e carregamento
- [ ] 2.1 Três `JourneyKind` novos e a entrada opcional de `crossings` e `drops` no motor (teste: sem ela, a saída é igual à de `travessia-1`).
- [ ] 2.2 `LoadJourneyCandles`: seleção dos 40 ativos, três em voo, cancelamento, conferência de ticker, reuso por titular, geração e revisão.
- [ ] 2.3 `JourneyBloc`: progresso, falha por ativo, "Reavaliar". `bloc_test` de conta A → saída durante o carregamento → conta B, com respostas tardias nas duas ordens.

## 3. Página
- [ ] 3.1 Três abas preguiçosas; Retrospectiva recebe o conteúdo atual.
- [ ] 3.2 Aba Linha: gráfico com alfinetes por mês, filtro, painel do mês, lista completa. Extensão de `CntSummitPin` se necessária, com história e imagens.
- [ ] 3.3 Aba Topos: cabeçalho, duas seções, rodapé de não avaliadas, vazio.
- [ ] 3.4 Cartões novos da Retrospectiva.
- [ ] 3.5 Textos nas duas vozes.

## 4. Raio-X e Visão geral
- [ ] 4.1 Situação da travessia no bloco de compras do Raio-X (teste de widget com os três casos).
- [ ] 4.2 `JourneyRecall.pick` com as prioridades de `design.md` 7 (testes: compra que perde não entra, folga de 3 dias, dispensada não volta).
- [ ] 4.3 Chave `comprei_no_topo_journey_seen` em `DevicePreferences` e no adaptador (teste de reabertura e do limite de 200).
- [ ] 4.4 Linha da lembrança na Visão geral pela composição de `lib/app` (teste: sem lembrança, altura zero; a Visão geral não pede velas).

## 5. Especificação e documentos
- [ ] 5.1 `openspec validate travessia-2-topos --strict` válido.
- [ ] 5.2 `docs/arquitetura-e-design.md`, seção "Travessia": dono, frequência, custo e descarte do carregamento de velas.
- [ ] 5.3 `docs/design-system/graficos.md`: alfinetes por mês no gráfico da Travessia.

## 6. Verificação
- [ ] 6.1 Comandos de `tool/contracts/README.md`, todos verdes; `node tool/architecture/check.cjs` com a referência vazia.
- [ ] 6.2 Medição com a carteira real: chamadas e tempo total do carregamento, registrados no PR.
- [ ] 6.3 Capturas por teste em `evidencias/`: as três abas em 390 e 1440 px, claro e escuro, com e sem valores ocultos; Raio-X; Visão geral com a lembrança.
- [ ] 6.4 Conferência manual: três compras perto da máxima da carteira real, comparando a data de superação com o gráfico de velas.

## Critérios de aceite
- Abrir a Visão geral não dispara nenhuma chamada de velas a mais.
- Abrir a Travessia duas vezes na mesma sessão dispara as chamadas de velas uma vez.
- Sair da página durante o carregamento cancela as requisições pendentes.
- Nenhum marco é criado para queda ainda não recuperada nem para venda.

## Desvios
Etapa 0:

- **Gráfico irmão.** `CntSummitChart` não foi estendido. Ele é montado sobre `CntChartFrame` e `fl_chart`, com eixo, balão e medição de trecho, e a Linha não usa nada disso. O desenho novo é `CntJourneyChart`, em `lib/core/widgets/charts/`, que reaproveita `WealthPoint`, `CntHighWater`, `CntJourneyPin`, `CntEntrance`, a malha de pontos e as pinturas de `cnt_pin_marks.dart`. Em `CntSummitChart` só mudou o comentário de `pins`.
- **Celular.** O protótipo rola o gráfico na horizontal. Aqui ele cabe na largura, com alfinetes pequenos, porque o arraste do dedo é a leitura mês a mês.
- **Toque nos alfinetes.** O toque vai para o alfinete mais perto, até 22 px, e não para o que está por cima. As setas do teclado também leem os meses.
- **Marcos do protótipo.** Os de renda e hábitos ficaram fora, por serem das mudanças 3 e 4, e o filtro Hábitos também. Entrou "Compra durante queda" em junho de 2026, que o protótipo não tem, para mostrar o alfinete com contagem.
- **Filtro.** `CntFilterChip` e `CntChoiceChips` ganharam uma marca opcional antes do rótulo, para o glifo do grupo. Sem ela, nada muda.
- **Números do museu.** A ordem é contínua entre as duas seções, como no protótipo. "Maior travessia" conta só as superadas.
- **Fora da página.** As abas são slivers para `CntPageScaffold.slivers`. As capturas não trazem o cabeçalho nem as abas, que são da página (tarefa 3.1).
