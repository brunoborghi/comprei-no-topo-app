# Change 21 · Evidências locais de 23/12/2026

Bases API 5407c46, Flutter f13e7c0 e Web 99404cd. Árvores com mudanças anteriores. Sem deploy, alteração da carteira real ou contratação. [Oráculo anterior à implementação](oraculo.md) · [Memória e referências](memoria.md) · [Tarefas](tasks.md).

## Diagnóstico e dependências

[10 · séries oficiais](../2026-12-29-stage-2-10-official-series/evidencias.md), [13 · precificação](../2026-12-29-stage-2-13-asset-pricing/evidencias.md) e [14 · rentabilidade](../2026-12-29-stage-2-14-portfolio-returns/publicacao.md) fornecem os limites de origem, data de preço, qualidade e revisão. O código existente não apresentava série temporal de retornos do IBOV nem durações modificadas observadas. A composição do índice não substitui os retornos. Nenhuma pendência anterior foi encerrada.

Inspeção inicial do RiskCerradoService e de marketUniverse.ts. Pares sem datas recebiam coeficientes por classe ou grupo, inclusive fallback Web de 0,25. O Flutter não calculava beta e usava média ponderada de volatilidades de sparklines e Selic pontual. A Web usava retorno de demonstração, Selic de 11,75% e coeficientes presumidos. A duração única do Flutter incidia sobre todo o bloco. Substituídos os atalhos nas telas de risco e saúde. Retirados da Web drawdown sintético e VaR baseado em volatilidade ilustrativa. Na visão geral Web permanecem concentração e posições efetivas, com acesso ao painel de risco.

## Matriz de amostras e resultados

PortfolioRiskTests no domínio .NET, sem chamadas externas. Símbolos e referências sintéticos.

| Comparação | n | Observado |
|---|---:|---|
| Carteira A | 12 | Volatilidade 12/√11 e Sharpe √11 |
| A × IBOV alternado | 12 | Beta 2 |
| A × B | 12 | Correlação −1 |
| A × P com quatro sinais invertidos | 12 | Correlação 1/3 |
| A × C deslocada | 11 | Sem coeficiente |
| A × B com primeira base estimada | 10 | Exclui o fechamento e a abertura seguinte |
| A × D constante | 12 | constant_series |
| A × IBOV constante | 12 | constant_benchmark |
| D | 12 | Volatilidade zero e Sharpe indisponível |
| Sem série de índice | 0 | Beta indisponível |
| Sem histórico Z | 0 | Volatilidade indisponível |
| Corte em 15/12/2024 | 11 | Dezembro parcial excluído |

O oráculo detectou beta de 2,543529 em vez de 2 na primeira execução. Corrigida a atualização incremental da variância do índice e mantido o valor esperado. Datas divergentes, ticker distinto e duas durações concorrentes deixam o título sem sensibilidade. No cenário 600 + 400, cobertura de 60% e impacto coberto de −36. A simulação Flutter com hipótese de 2 anos chega a −52, dos quais −16 são hipotéticos. Testes verificam a preservação da entrada e da carteira.

## Execução e custos

- API em Release, dotnet build sem restore e dotnet test CompreiNoTopo.sln -c Release --no-build. 240 aprovados, 0 ignorados. Cinco testes de PortfolioRiskTests repetidos com saída detalhada. Persistem NU1510 e dois NU1903 de Microsoft.OpenApi 2.0.0.
- Flutter, flutter analyze --no-pub com dois informes de estilo preexistentes e sem erros ou warnings. flutter test --no-pub --dart-define=PHASE2_LIMITS=true -r expanded com 1.511 aprovados. Atualizados os testes antigos de Selic pontual e sparkline. risk_journey_test exercita telas simuladas em dois temas, incluindo 390 e 1440. Testes de domínio cobrem pares ausentes e cobertura parcial.
- Web, npm run lint, node --test tools/*.test.* com 16 aprovados e npm run build concluído. observed-risk.test.mjs rejeita revisão ou dono divergentes e distingue zero de indisponibilidade. Vite alerta sobre configuração nativa e blocos acima de 500 kB.
- BoundedMatrix com 25 instrumentos sintéticos, 20 publicados, 5 omitidos, 36 meses e 210 pares incluindo diagonal. 100 construções em 44,9835 ms na rodada local, 80.672 bytes alocados por construção na thread, JSON de 25.118 bytes no serializador padrão do teste. Sem rede ou tempo de Firestore nessa medição. Não equivale a latência de produção.
- A API reutiliza o resumo da leitura existente. Flutter usa a mesma resposta. Web faz GET autenticado do snapshot ao abrir ou atualizar Risco, com custo da leitura integral da carteira. Não há chamada por par ou gravação na simulação. Latência de rede, leituras faturáveis e tamanho real ainda precisam ser medidos.

## Contratos, recuperação e aceite

OpenAPI dos dois consumidores, surface.json, referência e inventários das operações e campos conferidos. Sem alteração de rotas, política, contratos de persistência, índices ou motor de rentabilidade. contracts.runtime.json equivalente após normalização de fim de linha. A captura de rotas não cobre por si só o novo corpo. ProjectionIsReadOnlyAndReversible verifica serialização Web do snapshot, revisão e supressão quando pendente. Verificador de contratos com 75 rotas .NET, 41 operações públicas, 24 rotas Node e 5 testes aprovados. OpenSpec strict e git diff --check nos três repositórios aprovados.

Ensaio de reversão em memória com enabled=false restaura snapshot original sem o bloco risk. Em operação usar CNT_DISABLE_RISK=1 na API, manter clientes novos, recarregar e verificar concentração e ausência de coeficientes. Para reativar, revisar os insumos e reiniciar o processo. Não houve reversão em infraestrutura.

Item 3.4 aberto para a change 23. Validar IBOV e duração com fonte real versionada, conferir dados da carteira autenticada, custos e recuperação em navegador e aparelho, 390 × 844 e 1200 × 900 nos dois temas, mais 360 e 1440 para valores e retorno. Verificar máscara, teclado, erro, ausência de série, atualização e alternância de conta. Permanecem na homologação final as pendências das changes 1 a 20.
