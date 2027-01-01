## ADDED Requirements

### Requirement: Imposto de Renda alinhado
No cálculo do mês, os valores de cada modalidade MUST terminar na mesma borda do resumo no cabeçalho dela. No resumo para a declaração, quando cabem duas colunas, o texto, os avisos e as ações MUST ficar em sequência numa coluna, e os números do ano na outra. A marca de conferido de um registro MUST ficar na altura do meio do cabeçalho dele. O aviso e os links da Receita, quando vêm logo depois dos passos, MUST começar na mesma borda dos cards deles. Em outro lugar da página, MUST ocupar o bloco inteiro.

#### Scenario: Conta aberta em tela larga
- **WHEN** a conta de uma modalidade está aberta numa janela de 2560 px
- **THEN** os valores e o resumo do cabeçalho terminam na mesma borda

#### Scenario: Resumo em duas colunas
- **WHEN** o resumo para a declaração é exibido numa janela de 2560 px
- **THEN** o aviso vem logo depois do texto, sem espaço vazio entre os dois

#### Scenario: Aviso do fim da página
- **WHEN** o aviso do fim da página é exibido numa janela de 2560 px
- **THEN** ele começa e termina nas bordas do card acima e o texto ocupa uma linha

#### Scenario: Resumo no celular
- **WHEN** o resumo para a declaração é exibido numa janela de 390 px
- **THEN** os números do ano vêm logo depois do texto e antes do aviso
