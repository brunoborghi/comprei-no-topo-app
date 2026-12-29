# Spec Delta: portfolio-overview

## ADDED Requirements

### Requirement: Pendências sem o atraso normal das fontes
A tela Pendências MUST NOT listar o atraso de até um dia útil na publicação do CDI, do fechamento ou do preço de um ativo.

#### Scenario: Dia corrente
- **GIVEN** uma carteira cujo último CDI e último fechamento são do dia útil anterior
- **WHEN** a tela Pendências é exibida
- **THEN** não há item de CDI, de cotação nem de taxa em atualização

#### Scenario: Atraso real
- **GIVEN** uma carteira cujo último CDI tem mais de um dia útil de atraso
- **WHEN** a tela Pendências é exibida
- **THEN** o item "CDI ainda não publicado" aparece com as datas

### Requirement: Provento sem data separado pelo tempo
A tela Pendências MUST mostrar como automático o provento sem data de pagamento cuja data ex tem até 90 dias, e como item a conferir o que passou desse prazo.

#### Scenario: Evento recente
- **GIVEN** um direito sem data de pagamento com data ex há 30 dias
- **WHEN** a tela Pendências é exibida
- **THEN** ele aparece em "Proventos sem data de pagamento", entre os itens automáticos

#### Scenario: Evento antigo
- **GIVEN** um direito sem data de pagamento com data ex há 200 dias
- **WHEN** a tela Pendências é exibida
- **THEN** ele aparece em "Confira o pagamento de proventos", entre os itens a conferir

### Requirement: Pendências do histórico inteiro
A tela Pendências MUST ler os direitos não resolvidos de `incomeBook.unresolved` quando a resposta traz o campo. Sem o campo, o comportamento anterior MUST ser preservado.

#### Scenario: Direito antigo fora do corte
- **GIVEN** uma resposta com um direito não resolvido em `unresolved` que não está em `rights`
- **WHEN** a tela Pendências é exibida
- **THEN** o direito aparece na lista

#### Scenario: Resposta sem o campo
- **GIVEN** uma resposta sem `incomeBook.unresolved`
- **WHEN** a tela Pendências é exibida
- **THEN** a lista vem de `incomeBook.rights`
