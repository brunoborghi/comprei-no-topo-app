# financial-acceptance Specification

## Purpose

Define as condições para publicar números financeiros: cobertura por escopo, nível de qualidade do retorno e separação entre a leitura gerencial e a fiscal.

## Requirements

### Requirement: Aceite financeiro definitivo
A publicação SHALL exigir cobertura integral por escopo e manter retornos desconhecidos indisponíveis.

#### Scenario: Existem resgates sem principal identificado
- **WHEN** Existem resgates sem principal identificado
- **THEN** os contratos afetados ficam bloqueados até comprovação por lote

#### Scenario: A versão muda
- **WHEN** A versão muda
- **THEN** a carteira é reconciliada antes da publicação e da comparação com o benchmark

### Requirement: Qualidade gerencial e segregação fiscal
A API SHALL distinguir verified, estimated e unavailable por mês e no acumulado de instrumento, classe e carteira. O Flutter SHALL mostrar o nível recebido e explicar as estimativas.

#### Scenario: Negociação em dólar sem custo efetivo no export do Investidor 10
- **WHEN** a negociação tem valor nativo e a PTAX de venda da data está disponível
- **THEN** a conversão gerencial registra data e taxa e mantém intactos o lançamento e o IRPF

#### Scenario: Feriado ou fim de semana
- **WHEN** falta a taxa na data sem expediente
- **THEN** o cálculo recua até a primeira taxa ou dia útil anterior, sem atravessar lacuna de dia útil ou consultar o futuro

#### Scenario: Estimativa no histórico
- **WHEN** um mês comprovado sucede uma estimativa na série contínua
- **THEN** o mês pode ser comprovado e o acumulado permanece estimado

#### Scenario: Lacuna de evidência
- **WHEN** falta insumo obrigatório ou a projeção antiga não informa proveniência
- **THEN** a aplicação não exibe o retorno afetado como comprovado
