# Etapa 2 · 06 · P0 · Importação retomável e conflitos explícitos

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências](evidencias.md) · [Manifesto](manifesto.md) · [Recibos e conflitos](recibos.md)

Aceite técnico local. Em 3.4 resta homologar os controles em navegador autenticado com dados isolados, nos dois temas e tamanhos.

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/ai-and-smart-import-export/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [02](../2026-12-29-stage-2-02-portfolio-coverage/tasks.md), [04](../2026-12-29-stage-2-04-operations/tasks.md)
- [x] 1.2 Reproduzir com 850 linhas organizadas em 400 + 400 + 50, incluindo lançamentos iguais válidos e linha repetida. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Definir manifesto de importação com versão de layout, identificadores de linha e lote, posição original, contagens e resultado. Separar identidade técnica de duplicidade econômica. Propor modo de revisão sem efeito e vínculo com revisão da carteira.
- [x] 2.2 Confirmar linhas e progresso juntos, resolver conflito por decisão explícita e impedir reprocessamento de lote anterior. Diferenciar ignorados, rejeitados, confirmados e não enviados. Validar arquivo adulterado, planilhas múltiplas, datas, separadores, moedas, sinais e taxas.
- [x] 2.3 Integrar resposta e recuperação no SmartImportBloc e conferir CSV, XLSX, JSON e exportação com totais do extrato. Distinguir importação de operações e restauração integral da 05. Cobrir interrupção antes e depois do commit e cancelamento sem reenvio.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que o segundo lote de 400 em 850 linhas foi confirmado e a resposta se perdeu. Conferir que o estado recuperado mostra 800 confirmados e só as 50 linhas faltantes são elegíveis para envio.
- [x] 3.2 Automatizar o cenário em que a segunda parte falha antes de gravar ou duas operações válidas têm os mesmos valores. Conferir que 400 confirmações são mantidas no primeiro caso e as operações distintas não são descartadas silenciosamente no segundo.
- [x] 3.3 Verificar também o caso de identidade de linha alterada. Quando uma linha com mesma chave de importação recebe quantidade diferente, confirmar que o sistema rejeita o conflito sem modificar as linhas anteriores nem avançar o marcador de progresso.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar relatório de conflito por linha e recibos por lote.
- [x] 3.5 Ensaiar a reversão. Suspender novos lotes e manter leitura de progresso. Nunca desfazer uma importação por reset da carteira.
- [x] 3.6 Rodar `openspec validate stage-2-06-import-batches --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
