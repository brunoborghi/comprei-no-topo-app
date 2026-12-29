# Etapa 2 · 21 · P2 · Risco, correlações e sensibilidade a juros

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências](evidencias.md) · [Memória de cálculo](memoria.md) · [Oráculo](oraculo.md)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/risk-and-cerrado/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [10](../2026-12-29-stage-2-10-official-series/tasks.md), [13](../2026-12-29-stage-2-13-asset-pricing/tasks.md), [14](../2026-12-29-stage-2-14-portfolio-returns/tasks.md)
- [x] 1.2 Reproduzir com duas séries parcialmente sobrepostas, uma constante e um título sem duração. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Definir retornos ajustados, calendário comum, IBOV, taxa livre de risco, frequência, anualização, amostra mínima, janela e política para divisões por zero. Documentar fórmula e fonte por métrica, distinguindo risco por instrumento e carteira.
- [x] 2.2 Calcular volatilidade, Sharpe, beta e correlação com datas comuns, tamanho amostral, revisão e cobertura. Reusar séries por janela e medir custo de matriz quadrática. Evitar matriz materializada por combinação arbitrária de filtros.
- [x] 2.3 Fornecer indexador, vencimento, duração e sensibilidade por vértice quando disponíveis. Testar série constante, lacuna, calendário desencontrado, exposição parcial, cenário de choque e ausência de histórico. Conferir oráculo independente e ausência de escrita em simulação.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que um par de ativos não tem pontos comuns suficientes. Conferir que a correlação é indisponível com número de observações e não recebe coeficiente ilustrativo.
- [x] 3.2 Automatizar o cenário em que um produto não tem duração observada. Conferir que a simulação informa cobertura e hipótese, sem atribuir precisão ou salvar alterações de metas.
- [x] 3.3 Verificar também o caso de referência sem variância. Quando o benchmark permanece constante durante a janela comum, confirmar que a estimativa dependente de sua variância é indisponível com explicação, sem erro de divisão.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar matriz de amostras e memória por indicador.
- [x] 3.5 Ensaiar a reversão. Desligar métricas não verificadas preservando concentração e diversificação observáveis. Não voltar a apresentar coeficientes fictícios.
- [x] 3.6 Rodar `openspec validate stage-2-21-risk-series --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
