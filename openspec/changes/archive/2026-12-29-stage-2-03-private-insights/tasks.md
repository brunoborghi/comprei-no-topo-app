# Etapa 2 · 03 · P0 · Isolamento das consultas de IA e dados privados

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências](evidencias.md) · [Matriz de isolamento](matriz-isolamento.md) · [Relatório de colisões](relatorio-colisoes.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/ai-and-smart-import-export/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [01](../2026-12-29-stage-2-01-contracts/tasks.md)
- [x] 1.2 Reproduzir com duas alocações diferentes com mesmo prefixo de símbolos, mesma notícia inicial e marcador sintético por conta. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Mapear ciclo de vida do cache, identidade autenticada, entradas efetivas e políticas de retenção. Separar contexto público, prompts personalizados e arquivos. Testar com provedor falso sem remeter dados reais.
- [x] 2.2 Desabilitar reúso compartilhado de saída personalizada. Se houver benefício medido, isolar por proprietário, versão de modelo, versão de prompt, conjunto de dados e entradas normalizadas completas. Tornar indisponibilidade explícita e expirar entradas antigas.
- [x] 2.3 Preservar importação sem cache de conteúdo. Documentar recortes de planilha e cobertura da análise. Usar derivação local de campos mínimos, logs sem texto livre e descarte ao trocar de conta. Proibir efeitos de escrita a partir de respostas de IA.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que duas contas têm seis códigos e manchete iguais mas alocações sintéticas distintas. Conferir que a segunda resposta não contém marcadores privados da primeira.
- [x] 3.2 Automatizar o cenário em que preço arredondado é igual e a DRE ou a referência da análise mudou. Conferir que não ocorre reutilização de parecer anterior e dados insuficientes permanecem sinalizados.
- [x] 3.3 Verificar também o caso de troca de usuário durante a geração. Quando a sessão muda antes da conclusão de um briefing personalizado, confirmar que a nova sessão não recebe o resultado pendente e nenhum prompt pessoal permanece em cache global ou logs.
- [x] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar matriz de isolamento e relatório de colisões.
- [x] 3.5 Ensaiar a reversão. Desligar o cache personalizado, invalidar a geração anterior e manter telas de dados operantes sem IA.
- [x] 3.6 Rodar `openspec validate stage-2-03-private-insights --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
