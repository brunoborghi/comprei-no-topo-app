# Etapa 2 · 24 · Recuperação operacional e conclusão da homologação integrada

## Why

A [change 23](../2026-12-29-stage-2-23-acceptance/tasks.md) comprovou localmente a restauração segmentada de 20.000 compras. Uma transferência admitida ainda pode permanecer bloqueada sem o cliente. A limpeza pode terminar sem janela útil de recuperação e a pressão de memória ainda não foi medida no ambiente alvo. Há também pendências funcionais, financeiras, fiscais e de experiência que não podem receber aprovação por extensão desses testes.

## What Changes

- Concluir primeiro retomada autônoma, retenção, descarte e controles de concorrência. Medir custo e memória com a mesma massa antes e depois.
- Executar as frentes restantes em ordem de dependência. Preservar o adiamento financeiro e a separação entre validação técnica, financeira, fiscal e visual.
- Rastrear os 76 itens herdados, os riscos descobertos depois dos checklists e os critérios de produtos cujo checklist anterior já fechou. Publicar a decisão por versão, domínio e plataforma.

## Capabilities

### New Capabilities

Nenhuma.

### Modified Capabilities

- portfolio-api-and-persistence — [Continuidade da recuperação e retenção](specs/portfolio-api-and-persistence/spec.md).
- repo-governance-and-cicd — [Aceite e liberação integrada](specs/repo-governance-and-cicd/spec.md).

## Impact

Execução futura em API .NET, Firestore, Flutter, Web React e documentação de contratos. Priorizar infraestrutura existente e fontes gratuitas. Não assumir aprovação de nova despesa ou implantação. Esta proposta não altera a aplicação nem concede aceite.

## Início em outro chat

Leia o [roteiro de execução](tasks.md), o [desenho](design.md) e o [inventário de origem](pendencias.md). Execute primeiro a seção 1 e depois a seção 2. Registre resultados em [evidencias.md](evidencias.md). Não reinicie a implementação da segmentação.

## Escopo adicional da rodada de API

Permitir [comparação gerencial mensal parcial](guardrails-api.md) quando a memória contiver instrumentos calculáveis. Manter isolamento, trava durante transferência, revisão e contenção fiscal. A integração de interface segue em outra frente. Ver [matriz](matriz.md).

## Continuação das seções 3 e 4

Medir separadamente a conferência transacional, reduzir consultas redundantes e manter detecção de documentos extras. Exercitar retomada após perda real de resposta, cache privado, qualidade parcial do catálogo e ausência de conversão válida no FIRE. Conservar os critérios de publicação por domínio na matriz.

## Rodada reservada das seções 5 e 6

Aceitar uma fonte oficial competente por fato, com versão, identidade e vigência. Medir mudanças de cobertura e manter a distinção entre fato público, estimativa gerencial e comprovação individual. Preservar o controle histórico K. Não usar a concordância com o comparador para ajustar o cálculo. Documentar o estado do aceite sem publicação.
