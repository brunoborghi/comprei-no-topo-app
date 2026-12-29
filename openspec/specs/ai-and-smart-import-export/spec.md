# Capability: IA Resiliente (Custo Zero), Importação Inteligente e Exportação Multi-Formato

## Purpose
Define a orquestração resiliente de IA no backend Express (Cloud Run) e a Central de Importação Inteligente (`.xlsx`, `.xls`, `.csv`, `.json`) com revisão editável anti-duplicidade + Exportação multi-formato (Excel multi-abas, CSV PT-BR e JSON integral).

## Requirements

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

### Requirement: Exportação Multi-Formato
The system MUST export the user's portfolio locally across Android, iOS, and Web in 3 formats:
1. **Excel Multi-Abas (`.xlsx`)**: 5 sheets (`Posicoes`, `Extrato`, `Proventos`, `Previdencia_Outros`, `Metas_e_IR`).
2. **CSV PT-BR (`.csv`)**: UTF-8 BOM + semicolon (`;`) delimiter for `posicoes`, `extrato`, or `proventos`.
3. **Backup Completo (`.json`)**: Lossless snapshot restorable in 1 click without AI.

#### Scenario: Exportação compatível com Excel brasileiro
- GIVEN the user exports a CSV file
- WHEN opened in PT-BR Microsoft Excel or Google Sheets
- THEN accented Portuguese characters and decimal commas MUST render cleanly without encoding corruption.

### Requirement: Recuperação do seletor de importação
A aba SHALL permanecer utilizável após remontagem e falha.

#### Scenario: Entrada móvel V15
- **WHEN** a pessoa abre pela busca, alterna abas e redimensiona com teclado
- **THEN** o seletor ou uma recuperação visível fica acessível sem enviar arquivo e Exportar permanece utilizável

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

### Requirement: Importação retomável e conflitos explícitos
Uma importação SHALL informar o estado por lote e linha e preservar confirmações anteriores ao repetir uma execução interrompida.

#### Scenario: O segundo lote de 400 em 850 linhas foi confirmado e a resposta se perdeu
- **WHEN** o segundo lote de 400 em 850 linhas foi confirmado e a resposta se perdeu
- **THEN** o estado recuperado mostra 800 confirmados e só as 50 linhas faltantes são elegíveis para envio

#### Scenario: A segunda parte falha antes de gravar ou duas operações válidas têm os mesmos valores
- **WHEN** a segunda parte falha antes de gravar ou duas operações válidas têm os mesmos valores
- **THEN** 400 confirmações são mantidas no primeiro caso e as operações distintas não são descartadas silenciosamente no segundo

#### Scenario: Identidade de linha alterada
- **WHEN** uma linha com mesma chave de importação recebe quantidade diferente
- **THEN** o sistema rejeita o conflito sem modificar as linhas anteriores nem avançar o marcador de progresso

### Requirement: Boletim com a nota da Travessia
O cartão do boletim de mercado MUST mostrar a seção "Sua travessia" quando a resposta trouxer uma nota válida, e MUST omitir a seção quando não houver nota. A ausência ou a invalidez da nota MUST NOT ser tratada como falha do boletim.

#### Scenario: Boletim com nota válida
- **GIVEN** uma resposta do boletim com uma nota válida
- **WHEN** o cartão é exibido
- **THEN** a seção "Sua travessia" aparece depois do impacto na carteira

#### Scenario: Boletim sem nota
- **GIVEN** uma resposta do boletim sem nota
- **WHEN** o cartão é exibido
- **THEN** o cartão aparece como hoje, sem a seção
