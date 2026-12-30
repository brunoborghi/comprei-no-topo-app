# Spec Delta: live-market-and-news-focus

## ADDED Requirements

### Requirement: Notícia com tipo, relevância e fontes
A lista de notícias SHALL mostrar, quando a API informar, o tipo de evento, o resumo e o destaque de relevância, SHALL oferecer os filtros de relevância e de tipo, e SHALL avisar quando o resumo foi gerado por IA, com acesso às fontes.

#### Scenario: Notícia gerada
- **WHEN** um item vem marcado como gerado
- **THEN** o painel do item mostra o aviso de resumo gerado por IA e a lista de fontes com link

#### Scenario: Filtro de relevantes
- **WHEN** o titular liga "Relevantes"
- **THEN** a lista é pedida de novo à API com relevância mínima 4

#### Scenario: Item do feed de reserva
- **WHEN** um item vem sem tipo e sem resumo
- **THEN** ele aparece com título, veículo e hora, sem selo vazio

### Requirement: Estado da data na agenda de resultados
O calendário SHALL distinguir data confirmada de estimada nos resultados, SHALL mostrar a data anterior quando houver remarcação e SHALL listar subscrições com o período de negociação.

#### Scenario: Data estimada
- **WHEN** um resultado vem com a confirmação `estimated`
- **THEN** o item mostra "estimada" junto da data

#### Scenario: Subscrição
- **WHEN** a API devolve uma subscrição de um ativo da carteira
- **THEN** o calendário a mostra na categoria Subscrições, com início, fim e preço

### Requirement: Curva de juros com dado de fonte
A aba Economia SHALL desenhar a curva de juros quando a API devolver pontos, com a data de referência, e SHALL desenhar juro real e inflação implícita só nos prazos em que vierem.

#### Scenario: Ponto sem juro real
- **WHEN** um prazo vem só com a taxa prefixada
- **THEN** a linha prefixada passa pelo ponto
- **AND** a linha de juro real não tem ponto nesse prazo
