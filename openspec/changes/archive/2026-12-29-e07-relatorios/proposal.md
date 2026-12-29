# E07 · Relatórios da Carteira

Substituir o JSON de retorno, gestão, risco, proventos e FIRE por valores imutáveis na fronteira de dados do Flutter. Preservar as telas e os contratos HTTP, inclusive o caminho legado de evidências. Não alterar cálculo financeiro, rotas, armazenamento ou publicação.

- Risco somente da raiz com a mesma revisão textual não vazia do retorno. A janela mensal é independente do corte diário.
- Gestão validada por escopo, seletor, revisão e corte do retorno. Lacunas, zero e estimativas continuam distintos.
- Evidências gerenciais conferem a revisão inteira do livro. Meta FIRE, metas por classe, direitos individuais e projeção conservam seus próprios controles.
- Nova leitura parcial ou troca de conta não recupera blocos da anterior. Validar mutação, respostas incoerentes, testes funcionais, contratos, análise, arquitetura e compilação Web.

## Critérios de saída

1. `PortfolioSnapshot.returnReport`, `PortfolioSnapshot.fire` e `DividendsConsolidatedSummaryEntity.incomeBook` expõem somente valores de domínio. Os adaptadores criam listas e dicionários imutáveis. O verificador exercita exemplos proibidos e um dicionário permitido.
2. Visão geral, ativos por classe, pendências, memória de cálculo, extrato, risco, simulador e catálogo de componentes usam os mesmos tipos. A comparabilidade dos meses e a posição parcial seguem a série de gestão validada.
3. Reproduzir risco embutido com revisão divergente, troca de titular, resposta atrasada, ausência de blocos, zero, cortes diferentes, revisão inferior do livro ou das metas, exposição internacional e estimativas. Manter a proteção contra consultas adicionais.
4. Conferir a [regra de arquitetura](../../../../docs/arquitetura-e-design.md#relatórios-da-carteira), análise, suíte completa, integrações com transporte simulado e dados sintéticos da API, contratos e Web em modo release. Sem ativação de produção nesta entrega.
