# Delta: assets-and-custom-curves

## ADDED Requirements

### Requirement: Painel antes de comprar
O formulário de lançamento MUST mostrar, na compra de ativo listado com ativo, quantidade e preço válidos, um painel calculado no app com o antes e o depois do peso do ativo, do peso da classe ao lado da meta, do preço médio e do progresso do Magic Number, e com a distância do preço digitado para a máxima de 52 semanas. O painel MUST recalcular a cada mudança dos campos, sem chamada de IA. Uma linha sem dado MUST ficar ausente, e MUST NOT aparecer como zero.

#### Scenario: Compra que aumenta o peso
- **GIVEN** um ativo com 8% da carteira
- **WHEN** a pessoa digita uma compra que leva o ativo a 11%
- **THEN** o painel mostra "8% → 11%" no peso do ativo

#### Scenario: Primeira compra do ativo
- **GIVEN** um ativo que não está na carteira
- **WHEN** a pessoa digita a compra
- **THEN** o peso aparece a partir de 0%
- **AND** a linha do preço médio mostra só o valor depois

#### Scenario: Sem a máxima de 52 semanas
- **GIVEN** um ativo sem a máxima disponível
- **WHEN** o painel é exibido
- **THEN** a linha da distância da máxima não existe

#### Scenario: Valores ocultos
- **GIVEN** o modo de privacidade ativo
- **WHEN** o painel é exibido
- **THEN** o preço médio e o Magic Number aparecem mascarados
- **AND** os pesos e a distância da máxima continuam visíveis

#### Scenario: Venda e previdência
- **WHEN** o tipo do lançamento é venda, ou a classe é Previdência e outros
- **THEN** o painel não aparece

### Requirement: Painel sem bloqueio
O painel antes de comprar MUST NOT acrescentar etapa, confirmação nem toque ao registro da compra, e MUST NOT impedir a gravação. Ele MUST marcar, com texto e glifo além da cor, a compra que leva o ativo a 25% ou mais da carteira e a compra a 5% ou menos da máxima de 52 semanas.

#### Scenario: Compra perto da máxima
- **GIVEN** um preço digitado 3% abaixo da máxima de 52 semanas
- **WHEN** o painel é exibido
- **THEN** a linha traz a marca "A 3% da máxima de 52 semanas"
- **AND** o botão de gravar continua habilitado, com o mesmo texto

#### Scenario: Mesmos toques
- **WHEN** a pessoa registra uma compra com o painel visível
- **THEN** a compra é gravada com o mesmo número de toques de antes desta mudança

### Requirement: Tese do ativo
O Raio-X de um ativo da carteira MUST permitir escrever, editar e apagar uma tese de até 240 caracteres, uma por ativo, guardada na conta e disponível em outro aparelho. O campo MUST informar que a frase é enviada à IA junto com dados públicos do ativo. Uma falha de gravação MUST manter o texto digitado e MUST NOT ser apresentada como sucesso. O texto não gravado MUST continuar ao trocar de aba, até ser gravado ou descartado, e MUST NOT sair do aparelho nem aparecer para outro titular.

#### Scenario: Trocar de aba com texto não gravado
- **GIVEN** uma tese digitada e não gravada
- **WHEN** a pessoa troca de aba no Raio-X e volta
- **THEN** o campo continua aberto com o texto digitado
- **AND** nenhum pedido de gravação foi feito

#### Scenario: Escrever a tese
- **GIVEN** um ativo da carteira sem tese
- **WHEN** a pessoa escreve a tese e grava
- **THEN** a tese aparece no Raio-X do ativo

#### Scenario: Falha ao gravar
- **WHEN** a gravação da tese falha
- **THEN** o campo continua aberto com o texto digitado
- **AND** a página informa a falha e oferece tentar de novo

#### Scenario: Ativo fora da carteira
- **WHEN** o Raio-X de um ativo que não está na carteira é aberto
- **THEN** o bloco da tese não aparece

#### Scenario: Edição em dois aparelhos
- **GIVEN** a tese alterada no celular
- **WHEN** a pessoa grava na Web uma edição feita sobre a versão anterior
- **THEN** a gravação é recusada
- **AND** a página mostra a versão atual e mantém o texto digitado para nova tentativa

### Requirement: Conferência da tese a cada balanço
Ao abrir o Raio-X de um ativo com tese, o app MUST pedir a conferência, e MUST exibir a situação ("De pé", "Em dúvida", "Quebrada" ou "Sem dado para conferir") com glifo, o motivo rotulado como gerado por IA, o período de referência e a data. O app MUST oferecer "Conferir de novo". O motivo MUST NOT dizer para comprar, vender ou manter.

#### Scenario: Balanço novo
- **GIVEN** uma tese conferida contra o terceiro trimestre e o quarto trimestre já publicado
- **WHEN** o Raio-X é aberto
- **THEN** a situação exibida é a da conferência contra o quarto trimestre

#### Scenario: Sem balanço novo
- **GIVEN** uma tese já conferida contra o trimestre mais recente
- **WHEN** o Raio-X é aberto de novo
- **THEN** a mesma situação aparece, com a mesma data de conferência

#### Scenario: Classe sem dado público
- **GIVEN** uma tese de um ativo de cripto
- **WHEN** o Raio-X é aberto
- **THEN** a situação é "Sem dado para conferir"

#### Scenario: Motivo reprovado
- **GIVEN** um motivo com o texto "recomendo vender"
- **WHEN** a resposta é lida
- **THEN** o motivo não é exibido
- **AND** a tese continua visível, com a situação anterior

### Requirement: Balanço em linguagem simples
O Raio-X de uma ação brasileira com demonstrativo trimestral MUST oferecer o bloco "Último balanço", com manchete, três mudanças, um ponto de atenção, o trimestre de referência e o rótulo de IA. Para ativo da carteira o bloco MUST ser pedido ao abrir Fundamentos; para os outros, só por ação da pessoa. Quando o ativo está na carteira, o bloco MUST trazer o peso dele em frase calculada pelo app.

#### Scenario: Ativo da carteira
- **GIVEN** uma ação da carteira com 8% do saldo
- **WHEN** a aba Fundamentos do Raio-X é aberta
- **THEN** o bloco mostra o resumo do último trimestre
- **AND** a frase "Pesa 8% da sua carteira" aparece abaixo

#### Scenario: Ativo fora da carteira
- **WHEN** a aba Fundamentos de uma ação fora da carteira é aberta
- **THEN** o bloco mostra o botão "Resumir balanço", sem pedido automático

#### Scenario: Sem demonstrativo trimestral
- **GIVEN** um ativo sem demonstrativo trimestral
- **WHEN** a aba Fundamentos é aberta
- **THEN** o bloco não aparece
