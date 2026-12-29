# Etapa 2 · 09 · P1 · Identidade dos instrumentos, origem e unidades

## Why

PortfolioUseCases.cs usa mapas por ticker. O catálogo, os produtos privados, as séries e os eventos têm identidades e coberturas distintas. DadosDeMercadoService pode combinar observações com referências.

[Evidência da jornada](../2026-12-29-ux-phase-3-core-journeys/etapa-2-api-mercado.md) · [Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

## What Changes

- Definir identificador de instrumento, emissor, classe, bolsa e moeda, aliases com vigência e identificador de série ou vencimento. Distinguir ativo listado, produto privado, lote e posição. Nunca usar ticker, nome ou sanitização isolados como chave universal.
- Especificar metadados de observação por campo ou grupos homogêneos, incluindo origem, natureza, moeda, unidade, instante econômico, coleta, validade, revisão e cobertura. Declarar política de arredondamento na fronteira de exibição e precisão de armazenamento.
- Introduzir leitores compatíveis para chaves legadas e relatório de ambiguidades antes de migrar. Ensaiar PETR3 e PETR4, troca de código, mesmo símbolo em bolsas distintas, dois CDBs de mesmo emissor e colisão após normalização. Não mesclar automaticamente.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- dados-de-mercado-public-and-dumps — [Critérios específicos](specs/dados-de-mercado-public-and-dumps/spec.md).

## Impact

Pré-requisitos de integração — [01](../2026-12-29-stage-2-01-contracts/tasks.md)

Entregáveis — dicionário de dados e tabela de aliases. Origem nas fases 2,3,4. Verificar os consumidores Flutter, API .NET 10 e web quando utilizarem o mesmo contrato. Preservar infraestrutura e fontes gratuitas. Despesas adicionais dependem de aprovação prévia.
