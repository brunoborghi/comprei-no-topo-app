## ADDED Requirements

### Requirement: Constância de aportes
O sistema MUST calcular a sequência de meses com aporte a partir do histórico da carteira, sem gravar nada. Um mês sem aporte MUST ser perdoado quando não houve outra folga nos 11 meses anteriores. O mês corrente sem aporte MUST NOT quebrar a sequência.

#### Scenario: Uma folga em doze meses
- **GIVEN** aportes em 11 de 12 meses consecutivos, com um mês sem aporte no meio
- **WHEN** a constância é calculada
- **THEN** a sequência atravessa o mês sem aporte
- **AND** esse mês aparece como folga no calendário

#### Scenario: Dois meses seguidos sem aporte
- **GIVEN** dois meses consecutivos sem aporte
- **WHEN** a constância é calculada
- **THEN** a sequência termina no último mês com aporte antes deles

#### Scenario: Mês corrente
- **GIVEN** uma sequência de 8 meses e o mês corrente ainda sem aporte
- **WHEN** a constância é exibida
- **THEN** a sequência atual é de 8 meses

#### Scenario: Retirada
- **GIVEN** um mês com retirada e sem entrada de dinheiro
- **WHEN** a constância é calculada
- **THEN** esse mês não conta como mês com aporte

### Requirement: Fechamento mensal
O sistema MUST oferecer, a partir do dia 1, o fechamento do mês anterior em quatro passos: proventos, aporte, alocação e imposto. O fechamento MUST poder ser concluído mesmo com um passo sem dado. A situação do imposto MUST ser a mesma que Imposto de Renda mostra para o mês. Só o mês anterior e o que veio antes dele MUST poder ser fechados, e um mês fechado MUST NOT ser reaberto.

#### Scenario: Fechamento completo
- **GIVEN** o dia 3 de dezembro e novembro ainda não fechado
- **WHEN** a pessoa percorre os quatro passos e confirma
- **THEN** novembro passa a constar como fechado

#### Scenario: Relatório fiscal indisponível
- **GIVEN** a falha da leitura do relatório fiscal
- **WHEN** a pessoa chega ao passo de imposto
- **THEN** o passo mostra "A conferir"
- **AND** o fechamento pode ser concluído

#### Scenario: A mesma situação de Imposto de Renda
- **GIVEN** um mês que Imposto de Renda mostra como "Sem DARF", ainda que provisório
- **WHEN** a pessoa chega ao passo de imposto e fecha o mês
- **THEN** o passo mostra "Sem DARF"
- **AND** o fechamento guarda a mesma situação

#### Scenario: Detalhes com valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** a pessoa percorre os passos
- **THEN** o total e os pagamentos do mês aparecem mascarados
- **AND** os pesos, as metas e os desvios das classes continuam visíveis

#### Scenario: Sem metas por classe
- **GIVEN** uma carteira sem metas de alocação
- **WHEN** a pessoa chega ao passo de alocação
- **THEN** o passo informa que não há meta
- **AND** o fechamento não conta para a sequência de meses dentro da meta

#### Scenario: Mês antigo
- **GIVEN** o mês de setembro não fechado e a data atual em dezembro
- **WHEN** a aba Hábitos é exibida
- **THEN** setembro não é oferecido para fechamento

### Requirement: Registro do fechamento sem valores
O registro do fechamento MUST conter só a data, situações e percentuais. Ele MUST NOT conter valores em reais nem quantidades. A gravação MUST preservar os demais dados da Travessia e do documento do titular, e MUST recusar um mês já fechado.

#### Scenario: Mesmo mês em dois aparelhos
- **GIVEN** novembro fechado no celular
- **WHEN** a pessoa tenta fechar novembro na Web com a tela ainda aberta
- **THEN** a gravação é recusada
- **AND** a página recarrega e mostra novembro como fechado

#### Scenario: Sem rede
- **WHEN** a gravação do fechamento falha
- **THEN** o mês continua disponível para fechamento
- **AND** a página informa a falha, sem indicar sucesso

### Requirement: Sequências a partir dos fechamentos
O sistema MUST criar marcos para meses fechados em sequência, para fechamentos seguidos com a carteira dentro da meta, para doze fechamentos seguidos com o imposto em dia e para o primeiro fechamento em que um ativo atingiu o Magic Number. Esses marcos MUST contar só a partir dos fechamentos gravados, e MUST NOT ser estimados para meses anteriores.

#### Scenario: Três meses fechados
- **GIVEN** os fechamentos de setembro, outubro e novembro
- **WHEN** os marcos são calculados
- **THEN** existe um marco de três meses fechados em sequência

#### Scenario: Carteira antes do primeiro fechamento
- **GIVEN** uma carteira com cinco anos de história e nenhum fechamento
- **WHEN** os marcos são calculados
- **THEN** não existe marco de carteira dentro da meta nem de imposto em dia

### Requirement: Hábitos sem pressão
A Travessia MUST NOT emitir notificação do sistema, e MUST NOT destacar o fim de uma sequência com cor de erro, contagem regressiva ou lembrança na Visão geral.

#### Scenario: Sequência encerrada
- **GIVEN** uma sequência de 9 meses que terminou
- **WHEN** a aba Hábitos é exibida
- **THEN** a maior sequência mostra 9 meses
- **AND** a Visão geral não mostra lembrança sobre o fim da sequência

### Requirement: Anéis de aporte com alternativa em lista
A constância MUST ser exibida em anéis, um por ano, com um segmento por mês em três estados (aporte, folga, sem aporte). Cada mês MUST ser alcançável pelo leitor de tela com o nome do mês e o estado. A aba MUST oferecer os mesmos meses em lista, e a lista MUST ser a apresentação padrão em telas estreitas e com escala de texto ampliada.

#### Scenario: Leitor de tela em um mês
- **WHEN** o leitor de tela alcança o segmento de março de 2026
- **THEN** ele anuncia "Março de 2026: aporte"

#### Scenario: Tela estreita
- **GIVEN** uma tela com menos de 480 px de largura
- **WHEN** a aba Hábitos é aberta
- **THEN** a constância aparece em lista
- **AND** a pessoa pode alternar para os anéis
