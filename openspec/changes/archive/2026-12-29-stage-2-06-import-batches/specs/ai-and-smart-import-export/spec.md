## ADDED Requirements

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
