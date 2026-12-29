# Etapa 2 · 07 · P0 · Diagnóstico parcial e confirmação administrativa versionada

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/dados-de-mercado-public-and-dumps/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [01](../2026-12-29-stage-2-01-contracts/tasks.md)
- [x] 1.2 Reproduzir com A responde vazio, B expira, C fornece retificação e outro administrador publica antes da confirmação. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Medir latência por origem, cache, cancelamento, limite total e respostas vazias. Definir orçamento menor que o do cliente, paralelismo limitado e retorno por fonte com timeout, indisponível, sem evento ou sucesso.
- [x] 2.2 Fazer preview produzir versão vinculada ao autor, código, janela, fonte, diferenças, revisão de base e validade. Confirmar apenas essa versão com pré-condição e chave de operação. Revalidar RBAC no servidor e bloquear substituição por conjunto incompleto.
- [ ] 2.3 Testar cancelamento e resposta tardia, duas prévias concorrentes, expiração, troca de perfil e replay. Registrar auditoria mínima, preservar eventos fora da janela e validar 249/250/251. Repetir leitura e prévia com fontes autorizadas, escrita só em ambiente isolado.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que uma fonte demora e as demais respondem. Conferir que o diagnóstico devolve resultados úteis dentro do orçamento e identifica a fonte que não concluiu sem afirmar ausência.
- [x] 3.2 Automatizar o cenário em que o cache muda depois da prévia ou a mesma confirmação é repetida. Conferir que uma versão obsoleta não escreve e uma repetição válida não duplica efeitos.
- [x] 3.3 Verificar também o caso de janela parcial e nova revisão. Quando uma fonte possui 251 eventos e o cache contém apenas os primeiros 250, confirmar que o diagnóstico mostra o corte e a confirmação não elimina o evento fora da cobertura.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar diagnóstico por provedor, diff e recibo da prévia.
- [x] 3.5 Ensaiar a reversão. Permitir desligar confirmação mantendo leitura. Conservar a versão anterior dos eventos e restaurar somente a janela afetada.
- [x] 3.6 Rodar `openspec validate stage-2-07-admin-dividends --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.

[Resultados e pendências de homologação](evidencias.md) · [Diagnóstico e recibo](diagnostico.md)
