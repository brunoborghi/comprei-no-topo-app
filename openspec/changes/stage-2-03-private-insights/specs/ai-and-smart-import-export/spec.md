## ADDED Requirements

### Requirement: Isolamento das consultas de IA e dados privados
Uma resposta personalizada SHALL estar restrita à conta e ao contexto integral que a produziu, inclusive durante atualização e troca de sessão.

#### Scenario: Duas contas têm seis códigos e manchete iguais mas alocações sintéticas distintas
- **WHEN** duas contas têm seis códigos e manchete iguais mas alocações sintéticas distintas
- **THEN** a segunda resposta não contém marcadores privados da primeira

#### Scenario: Preço arredondado é igual e a DRE ou a referência da análise mudou
- **WHEN** preço arredondado é igual e a DRE ou a referência da análise mudou
- **THEN** não ocorre reutilização de parecer anterior e dados insuficientes permanecem sinalizados

#### Scenario: Troca de usuário durante a geração
- **WHEN** a sessão muda antes da conclusão de um briefing personalizado
- **THEN** a nova sessão não recebe o resultado pendente e nenhum prompt pessoal permanece em cache global ou logs

## MODIFIED Requirements

### Requirement: Orquestração de IA Custo Zero com Circuit Breaker
A plataforma SHALL processar IA somente no servidor autenticado, na API .NET ou no servidor Node compatível, sem cache de respostas personalizadas. O cliente deve receber indisponibilidade explícita se os modelos configurados falharem. A chave permanece no servidor. Manter modelo primário, fallback, cooldown de cinco minutos por falha transitória, timeout do cliente de 25 segundos e ausência de escrita automática. O Node usa store false. O status pode compartilhar apenas metadados operacionais. Nenhuma despesa adicional está autorizada.

#### Scenario: Failover transparente sob pico de demanda
- **WHEN** o provedor primário apresenta erro transitório e o fallback responde
- **THEN** informar o modelo efetivo e usedFallback, sem servir saída anterior ou corpo de erro do provedor

### Requirement: Importação Híbrida Inteligente (JSON, CSV, XLSX)
O cliente SHALL interpretar JSON, CSV, XLS e XLSX localmente. Backups nativos não acionam IA. Para mapeamento externo, transmitir identificadores de aba substitutos, até 40 cabeçalhos por aba, contagens e nenhum valor de célula para até 8 abas. Manter prévia editável e opção local para falha. A proposta não autoriza gravação.

#### Scenario: Prévia editável com detecção de Novo, Duplicado e Conflito
- **WHEN** o mapeamento retorna ao dispositivo
- **THEN** restaurar nomes locais, reconciliar linhas com posições, movimentos e produtos, preservar classificação novo/duplicado/conflito e revisão de campos e ações antes da confirmação explícita, mantendo os fluxos existentes de lote e desfazer
