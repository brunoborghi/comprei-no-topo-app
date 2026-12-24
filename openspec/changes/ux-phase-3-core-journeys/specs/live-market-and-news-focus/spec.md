## ADDED Requirements

### Requirement: Contexto temporal de mercado
A superfície SHALL distinguir espera e atualização em notícias, agenda e cotações.

#### Scenario: Consulta incompleta
- **WHEN** uma cotação está pendente ou um evento não tem data
- **THEN** a interface sinaliza a lacuna sem fabricar valor, data ou horário de atualização

#### Scenario: Mercado sem variação confirmada
- **WHEN** o índice não tem preço utilizável ou a origem não trouxe variação
- **THEN** a faixa mostra um traço neutro e reserva zero para valor informado

#### Scenario: Leitura temporal e restauração
- **WHEN** a pessoa consulta uma vela e amplia a série
- **THEN** distinguir a atualização da cotação da consulta da série e da vela lida
- **AND** restaurar a janela completa com escala automática sem mudar ativo ou intervalo

### Requirement: Consulta independente de notícias, indicadores e eventos
O app SHALL identificar o contexto temporal, a cobertura e as limitações dos dados nas cinco abas de Notícias e Calendário.

#### Scenario: Fontes em velocidades diferentes
- **WHEN** uma das consultas demora ou falha
- **THEN** exibir as respostas disponíveis, usar skeleton oficial na primeira carga pendente e permitir nova tentativa na fonte com falha
- **AND** preservar o dado anterior somente quando pertencer à mesma consulta

#### Scenario: Manchete ou evento incompleto
- **WHEN** a pessoa abrir uma manchete ou um evento sem data válida
- **THEN** apresentar o detalhe local com indicação da lacuna e somente ações compatíveis com os dados disponíveis

#### Scenario: Série de referência
- **WHEN** Tesouro ou Fluxo B3 retornar uma série ilustrativa
- **THEN** identificá-la antes dos valores e ocultar a ação de aporte do título de referência

#### Scenario: Comparação por período
- **WHEN** a pessoa selecionar um indicador Focus ou mudar o intervalo do fluxo
- **THEN** usar horizontes disponíveis do mesmo boletim e impedir que respostas antigas substituam o intervalo solicitado
- **AND** evitar projeções semanais artificiais e comparações entre frequências incompatíveis
