# Etapa 2 · 09 · P1 · Identidade dos instrumentos, origem e unidades

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/dados-de-mercado-public-and-dumps/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [01](../2026-12-29-stage-2-01-contracts/tasks.md)
- [x] 1.2 Reproduzir com uma ação com ticker antigo e novo, ação preferencial do mesmo emissor e papel estrangeiro homônimo. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Definir identificador de instrumento, emissor, classe, bolsa e moeda, aliases com vigência e identificador de série ou vencimento. Distinguir ativo listado, produto privado, lote e posição. Nunca usar ticker, nome ou sanitização isolados como chave universal.
- [x] 2.2 Especificar metadados de observação por campo ou grupos homogêneos, incluindo origem, natureza, moeda, unidade, instante econômico, coleta, validade, revisão e cobertura. Declarar política de arredondamento na fronteira de exibição e precisão de armazenamento.
- [x] 2.3 Introduzir leitores compatíveis para chaves legadas e relatório de ambiguidades antes de migrar. Ensaiar PETR3 e PETR4, troca de código, mesmo símbolo em bolsas distintas, dois CDBs de mesmo emissor e colisão após normalização. Não mesclar automaticamente.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que o mesmo emissor possui duas classes de ação e uma delas muda de ticker. Conferir que os históricos seguem o instrumento correto e dados comuns do emissor podem ser compartilhados sem fundir posições.
- [x] 3.2 Automatizar o cenário em que uma resposta contém zero observado, ausência, preço vencido e valor ilustrativo. Conferir que as quatro situações continuam distinguíveis no JSON, no modelo Dart e nos consumidores.
- [x] 3.3 Verificar também o caso de ambiguidade de identidade. Quando o mesmo símbolo está ativo em duas praças e a consulta omite a praça, confirmar que o serviço pede desambiguação ou devolve candidatos sem juntar as séries das duas listagens.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar dicionário de dados e tabela de aliases.
- [ ] 3.5 Ensaiar a reversão. Publicar identificadores adicionais e comparar endereçamento antigo e novo. Voltar ao leitor anterior mantendo mapeamento e quarentena de colisões.
- [x] 3.6 Rodar `openspec validate stage-2-09-market-identity --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.

[Resultados e limites do aceite](evidencias.md) · [Dicionário](dicionario.md) · [Aliases](aliases.csv) · [Quarentena](ambiguidades.csv)
