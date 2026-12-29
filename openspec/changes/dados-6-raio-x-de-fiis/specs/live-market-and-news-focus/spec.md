# Delta: live-market-and-news-focus

## ADDED Requirements

### Requirement: Imóveis e carteira no Raio-X de FIIs
O Raio-X de um FII SHALL mostrar a vacância física, a quantidade de imóveis e os maiores ativos do último informe trimestral, sempre com a data de referência, e MUST NOT tratar campo ausente como zero.

#### Scenario: Fundo de tijolo
- **GIVEN** um informe com 36 imóveis, 7 deles com vacância, e 2,45% de vacância ponderada
- **WHEN** o investidor abre o Raio-X
- **THEN** vê 2,5% de vacância, 36 imóveis, 7 com vacância e a data do informe

#### Scenario: Receita incompleta
- **GIVEN** imóveis cuja participação na receita soma 71%
- **WHEN** a concentração é exibida
- **THEN** a tela informa que o informe cobre 71% da receita

#### Scenario: Vacância não informada
- **GIVEN** um informe sem vacância confiável
- **WHEN** o bloco é exibido
- **THEN** aparece "não informada", sem número

### Requirement: Informe conferido com a CVM
A API SHALL conferir quantidade de imóveis e vacância com o arquivo da CVM antes de publicar o informe de um fundo.

#### Scenario: Divergência
- **GIVEN** um fundo cuja vacância difere em mais de 0,1 ponto percentual do arquivo da CVM
- **WHEN** o informe é coletado
- **THEN** o bloco não é publicado e o motivo fica registrado

#### Scenario: Score preservado
- **GIVEN** um informe novo publicado
- **WHEN** o Score é calculado
- **THEN** o resultado é o mesmo de antes
