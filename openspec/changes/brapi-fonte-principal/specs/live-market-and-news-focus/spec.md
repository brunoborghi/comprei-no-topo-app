# Spec Delta: live-market-and-news-focus

## MODIFIED Requirements

### Requirement: Consulta independente de notícias, indicadores e eventos
O app SHALL identificar o contexto temporal, a cobertura e as limitações dos dados nas abas de Panorama de mercado.

#### Scenario: Fontes em velocidades diferentes
- **WHEN** uma das consultas demora ou falha
- **THEN** exibir as respostas disponíveis, usar skeleton oficial na primeira carga pendente e permitir nova tentativa na fonte com falha
- **AND** preservar o dado anterior somente quando pertencer à mesma consulta

#### Scenario: Manchete ou evento incompleto
- **WHEN** a pessoa abrir uma manchete ou um evento sem data válida
- **THEN** apresentar o detalhe local com indicação da lacuna e somente ações compatíveis com os dados disponíveis

#### Scenario: Série de referência
- **WHEN** o Fluxo B3 retornar uma série ilustrativa
- **THEN** identificá-la antes dos valores
- **AND** no Tesouro, nenhum título de referência é mostrado

#### Scenario: Comparação por período
- **WHEN** a pessoa selecionar um indicador Focus ou mudar o intervalo do fluxo
- **THEN** usar horizontes disponíveis do mesmo boletim e impedir que respostas antigas substituam o intervalo solicitado
- **AND** evitar projeções semanais artificiais e comparações entre frequências incompatíveis
