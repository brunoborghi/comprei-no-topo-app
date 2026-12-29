## ADDED Requirements

### Requirement: Proventos e Extrato na largura toda
Proventos e Extrato MUST ocupar a largura inteira da área útil e refluir pela largura da área. A faixa de indicadores MUST respeitar a largura máxima por item. O gráfico mensal de Proventos MUST dividir a linha com o bloco vizinho em áreas largas, em vez de ocupar a linha sozinho. A tabela do Extrato MUST esticar até a margem direita.

#### Scenario: Proventos em 2560
- **WHEN** Proventos é exibido numa janela de 2560 px
- **THEN** o gráfico mensal divide a linha com o bloco seguinte
- **AND** os indicadores ficam alinhados à esquerda, sem se espalhar

#### Scenario: Extrato em 2560
- **WHEN** o Extrato é exibido numa janela de 2560 px
- **THEN** a tabela "Realizados" vai da margem esquerda à direita da área útil

### Requirement: Extrato vazio com ação
O Extrato sem registros MUST mostrar o vazio com o motivo e uma ação. Com filtro aplicado, a ação MUST limpar o filtro. Sem nenhum registro, a ação MUST levar ao registro.

#### Scenario: Filtro sem resultado
- **WHEN** a busca ou o grupo escolhido não tem registros
- **THEN** o vazio é o de filtro, com uma ação que limpa o filtro

#### Scenario: Carteira sem registros
- **WHEN** a carteira não tem nenhum registro
- **THEN** o vazio é o de primeiro uso, com a ação que abre o registro

### Requirement: Valores do histórico pelos componentes do sistema
O histórico da carteira e o painel do registro MUST mostrar dinheiro, variação, período e paginação pelos componentes do sistema (`CntAmount`, `CntDelta`, `CntDateRange` e o paginador), com a máscara de valores ocultos do próprio componente.

#### Scenario: Painel do registro com valores ocultos
- **WHEN** o painel de um registro é aberto com valores ocultos
- **THEN** valor, quantidade e preço unitário aparecem mascarados, com a mesma largura
- **AND** data, ativo e tipo continuam visíveis

#### Scenario: Data inválida no período
- **WHEN** a pessoa informa um período em que o início vem depois do fim
- **THEN** o erro aparece abaixo do campo, dizendo como corrigir
