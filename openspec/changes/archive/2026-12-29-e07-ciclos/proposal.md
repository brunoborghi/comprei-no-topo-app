# E07 · Dependências entre funcionalidades

Partir de `9903a81`. Eliminar os sete pares recíprocos entre funcionalidades e verificar também os caminhos indiretos. Manter o contrato .NET, os cálculos, a privacidade, a navegação e o ritmo de consultas. Sem migração ou publicação.

1. Separar os valores e serviços de domínio usados pela carteira, ativos, exploração e risco. Conferir curva, catálogo, metas, amostras insuficientes e concentração.
2. Compor na aplicação as ações de Mercado que abrem o detalhe de um ativo, o lançamento e o resumo com IA. Exercitar os dados encaminhados e os caminhos de tela.
3. Separar o contrato de cotações e compor a Visão Geral sem importar a apresentação de Mercado na carteira. Preservar alertas ativos, permissões, cotações, notícias e Focus.
4. Impedir ciclos diretos e indiretos independentemente da referência. Conferir o código gerado, retirar somente as ocorrências resolvidas e repetir análise, suíte, contratos e build Web.

O aceite deste recorte exige zero ciclos no grafo de funcionalidades. As referências restantes entre apresentações continuam na E07.

## Direções preservadas

A seta indica a funcionalidade consumidora à esquerda e o domínio ou contrato consumido à direita. As dependências antigas entre apresentações que permanecem na referência são tratadas separadamente.

| Direção | Retirada do caminho inverso |
|---|---|
| Ativos → Carteira | O motor de curva e seus tipos de entrada ficam no domínio da carteira. |
| Explorar → Carteira | A meta FIRE é lida sem carregar o simulador. |
| Risco → Carteira | Volatilidade gerencial, amostras, pesos e concentração usam a mesma regra. Simulação e aportes continuam no Cerrado. |
| Explorar → Ativos | O catálogo de referência e os tipos de ativo são compartilhados. Os filtros continuam em Explorar. |
| Ativos → Mercado | O app compõe Raio-X, lançamento e aporte no Tesouro. |
| IA → Mercado | O app fornece a construção do cartão a partir das manchetes e do Focus. |
| Mercado → Carteira | Cotações têm contrato puro. O app compõe o painel e os alertas da Visão Geral. |

## Testes de regressão

- [Risco e carteira](../../../../test/features/risk_cerrado/risk_journey_test.dart) compara HHI para saldos positivos e negativos e separa amostra insuficiente, zero e dado não finito.
- [Mercado ao vivo](../../../../test/features/market_news/live_market_start_and_mobile_chart_test.dart) confere a posição e o ticker enviados pelas ações. [Visão Geral](../../../../test/features/portfolio/overview_priorities_test.dart) filtra alertas por titular e situação.
- [Painel de mercado](../../../../test/features/market_news/market_overview_test.dart) reproduziu duas consultas iguais quando a carteira voltou a ficar pronta durante uma leitura. Com um BLoC por painel, o mesmo cenário faz uma consulta por titular, preserva o Focus independente e descarta a resposta tardia após a troca.
- O [verificador](../../../../tool/architecture/check.cjs) rejeitou os sete pares ao ler os 291 arquivos Dart de `9903a81`. Uma reexportação simulada em memória também falhou para o caminho indireto `auth → ai_import_export → market_news → auth`. A árvore atual eliminou os sete pares e seis referências entre apresentações. Somente essas 13 linhas foram retiradas da referência.

Seguir as [instruções de arquitetura](../../../../docs/arquitetura-e-design.md#dependências-entre-funcionalidades) e os [comandos de validação](../../../../tool/contracts/README.md).

## Validação local em 26/12/2026

A análise estática passou sem apontamentos. Foram aprovados 1.410 testes unitários e de widgets, oito integrações com amostras versionadas e a repetição das oito com capturas sintéticas de `9e34446`. Os 11 testes do comparador passaram e foram preservadas as 86 rotas e 58 operações públicas. O build Web release em JavaScript passou. Permanecem os dois avisos de compatibilidade opcional com WebAssembly em `image` 4.3.0.

O gerador de DI repetiu os avisos de `MarketQuotesRepository` e `MarketIntelligenceRepository` durante a extração. Os [registros](../../../../test/features/market_news/independent_market_loading_test.dart) foram conferidos e uma nova geração deixou o arquivo idêntico. A API, a produção e os dados dos investidores permaneceram intocados. Para reverter este recorte, restaurar a revisão anterior do app `9903a81` por reversão do commit, sem migração de dados.
