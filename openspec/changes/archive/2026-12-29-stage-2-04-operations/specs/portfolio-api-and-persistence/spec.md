## ADDED Requirements

### Requirement: Tentativas de gravação e confirmação recuperável
O servidor SHALL distinguir tentativa, lançamento confirmado e atualização de projeção, garantindo um único efeito financeiro por chave válida e conta.

#### Scenario: Duas solicitações concorrentes têm a mesma chave e carga e a primeira resposta se perde
- **WHEN** duas solicitações concorrentes têm a mesma chave e carga e a primeira resposta se perde
- **THEN** há exatamente um lançamento identificável e a consulta retorna o mesmo recibo mesmo após reinício

#### Scenario: A chave é reutilizada com conteúdo distinto ou em outra conta
- **WHEN** a chave é reutilizada com conteúdo distinto ou em outra conta
- **THEN** conteúdo divergente gera conflito e outra conta não acessa o estado da primeira

#### Scenario: Operação confirmada com projeção atrasada
- **WHEN** o POST já foi aceito e o GET posterior falha
- **THEN** o cliente mantém o recibo e aguarda atualização sem reenviar nem abrir posição de outra conta
