# Capability: IA Resiliente (Custo Zero), Importação Inteligente e Exportação Multi-Formato

## Purpose
Define a apresentação das respostas de IA no app e a Central de Importação Inteligente (`.xlsx`, `.xls`, `.csv`, `.json`) com revisão editável anti-duplicidade + Exportação multi-formato (Excel multi-abas, CSV PT-BR e JSON integral).

## Requirements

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

### Requirement: Resposta de IA restrita à sessão
Uma resposta personalizada SHALL estar restrita à sessão que a pediu, inclusive durante atualização e troca de conta.

#### Scenario: Troca de usuário durante a geração
- **WHEN** a sessão muda antes da conclusão de um briefing personalizado
- **THEN** a nova sessão não recebe o resultado pendente

### Requirement: Retomada da importação pelo estado confirmado
O app SHALL mostrar o estado da importação por lote e linha e reenviar só o que não foi confirmado.

#### Scenario: O segundo lote de 400 em 850 linhas foi confirmado e a resposta se perdeu
- **WHEN** o segundo lote de 400 em 850 linhas foi confirmado e a resposta se perdeu
- **THEN** o estado recuperado mostra 800 confirmados e só as 50 linhas faltantes são elegíveis para envio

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

### Requirement: Texto da IA com limite de leitura
A análise do ativo e o resumo do dia MUST limitar a linha do texto à largura de leitura do tema, em qualquer largura de área.

#### Scenario: Resumo do dia em 2560
- **WHEN** o resumo do dia é exibido numa área de 2244 px
- **THEN** a linha do texto não passa de 680 px

### Requirement: Falha ao atualizar mantém a análise anterior
Quando a atualização de uma análise falha, a análise anterior MUST continuar visível, com o aviso da falha e a ação de tentar de novo.

#### Scenario: Atualização falha
- **WHEN** a pessoa pede para atualizar a análise do ativo e a consulta falha
- **THEN** a análise anterior continua na tela, marcada como dado antigo
- **AND** o aviso da falha oferece "Tentar de novo"
