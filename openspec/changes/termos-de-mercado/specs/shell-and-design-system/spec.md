## ADDED Requirements

### Requirement: Termos de mercado nos rótulos
O rótulo de cada indicador MUST ser o termo ou a sigla usual do mercado, como Dividend Yield, P/L, Volatilidade e VaR, desde que corresponda ao cálculo feito. A descrição leiga MUST ficar na ajuda do termo e MUST continuar aceita pela busca global. Quando o termo de mercado não corresponde ao cálculo, o rótulo MUST continuar sendo o descritivo. Títulos de bloco MUST ser substantivos curtos, sem pergunta nem frase.

#### Scenario: Descrição leiga na ajuda
- **WHEN** a pessoa abre a ajuda de "Yield on Cost"
- **THEN** a explicação aparece em linguagem comum
- **AND** a ajuda informa que o termo também é chamado de "Rendimento sobre o custo"

#### Scenario: Busca pelo nome antigo e pelo novo
- **WHEN** a pessoa busca por "Oscilação anual" ou por "Volatilidade"
- **THEN** o resultado leva ao destino em que o indicador aparece

#### Scenario: Termo que não corresponde ao cálculo
- **GIVEN** a distância do topo do patrimônio, medida sobre o saldo com aportes e retiradas
- **WHEN** o indicador é exibido
- **THEN** o rótulo é "Distância do topo", e não "Drawdown"

### Requirement: Leitura dos gráficos opcional
A frase de um gráfico MUST aparecer na tela só com a preferência "Mostrar leitura dos gráficos", em Conta, guardada no aparelho e desligada por padrão. Sem a frase, o gráfico MUST NOT reservar o espaço dela. A contagem de meses positivos, o pior mês e a faixa central dos meses MUST ficar na tela como indicadores, com o mesmo valor da frase, seja qual for a preferência.

#### Scenario: Leitura desligada
- **GIVEN** a preferência "Mostrar leitura dos gráficos" desligada
- **WHEN** um gráfico com dados suficientes é exibido
- **THEN** a frase não aparece na tela nem ocupa espaço
- **AND** o leitor de tela a anuncia

#### Scenario: Indicadores mensais sem a frase
- **GIVEN** a preferência desligada e um ativo com 12 meses fechados ou mais
- **WHEN** a rentabilidade mensal e a distribuição de retornos são exibidas
- **THEN** "Meses positivos", "Pior mês" e "Faixa central (50%)" aparecem com rótulo e valor
- **AND** continuam visíveis com valores ocultos

#### Scenario: Indicadores mensais sem dado
- **WHEN** não há mês fechado, ou há menos de 12 para a faixa central
- **THEN** o indicador correspondente não aparece

#### Scenario: Leitura ligada
- **WHEN** a pessoa liga "Mostrar leitura dos gráficos" em Conta
- **THEN** a frase passa a aparecer nos gráficos
- **AND** a escolha continua valendo ao reabrir o app

### Requirement: Tom descontraído opcional
Os textos bem-humorados da marca MUST vir desligados por padrão e MUST ser ligados por uma preferência do aparelho, em Conta. A escolha já gravada no aparelho MUST ser mantida.

#### Scenario: Aparelho sem escolha
- **GIVEN** um aparelho sem preferência de tom gravada
- **WHEN** a carteira chega a um novo topo
- **THEN** o texto traz só o fato

#### Scenario: Escolha anterior
- **GIVEN** um aparelho com o tom descontraído ligado pela pessoa
- **WHEN** o app é atualizado
- **THEN** o tom continua ligado

## MODIFIED Requirements

### Requirement: Lente de leitura
O app MUST oferecer a preferência de visão das análises, Técnica ou Fundamentalista, guardada no aparelho e trocável no cabeçalho das telas que a usam, em Conta e na barra de comandos. Os valores gravados MUST continuar os mesmos, `price` e `business`.

#### Scenario: Preferência mantida
- **GIVEN** a visão Técnica escolhida
- **WHEN** o app é reaberto
- **THEN** as telas abrem na visão Técnica

#### Scenario: Preferência gravada antes da troca de nome
- **GIVEN** um aparelho com o valor `price` gravado
- **WHEN** o app é aberto
- **THEN** a visão ativa é a Técnica

### Requirement: Resposta em frase
Os gráficos de topo, rentabilidade contra índices, rentabilidade mensal, risco e retorno, atribuição de resultado, proventos por ação, resultados da empresa, Magic Number, correlação e projeção MUST ter, no rótulo de acessibilidade, uma frase gerada dos mesmos dados do desenho, sem recomendação de investimento e com forma própria para valores ocultos. O aviso de dados insuficientes MUST aparecer sempre na tela.

#### Scenario: Dados insuficientes
- **GIVEN** um gráfico sem dados suficientes para o cálculo
- **WHEN** ele é exibido
- **THEN** a frase diz o que falta
- **AND** nenhum número estimado é mostrado

### Requirement: Tabela em modo bancada
A partir de 1200 px, Meus ativos MUST oferecer o modo chamado "Tabela" na interface: linhas de 32 px, cabeçalho e totais sempre à vista, rolagem só na vertical e navegação por teclado. Atalhos de uma tecla MUST NOT agir com um campo de texto em foco. A busca global MUST encontrar o modo por "Tabela" e por "Bancada".

#### Scenario: Navegar pelo teclado
- **GIVEN** a tabela aberta com uma linha em foco
- **WHEN** a pessoa pressiona Enter
- **THEN** o Raio-X do ativo da linha abre
