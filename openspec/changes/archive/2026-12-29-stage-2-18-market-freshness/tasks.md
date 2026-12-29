# Etapa 2 · 18 · P1 · Cotações, macroeconomia, Focus, Tesouro e fluxo

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências locais](evidencias.md) · [Matriz de atualização e proveniência](matriz.md)

Implementação local verificada. Item 3.4 encaminhado para a homologação integrada da [change 23](../2026-12-29-stage-2-23-acceptance/tasks.md). As pendências 14 a 17 permanecem nos respectivos registros.

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/live-market-and-news-focus/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md)
- [x] 1.2 Reproduzir com índice sem fechamento anterior, Focus com novo ano e curva apenas parcialmente atualizada. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Entregar em quotes e candles instante negociado, fuso, sessão, fechamento de referência, moeda, fonte e horário de coleta. Separar última cotação de vela selecionada. Preservar variação nula, zero real e mudança desde o início da série.
- [x] 2.2 Em macro identificar origem por indicador e vértice, frequência, data de publicação e revisão. Em Focus retornar anos dinâmicos e histórico semanal por indicador e ano, substituindo horizontes fixos 2026–2029. Distinguir curva observada de taxa presumida.
- [x] 2.3 Homologar Tesouro por vencimento e natureza do preço, Fluxo com períodos de mesma frequência e total conciliado. Testar janela anterior incompleta, fallback, pregão fechado, preço sem horário, lote de 36 e 71 ativos e troca rápida de intervalo.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que uma única série foi atualizada e as outras usam referência ou estão vencidas. Conferir que o carimbo recente só vale para a série correspondente e nenhuma referência vira cotação operacional.
- [x] 3.2 Automatizar o cenário em que faltam preços de comparação ou dois intervalos têm frequências incompatíveis. Conferir que a variação fica indisponível sem inventar zero, enquanto uma variação medida de zero é mantida.
- [x] 3.3 Verificar também o caso de mudança de ano no focus. Quando a fonte publica um horizonte posterior a 2029 com apenas três observações semanais, confirmar que o novo ano é consultável e o histórico mostra somente as semanas realmente disponíveis.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar matriz de atualização, frequência e proveniência.
- [x] 3.5 Ensaiar a reversão. Reverter por adaptador, servir a última observação válida identificada e bloquear preço operacional sem origem.
- [x] 3.6 Rodar `openspec validate stage-2-18-market-freshness --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
