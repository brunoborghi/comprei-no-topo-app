# 0002. API .NET 10 no Cloud Run como única porta para mercado e IA

Para quem pensa em chamar uma fonte externa direto do app. Ao fim, você sabe por que não pode e qual é o caminho. A API tem um ADR com o mesmo número, do ponto de vista dela.

- **Estado:** em vigor
- **Data:** 2026-12-20

## Contexto e problema

Cotações, documentos e IA exigem chaves. Uma chave dentro de um app publicado deixa de ser segredo. O servidor da época era o Node do protótipo, com validação de token e limite de uso escritos à mão.

## Opções

- **API .NET 10 com Minimal APIs no Cloud Run.** Escolhida.
- Seguir com o servidor Node do protótipo. Ele continuou por um tempo para evoluir o protótipo; o estudo recomendou o .NET para a produção.
- .NET com controllers MVC. Descartada pelo titular: as Minimal APIs são mais leves e mantêm o OpenAPI nativo.

## Decisão

Mercado, carteira e IA passam pela API, com o token do Firebase. O app não guarda chave de mercado nem de IA. O estudo destacou a validação de token, as políticas de acesso e o limite de uso nativos, e o OpenAPI gerado dos tipos.

## Consequências

- Fonte de mercado nova é trabalho da API primeiro. O app recebe a rota.
- O app tem um cliente HTTP só, que recusa outra origem e cuida do token e da sessão ([Sessão e dados](../arquitetura/sessao-e-dados.md)).
- Sem a API, não há mercado, carteira nem IA. O app mostra a indisponibilidade, e não um dado inventado.
- O contrato entre os dois precisa de conferência própria ([ADR 0006](0006-contratos-num-lugar-so.md)).

## De onde veio

- [Arquitetura da API e carteira](../../openspec/changes/archive/2026-12-20-dotnet10-clean-architecture-and-portfolio-api/design.md), decisões.
- [AGENTS.md](../../AGENTS.md), seção 4, invariante 2.
- Estudo `docs/historico/estudo-dotnet10.md`, no repositório da API, seções 2 e 3.

Conferido em 2027-01-02.
