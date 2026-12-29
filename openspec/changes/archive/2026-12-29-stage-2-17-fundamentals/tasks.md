# Etapa 2 · 17 · P1 · Fundamentos, Comparador e indicadores por classe

[Plano de execução](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados](../2026-12-29-stage-2-01-contracts/dados.md)

[Evidências e comparação de consumidores](evidencias.md) · [Dicionário](dicionario.md) · [Exemplo](exemplo.json)

## 1. Preparação e reprodução

- [x] 1.1 Ler AGENTS.md, proposal.md, design.md e [delta](specs/explore-fire-and-tax/spec.md). Confirmar evidências dos pré-requisitos e registrar diferenças da versão atual. Dependências — [09](../2026-12-29-stage-2-09-market-identity/tasks.md), [10](../2026-12-29-stage-2-10-official-series/tasks.md), [16](../2026-12-29-stage-2-16-market-catalog/tasks.md)
- [x] 1.2 Reproduzir com dois papéis do mesmo emissor, ROE observado sem ROIC e DRE de seis anos com um ano duplicado. Registrar o comportamento inicial ou demonstrar que uma proteção já existe.

## 2. Implementação

- [x] 2.1 Definir matriz de P/L, P/VP, LPA, VPA, EV/EBITDA, ROE, ROIC, DY, margem, endividamento, vacância e cap rate com fórmula, denominador, moeda, escala, classe e vigência. Separar dados de emissor e preços por papel.
- [x] 2.2 Remover aproximação de ROIC do observado. Exigir seis exercícios consecutivos para CAGR de cinco anos com política para base não positiva. Distinguir volume de sessão, liquidez média, extremos de 52 semanas e retornos por período. Beta e volatilidade só com série verificável.
- [x] 2.3 Avaliar consulta em lote por IDs e revisão para evitar uma chamada por célula. Testar PETR3 e PETR4, FII e ETF com DRE retificada, referência, dado ausente, zero e negativo. Comparar Buscador, Comparador, Raio-X, score, checklist e contexto enviado à IA.
- [x] 2.4 Conferir diff dos contratos, exemplos serializados e consumidores. Preservar aliases e leitores anteriores. Justificar por escrito os artefatos sem mudança.

## 3. Verificação e entrega

- [x] 3.1 Automatizar o cenário em que há cinco exercícios ou um ano intermediário ausente. Conferir que CAGR de cinco anos permanece indisponível e a justificativa acompanha o campo.
- [x] 3.2 Automatizar o cenário em que ROIC não foi apurado mas existe ROE ou um múltiplo está ausente. Conferir que o indicador não é fabricado, não recebe pontos e a interface mantém zero observado distinto de ausência.
- [x] 3.3 Verificar também o caso de unidade e classe. Quando o contrato fornece volume em unidades e não fornece liquidez financeira média, confirmar que a interface não rotula o volume como média em reais nem utiliza esse campo para pontuação incompatível.
- [ ] 3.4 Aplicar o [protocolo de validação](../2026-12-29-stage-2-01-contracts/plano.md#protocolo), conferir custos e anexar evidências anonimizadas em evidencias.md. Entregar dicionário de indicadores e comparação entre consumidores.
- [x] 3.5 Ensaiar a reversão. Desativar campos individualmente se um provedor divergir. Conservar relatório anterior datado sem promover referência a observação.
- [x] 3.6 Rodar `openspec validate stage-2-17-fundamentals --strict`, revisar o diff nos repositórios envolvidos e registrar impedimentos antes do aceite.
