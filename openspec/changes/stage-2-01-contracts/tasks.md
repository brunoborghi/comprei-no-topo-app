# Etapa 2 · 01 · P0 · Contratos e mapa das leituras

[Plano de execução](../stage-2-01-contracts/plano.md) · [Estrutura de dados](../stage-2-01-contracts/dados.md)

[Evidências e reversão](evidencias.md) · [Inventário](contratos.csv) · [Campos](campos.csv) · [Medição sintética](medição-base.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/repo-governance-and-cicd/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — Nenhuma. Começar aqui.
- [x] 1.2 Reproduzir com reconcile documentado só no código, leitura de snapshots por dois caminhos e coleção sem consumidor. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Mapear OpenAPI publicado, rotas .NET, aliases e clientes Dart, Firestore e web. Classificar cada diferença como lacuna, alias, projeção lógica ou código sem consumidor. Criar tabela de autoridade por campo e precedência.
- [x] 2.2 Gerar comparação determinística de método, caminho, autenticação, campos obrigatórios, nulos, enums e unidades. Conferir banco nomeado, consolidated/summary, notas e metas. Corrigir primeiro documentação comprovada, sem mover documentos.
- [x] 2.3 Medir chamadas, documentos lidos, bytes, p50/p95 e origem com massas sintéticas de 0, 250, 2 mil e 20 mil movimentos. Separar cache frio e quente. Colocar comparação de contratos na CI com exceções datadas.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que uma rota versionada existe e seu alias atende o cliente anterior. Conferir que ambas são testadas e a divergência conhecida tem responsável e plano de saída.
- [x] 3.2 Automatizar o cenário em que uma coleção lógica aponta para caminho físico diferente ou um campo muda de unidade. Conferir que o verificador sinaliza a diferença sem criar coleção ou aceitar conversão implícita.
- [x] 3.3 Verificar também o caso de compatibilidade das rotas de carteira. Quando a API inclui POST reconcile e PUT valuation mas a cópia do app os omite, confirmar que o inventário registra ambos com caminho, autenticação, versão e cliente, sem criar caminhos duplicados.
- [x] 3.4 Aplicar o [protocolo de validação](../stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar contratos.csv e medição-base.md.
- [x] 3.5 Ensaiar a reversão. Restaurar a cópia contratual anterior se a comparação classificar erroneamente um alias. Não alterar runtime nesta entrega.
- [x] 3.6 Rodar `openspec validate stage-2-01-contracts --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
