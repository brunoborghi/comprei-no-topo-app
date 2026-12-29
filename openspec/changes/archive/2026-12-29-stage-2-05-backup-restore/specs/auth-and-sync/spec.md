## ADDED Requirements

### Requirement: Backup verificável, reset e restauração
Um reset SHALL exigir cópia íntegra, recuperável e vinculada à revisão e ao proprietário antes de excluir o primeiro documento.

#### Scenario: Há falha após o lote 400 de 850 documentos ou perda de resposta após conclusão
- **WHEN** há falha após o lote 400 de 850 documentos ou perda de resposta após conclusão
- **THEN** uma consulta recupera o estado e o backup validado permite concluir ou restaurar sem apagar outra carteira

#### Scenario: O manifesto está incompleto, vencido, pertence a outra conta ou diverge da revisão
- **WHEN** o manifesto está incompleto, vencido, pertence a outra conta ou diverge da revisão
- **THEN** nenhuma exclusão é iniciada e a interface explica o impedimento

#### Scenario: Backup maior do que o limite de leitura
- **WHEN** existem 5001 movimentos e o manifesto registra apenas 5000
- **THEN** o servidor rejeita o reset antes do primeiro delete e mantém alertas e perfil conforme o escopo acordado
