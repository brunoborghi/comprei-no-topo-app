# Etapa 2 · 16 · P1 · Catálogo de FIIs, busca e paginação estável

## Context

MarketProxyService.GetCatalogAsync filtra FIIs após receber fund de FetchBrapiCatalogAsync. A fase 3 encontrou 410 e 431 itens em cargas distintas. O cliente tem teto de 25 páginas. A diferença sozinha não prova perda de fundos.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/list-pagination/spec.md)

## Goals / Non-Goals

A listagem deve usar o universo elegível da revisão consultada e distinguir continuação, fim, erro e total desconhecido.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Definir elegibilidade de FII, ETF e demais classes sem depender somente de sufixo ou preço. Separar total bruto, elegível e desconhecido. Usar catálogo compartilhado por revisão com ordenação secundária pelo ID do instrumento e cursor vinculado aos filtros.

Comparar leitura direta paginada e índice materializado, com custo por atualização, busca, setor e ordenação. Evitar varrer todo o universo na abertura da tela. Invalidar cursor quando a revisão expirar. Manter alias de página numérica durante transição.

### Exemplo de aceitação

Preparar massa independente com FII repetido, fundo não elegível, página vazia, atualização da ordenação e um FII sem preço. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| uma página intermediária só contém ETFs e existe um FII elegível na página seguinte | a continuação é explícita e o FII aparece uma vez no total elegível |
| a origem repete a página ou deixa de responder | a consulta informa interrupção sem declarar fim ou executar laço infinito |

## Risks / Trade-offs

Reproduzir 703 registros brutos em 12 páginas e universo acima de 25 páginas. Intercalar páginas vazias, repetidas, fora de ordem, preço ausente e origem indisponível. Validar contagem de únicos, recuperação, troca de aba e distinção posição versus mercado.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [09](../2026-12-29-stage-2-09-market-identity/tasks.md)

Reativar o leitor anterior com aviso de total parcial e conservar última geração íntegra do catálogo.

Desbloqueia — [17](../2026-12-29-stage-2-17-fundamentals/tasks.md)
