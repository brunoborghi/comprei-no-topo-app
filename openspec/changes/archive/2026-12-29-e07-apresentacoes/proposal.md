# E07 · Encerrar dependências entre apresentações

Partir de `2c47d03`. Remover exatamente as 12 relações externas restantes, manter o grafo sem ciclos e impedir a volta de dependências de UI por outra camada ou reexportação. Preservar os destinos do app, o controle de sessão, o estado de mercado e a apresentação de dados financeiros. Sem mudança de contrato, regras financeiras, produção ou persistência.

1. Compor a autorização da Administração e os destinos da Conta no app. Conferir espera, acesso permitido, revogação, troca de sessão, fechamento e navegação.
2. Manter uma única implementação da busca usada em Ativos e Mercado. Deixar o BLoC de alertas junto à tela que edita os alertas em Explorar. Verificar concorrência, visibilidade, confirmação, assinatura e troca de titular.
3. Fornecer lançamento, Raio-X e análise por funções tipadas compostas no app. Preservar parâmetros, pilha de navegação, controles de privacidade, abertura pelo menu e pela barra de comandos e identidade por conta.
4. Conferir a árvore anterior e a nova com a regra de arquitetura, rodar análise, testes, contratos e build Web. Atualizar o guia e o recibo da E07. A ativação permanece condicionada ao aceite da E06.

## Resultado por fluxo em 26/12/2026

| Etapa | Relações restantes | Testes focados aprovados |
|---|---:|---:|
| Administração e Conta | 12 → 8 | 74 |
| Busca e alertas | 8 → 6 | 176 |
| Lançamento, Raio-X e análise | 6 → 0 | 310 |

Os grupos se sobrepõem. A análise estática passou em cada etapa. Em cada comparação saíram somente as entradas previstas.

- O [painel administrativo](../../../../lib/app/admin_panel.dart) acompanha espera, autorização e revogação sem reabrir a página. A [Conta](../../../../lib/app/account_tools.dart) devolve a escolha à rota anterior. Os [testes](../../../../test/features/auth/presentation/widgets/account_a11y_menu_test.dart) cobrem os dois destinos e uma troca de titular antes da reconstrução do menu.
- A busca passou para a apresentação compartilhada de `core`, que já possuía o contrato de cotações. O BLoC dos alertas passou para Explorar, sua única tela de edição. Os dois arquivos mantiveram o conteúdo original. O [teste da DI](../../../../test/app/market_bloc_scope_test.dart) resolve buscas independentes e a mesma instância de alertas. Os testes cobrem cancelamento, respostas tardias, indicação de salvamento e assinatura por titular.
- O [escopo do app](../../../../lib/app/portfolio_scope.dart) fornece [destinos tipados](../../../../lib/shared/portfolio/asset_destinations.dart) e o construtor da análise de IA. [Risco](../../../../test/features/risk_cerrado/risk_journey_test.dart) abre o lançamento com o ticker e a classe selecionados. A [composição do Raio-X](../../../../test/features/portfolio_assets_dividends_depth_test.dart) preserva o objeto, a origem da consulta, o modo de exibição e os retornos para gráfico e alerta. Proventos e Explorar conservam suas rotas. Simulador, Risco e Explorar chamam a mesma tela de lançamento.

## Proteção contra regressão

O [verificador do CI](../../../../tool/architecture/check.cjs) reconheceu as 12 entradas originais em oito arquivos ao analisar os 305 arquivos Dart de `2c47d03`. A árvore nova contém 308 arquivos Dart em `lib`. Nenhuma relação monitorada foi adicionada. Foram rejeitados um ciclo simulado e uma reexportação condicional de Autenticação para Ativos. Em um processo isolado, inserir em memória o import de Autenticação na Administração e a mesma entrada no inventário resultou em código de saída 1. O processo sem a violação terminou com 0. O [guia de arquitetura](../../../../docs/arquitetura-e-design.md#apresentações-independentes) descreve como manter o limite.

## Verificação final

- A DI gerada mudou apenas os caminhos e identificadores dos BLoCs movidos. O gerador repetiu avisos sobre `MarketQuotesRepository` e `MarketIntelligenceRepository`. Ambos estão registrados no arquivo gerado e o [teste de resolução](../../../../test/features/market_news/independent_market_loading_test.dart) passou. A segunda geração preservou o arquivo.
- `flutter analyze --no-pub` terminou sem ocorrências. O verificador de relatórios aprovou 1.419 testes unitários e de widgets e as mesmas oito integrações em dois cenários, com as amostras versionadas e com as capturas sintéticas de `9e34446`. Nenhum teste ignorado nos relatórios.
- Os 11 testes do [comparador](../../../../tool/contracts/README.md) passaram. As duas comparações preservaram as 86 rotas e 58 operações públicas. A API não mudou e a suíte .NET não foi executada neste recorte.
- `flutter build web --release --no-pub` gerou o artefato JavaScript. A simulação opcional de WebAssembly repetiu dois avisos de `image` 4.3.0.
- Validação local sem dados de investidores ou publicação. Para desfazer, reverta o commit do Flutter que contém esta proposta. O aceite integrado da E07 continua sujeito às provas das nove áreas e à adoção da E06.
