# Spec Delta: dados-de-mercado-public-and-dumps

## ADDED Requirements

### Requirement: Boletim Focus ao vivo com cache visível
A aba Focus MUST renderizar as medianas e metadados devolvidos por `GET /api/market/macro`, incluindo horizontes disponíveis, variação semanal e tendência. A UI MUST mostrar a origem e o horário da última atualização e MUST oferecer Atualizar, respeitando o cache do servidor. Séries hardcoded MUST NOT substituir um snapshot Focus presente na resposta.

#### Scenario: Medianas Focus iguais ao snapshot
- **GIVEN** `GET /api/market/macro` devolve Focus com Selic 2026 diferente de 12,25
- **WHEN** o usuário abre a aba Focus
- **THEN** o card de Selic mostra o valor do snapshot, não a constante antiga
- **AND** a tela informa há quanto tempo o dado foi atualizado

### Requirement: Tesouro e Fluxo B3 em superfícies separadas
Tesouro Direto e Fluxo de Investidores B3 MUST ocupar abas ou seções distintas. O Fluxo MUST mostrar totais e série por participante, participação relativa quando o dado existir, seletor `30d` / `12m` / `5y`, cache e Atualizar. Tesouro MUST manter filtros de categoria e o atalho de aporte.

#### Scenario: Abrir só o Fluxo B3
- **GIVEN** o usuário está em Notícias e Focus
- **WHEN** ele abre a superfície de Fluxo B3
- **THEN** a tela mostra o fluxo por participante e o período, sem misturar a lista de títulos do Tesouro
- **AND** um novo acesso dentro do TTL reutiliza o cache e exibe o horário da coleta
