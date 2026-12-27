## ADDED Requirements

### Requirement: Independência financeira começa pela resposta
A tela MUST abrir com o prazo, o valor necessário e o aporte considerado em uma frase. O valor necessário MUST NOT ser nomeado como patrimônio da pessoa. As premissas MUST permanecer visíveis junto da projeção.

#### Scenario: Meta alcançável no horizonte
- **GIVEN** aporte de R$ 3.000,00 e meta de R$ 2.400.000,00
- **WHEN** a projeção alcança a meta em outubro de 2048
- **THEN** a frase inicial informa o aporte, o valor necessário e `out/2048`

#### Scenario: Meta fora do horizonte
- **WHEN** a projeção não alcança a meta no prazo escolhido
- **THEN** a frase informa isso e indica o que pode ser ajustado

### Requirement: Ações nomeadas em Explorar
Cada ativo em Explorar MUST ter uma ação com texto e reunir as demais em um menu com nomes. Os indicadores do cabeçalho MUST abrir a ajuda.

#### Scenario: Ações no celular
- **WHEN** a pessoa abre o menu de um ativo no celular
- **THEN** encontra `Ver gráfico`, `Criar alerta` e `Registrar compra`

### Requirement: Imposto organizado por ano e etapa
O Imposto de Renda MUST destacar o ano dos fatos e informar o ano da declaração como apoio. O aviso de cálculo auxiliar MUST ficar junto do valor estimado. Cada etapa MUST ter uma ação principal.

#### Scenario: Ano de 2026
- **WHEN** a pessoa consulta 2026
- **THEN** o título mostra `Imposto de 2026` e o apoio informa a declaração em 2027
- **AND** o valor estimado traz o aviso de que não substitui a apuração oficial

## MODIFIED Requirements

### Requirement: Número Mágico a partir do histórico real de proventos
O card `Cotas para comprar mais uma por mês`, conhecido como número mágico, MUST incluir ativos listados com histórico de proventos ou DY disponível. A ajuda MUST citar o nome `número mágico`. O corte rígido `DY > 2` MUST NOT excluir um pagador que já tenha histórico. Se não houver DY nem histórico, o ativo MUST ficar de fora e a UI MUST mostrar empty state honesto, sem inventar rendimento.

#### Scenario: Pagador com histórico e DY ausente
- **GIVEN** um FII da carteira já recebeu proventos e `dy12m` está nulo
- **WHEN** a tela de independência financeira renderiza o card
- **THEN** o ativo aparece no grid com o cálculo baseado no histórico disponível

#### Scenario: Sem pagadores elegíveis
- **GIVEN** a carteira não tem ativo listado com DY nem histórico de proventos
- **WHEN** o card renderiza
- **THEN** o empty state explica que faltam ativos com proventos, sem cards zerados
