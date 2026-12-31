# Spec Delta: portfolio-client

## ADDED Requirements

### Requirement: Configuração da plataforma na administração
A área administrativa SHALL listar as configurações da plataforma por grupo, com valor atual, origem, padrão, mínimo e máximo, e SHALL permitir alterá-las com revisão antes de salvar.

#### Scenario: Alterar um tempo
- **GIVEN** o administrador na aba Configurações
- **WHEN** ele muda o intervalo de recarga da B3 e aciona "Revisar e salvar"
- **THEN** a revisão mostra o valor atual e o novo
- **AND** depois de salvar, a linha mostra o novo valor com a origem "Plataforma"

#### Scenario: Valor recusado pela API
- **WHEN** a API recusa um valor por estar fora do limite
- **THEN** o erro aparece na linha da chave, com o limite aceito, e nada é gravado

#### Scenario: Configuração alterada por outra pessoa
- **WHEN** a API responde que a revisão mudou
- **THEN** a tela avisa, recarrega os valores e mantém as alterações pendentes para nova revisão

#### Scenario: Voltar ao padrão
- **WHEN** o administrador aciona "Voltar ao padrão" numa chave e salva
- **THEN** a linha mostra o valor padrão e a origem deixa de ser "Plataforma"

#### Scenario: Plataforma ignorada pelo deploy
- **WHEN** a API informa que a configuração da plataforma está desligada
- **THEN** a aba mostra os valores em uso e o motivo, sem oferecer edição

### Requirement: Acesso gerido na administração
A área administrativa SHALL mostrar os e-mails liberados e os administradores, permitir incluir e remover, e SHALL manter travados os itens definidos no deploy e o e-mail de quem está usando.

#### Scenario: Liberar um e-mail
- **WHEN** o administrador inclui um e-mail válido em Liberados
- **THEN** o e-mail aparece na lista depois da confirmação da API

#### Scenario: Próprio e-mail
- **WHEN** o administrador vê o próprio e-mail na lista de administradores
- **THEN** a ação de remover não está disponível e a tela diz por quê

### Requirement: Consumo e histórico na administração
A área administrativa SHALL mostrar o consumo da BRAPI por dia e por classe de uso e o uso da IA por dia, em até 90 dias, com os mesmos números em tabela, e SHALL mostrar o histórico de alterações da configuração.

#### Scenario: Trinta dias de consumo
- **WHEN** o administrador abre Consumo com 30 dias
- **THEN** a tela mostra o restante do mês, os enviados de hoje sobre o teto e uma barra por dia dividida por classe
- **AND** a tabela abaixo traz os mesmos números

#### Scenario: Sem histórico ainda
- **WHEN** a API devolve só o dia de hoje
- **THEN** a tela mostra o dia de hoje e informa que o histórico começa a partir dele

#### Scenario: Histórico de alterações
- **WHEN** o administrador abre Histórico
- **THEN** cada revisão mostra quando, quem e, por chave, o valor anterior e o novo

### Requirement: Chaves da plataforma respeitadas no app
O aplicativo SHALL refletir as chaves da configuração: aviso de manutenção, importação e lançamento pausados, e recursos desligados fora do menu, de Mais e da busca.

#### Scenario: Manutenção ligada
- **WHEN** a configuração traz manutenção ligada
- **THEN** o shell mostra o aviso de manutenção em todas as telas

#### Scenario: IA desligada
- **WHEN** a configuração traz a IA desligada
- **THEN** os cartões de análise por IA não aparecem

#### Scenario: Recurso desligado
- **WHEN** a configuração traz o simulador de independência desligado
- **THEN** o destino não aparece no menu nem na busca, e a rota direta mostra o estado restrito

### Requirement: Padrões financeiros de fonte única
O aplicativo SHALL usar como referência padrão de CDI e IPCA os valores da configuração, SHALL mostrar na tela o mesmo valor usado no cálculo e SHALL NOT alterar o que o usuário já gravou.

#### Scenario: Texto e cálculo iguais
- **WHEN** a simulação de produto personalizado mostra a referência de CDI
- **THEN** o percentual do texto é o mesmo aplicado no cálculo

#### Scenario: Meta já gravada
- **GIVEN** uma meta de independência gravada pelo usuário
- **WHEN** o administrador muda o padrão da meta
- **THEN** a meta do usuário continua a mesma
