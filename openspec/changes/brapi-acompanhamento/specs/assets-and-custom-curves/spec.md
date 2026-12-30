# Spec Delta: assets-and-custom-curves

## ADDED Requirements

### Requirement: Notícias e próximo resultado no Raio-X
O Raio-X SHALL mostrar as notícias mais recentes do ativo e, para ações da B3, a data do próximo resultado com a indicação de estimada quando for o caso.

#### Scenario: Próximo resultado estimado
- **WHEN** a agenda traz o próximo resultado do ativo com data estimada
- **THEN** o cabeçalho mostra a data e "estimada"

#### Scenario: Sem notícias
- **WHEN** a API não devolve notícias do ativo
- **THEN** a seção de notícias não aparece

### Requirement: Controle da companhia no Raio-X
O Raio-X de uma ação da B3 SHALL mostrar as negociações de administradores por mês e grupo e os maiores acionistas com o free float, com a data de referência, sem cor de ganho e perda.

#### Scenario: Mês com compras e vendas
- **WHEN** a API devolve compras da diretoria e vendas do conselho no mesmo mês
- **THEN** o mês mostra as duas barras, em sentidos opostos

#### Scenario: Sem dado
- **WHEN** a API responde que a leitura não se aplica ao ativo
- **THEN** a seção não aparece

### Requirement: Opções no Raio-X
Para ativo com opções, o Raio-X SHALL mostrar a volatilidade implícita com a posição na janela e a data do pregão, e SHALL abrir a grade de opções por vencimento e tipo em painel lateral.

#### Scenario: Ativo sem opções
- **WHEN** a API devolve a lista de vencimentos vazia
- **THEN** a seção de opções não aparece

#### Scenario: Série sem volatilidade
- **WHEN** uma série vem sem volatilidade implícita
- **THEN** a linha mostra preço e contratos em aberto, com "—" na volatilidade e no delta
