# Etapa 2 · 21 · P2 · Risco, correlações e sensibilidade a juros

## Context

RiskCerradoService opera com históricos resumidos, correlação local por classe e duração presumida para a renda fixa. A indicação de estimativa na interface não substitui série observada.

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md) · [Especificação vigente](../../../specs/risk-and-cerrado/spec.md)

## Goals / Non-Goals

O cálculo de risco deve usar observações temporais comparáveis e indicar amostra e origem em vez de preencher pares desconhecidos com números ilustrativos.

A implementação fica restrita a esta decisão. Não introduzir serviço Python, banco paralelo, fonte paga ou migração destrutiva. A referência finbr usa exclusivamente exemplos públicos.

## Decisions

Definir retornos ajustados, calendário comum, IBOV, taxa livre de risco, frequência, anualização, amostra mínima, janela e política para divisões por zero. Documentar fórmula e fonte por métrica, distinguindo risco por instrumento e carteira.

Calcular volatilidade, Sharpe, beta e correlação com datas comuns, tamanho amostral, revisão e cobertura. Reusar séries por janela e medir custo de matriz quadrática. Evitar matriz materializada por combinação arbitrária de filtros.

### Exemplo de aceitação

Preparar massa independente com duas séries parcialmente sobrepostas, uma constante e um título sem duração. Registrar entradas, saída esperada, versão e justificativa antes de gerar a resposta do sistema. Não usar a própria implementação como oráculo.

| Condição | Resultado obrigatório |
| --- | --- |
| um par de ativos não tem pontos comuns suficientes | a correlação é indisponível com número de observações e não recebe coeficiente ilustrativo |
| um produto não tem duração observada | a simulação informa cobertura e hipótese, sem atribuir precisão ou salvar alterações de metas |

## Risks / Trade-offs

Fornecer indexador, vencimento, duração e sensibilidade por vértice quando disponíveis. Testar série constante, lacuna, calendário desencontrado, exposição parcial, cenário de choque e ausência de histórico. Conferir oráculo independente e ausência de escrita em simulação.

Verificar custo e cobertura conforme a [matriz de consultas](../2026-12-29-stage-2-01-contracts/dados.md). Documentar se o contrato é interno ou externo e preservar leitores existentes até medir equivalência.

## Migration Plan

Pré-requisitos — [10](../2026-12-29-stage-2-10-official-series/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md), [14](../2026-12-29-stage-2-14-portfolio-returns/tasks.md)

Desligar métricas não verificadas preservando concentração e diversificação observáveis. Não voltar a apresentar coeficientes fictícios.

Desbloqueia — [23](../2026-12-29-stage-2-23-acceptance/tasks.md)
