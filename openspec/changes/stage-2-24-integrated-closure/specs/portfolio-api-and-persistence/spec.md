## ADDED Requirements

### Requirement: Recuperação autônoma de transferências admitidas
A API SHALL retomar transferências admitidas sem depender de nova visita do titular e SHALL preservar titular, revisão, idempotência, cursor e integridade da cópia.

#### Scenario: Encerramento físico e ausência do cliente
- **WHEN** o processo termina após o commit do lote 25 de clearing ou restoring e o cliente não retorna
- **THEN** o executor recupera o progresso persistido, conclui a fase uma única vez e registra os tempos de detecção e conclusão

#### Scenario: Dois executores e um cliente repetem a mesma operação
- **WHEN** dois executores e o cliente tentam avançar o mesmo cursor ou um executor antigo retorna depois de perder a posse
- **THEN** apenas a transição válida é confirmada e o replay não duplica documentos, recibos ou revisões

#### Scenario: Prévia abandonada ou cópia inconsistente
- **WHEN** não existe autorização persistida para iniciar limpeza ou há divergência de titular, selo, revisão ou parte
- **THEN** não se inicia nova exclusão e o estado permanece diagnosticável, com contenção de operações parciais

### Requirement: Janela efetiva de restauração e descarte seguro
O serviço SHALL garantir a janela de recuperação autorizada após a limpeza e impedir descarte concorrente com uso da cópia.

#### Scenario: Vencimento durante limpeza
- **WHEN** o prazo de admissão expira antes de uma limpeza autorizada terminar
- **THEN** ao concluir a limpeza existe uma janela útil integral conforme política aprovada e os dados continuam verificáveis

#### Scenario: Disputa entre expiração e restauração
- **WHEN** restauração e descarte disputam a mesma cópia no limite de validade
- **THEN** somente uma decisão válida prevalece e nenhuma parte necessária à transferência admitida é removida

#### Scenario: Descarte interrompido
- **WHEN** o executor reinicia após remover parte de uma cópia vencida e elegível
- **THEN** retoma a exclusão sem atingir outra conta, confirma ausência de partes órfãs e registra o resultado sem dados financeiros

### Requirement: Visibilidade e reconciliação do livro segmentado
Todos os consumidores SHALL impedir acesso a saldos parciais e validar a publicação completa antes de liberar a revisão.

#### Scenario: Acesso simultâneo durante transferência
- **WHEN** titular, outra conta, cliente legado ou serviço privilegiado consulta ou tenta modificar o livro durante a transferência
- **THEN** nenhuma superfície revela ou publica dados parciais e a outra conta continua isolada

#### Scenario: Recuperação de carteira grande
- **WHEN** a massa de 20.000 compras TEST3 é restaurada após falhas
- **THEN** os 20.000 registros, identificadores, posições, época, projeções e R$ 200.000 são reconciliados sem divergência, com uma única publicação por fase

#### Scenario: Importação interrompida e edição posterior
- **WHEN** uma confirmação de lote se perde e a revisão é alterada por outra sessão
- **THEN** o cliente recupera o recibo quando aplicável e recusa continuação incompatível sem sobrescrever a gravação posterior
