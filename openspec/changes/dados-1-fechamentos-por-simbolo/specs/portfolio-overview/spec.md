# Delta: portfolio-overview

## ADDED Requirements

### Requirement: Data dos fechamentos na Visão geral
A Visão geral SHALL informar até que pregão vão os fechamentos usados no retorno e quantos ativos estão sem preço, e SHALL omitir a linha quando a API não publicar a cobertura.

#### Scenario: Ativo sem preço
- **GIVEN** uma cobertura com um ativo em falta
- **WHEN** o investidor abre a Visão geral
- **THEN** a linha mostra a data e "1 ativo sem preço", com acesso a Pendências

#### Scenario: Resposta anterior
- **GIVEN** uma resposta sem `priceCoverage`
- **WHEN** a Visão geral é exibida
- **THEN** a linha não aparece e nada mais muda

### Requirement: Motivo da falta de preço em Pendências
Pendências SHALL agrupar os ativos sem fechamento por motivo, separando o que depende da fonte do que o investidor precisa conferir.

#### Scenario: Falta de câmbio
- **GIVEN** um ativo com o motivo `missing_fx`
- **WHEN** o investidor abre Pendências
- **THEN** o ativo aparece em "aguardando atualização", com a data do último fechamento

#### Scenario: Código não resolvido
- **GIVEN** um ativo com o motivo `unresolved_symbol`
- **WHEN** o investidor abre Pendências
- **THEN** o ativo aparece em "conferir", com a orientação de revisar o código
