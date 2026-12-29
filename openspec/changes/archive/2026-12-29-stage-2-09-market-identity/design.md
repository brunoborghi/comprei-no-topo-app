# Etapa 2 · 09 · P1 · Identidade dos instrumentos, origem e unidades

## Context

PortfolioUseCases.cs usa mapas por ticker. O catálogo, os produtos privados, as séries e os eventos têm identidades e coberturas distintas. DadosDeMercadoService pode combinar observações com referências.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/dados-de-mercado-public-and-dumps/spec.md)

## Goals / Non-Goals

Todo valor consumido pelos novos contratos deve manter identidade, unidade, origem, natureza e referência temporal rastreáveis sem confundir ausência com zero.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Definir identificador de instrumento, emissor, classe, bolsa e moeda, aliases com vigência e identificador de série ou vencimento. Distinguir ativo listado, produto privado, lote e posição. Nunca usar ticker, nome ou sanitização isolados como chave universal.

Especificar metadados de observação por campo ou grupos homogêneos, incluindo origem, natureza, moeda, unidade, instante econômico, coleta, validade, revisão e cobertura. Declarar política de arredondamento na fronteira de exibição e precisão de armazenamento.

### Exemplo de aceitação

Preparar massa independente com uma ação com ticker antigo e novo, ação preferencial do mesmo emissor e papel estrangeiro homônimo. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| o mesmo emissor possui duas classes de ação e uma delas muda de ticker | os históricos seguem o instrumento correto e dados comuns do emissor podem ser compartilhados sem fundir posições |
| uma resposta contém zero observado, ausência, preço vencido e valor ilustrativo | as quatro situações continuam distinguíveis no JSON, no modelo Dart e nos consumidores |

## Risks / Trade-offs

Introduzir leitores compatíveis para chaves legadas e relatório de ambiguidades antes de migrar. Ensaiar PETR3 e PETR4, troca de código, mesmo símbolo em bolsas distintas, dois CDBs de mesmo emissor e colisão após normalização. Não mesclar automaticamente.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [01](../2026-12-29-stage-2-01-contracts/tasks.md)

Publicar identificadores adicionais e comparar endereçamento antigo e novo. Voltar ao leitor anterior mantendo mapeamento e quarentena de colisões.

Desbloqueia — [10](../2026-12-29-stage-2-10-official-series/tasks.md), [11](../2026-12-29-stage-2-11-income-events/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md), [16](../2026-12-29-stage-2-16-market-catalog/tasks.md), [17](../2026-12-29-stage-2-17-fundamentals/tasks.md), [18](../2026-12-29-stage-2-18-market-freshness/tasks.md), [19](../2026-12-29-stage-2-19-news-calendar/tasks.md), [20](../2026-12-29-stage-2-20-account-targets/tasks.md)
