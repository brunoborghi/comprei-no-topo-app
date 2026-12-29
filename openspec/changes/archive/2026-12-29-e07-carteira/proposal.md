# E07 · Consumidores externos da carteira

Partir de `b73733b` e eliminar as 45 referências externas à apresentação de Carteira. Preservar o único PortfolioBloc, a fila de comandos, o titular, os recibos, as leituras da E06, a privacidade, os destinos e os componentes visuais. As outras 12 referências entre apresentações continuam no plano.

1. Separar filtros reaproveitados, cálculo de distribuição e leitura observável. Compor ações pela aplicação sem expor eventos internos ou a troca de conta aos consumidores.
2. Migrar consumidores de leitura, painel de metas, cotações e novas tentativas. Conferir carregamento inicial, falha, leitura parcial, exibição e retomada.
3. Migrar comandos dos fluxos de conta, importação, produtos, avaliação e lançamento. Verificar titular, tentativas, confirmação pendente, cancelamento e atualização após escrita.
4. Impedir dependências externas da apresentação de Carteira, inclusive por reexportação. Preservar a referência das demais dependências, conferir o grafo completo e executar análise, testes, contratos e build Web.

O aceite é local ao Flutter. Sem mudança de endpoints, persistência ou publicação.

## Resultado estrutural

O inventário passou de 57 para 12 relações entre apresentações. Saíram exatamente 45 relações em 17 arquivos de sete funcionalidades. Por origem foram 13 em Ativos, oito em Explorar, oito em Mercado, cinco em IA e Importação, cinco em Risco, três em Autenticação e três em Proventos.

| Destino anterior | Relações | Limite implementado |
|---|---:|---|
| BLoC e estado | 27 | [Leitura tipada](../../../../lib/features/portfolio/application/portfolio_view.dart) e [fluxo observável](../../../../lib/shared/portfolio/portfolio_feed.dart) do mesmo BLoC. Seletores e listeners continuam na tela. |
| Eventos | 8 | [Ações específicas](../../../../lib/features/portfolio/application/portfolio_actions.dart) e atualização ligadas no [escopo do app](../../../../lib/app/portfolio_scope.dart). O [rascunho](../../../../lib/features/portfolio/application/transaction_draft.dart) mantém os campos da tentativa e o BLoC continua serializando os comandos. |
| Filtros, falha de leitura, gráfico e pulso | 6 | [Controles compartilhados](../../../../lib/shared/portfolio) mantêm a visibilidade, os intervalos, o tema e os estados parciais. |
| Metas e distribuição | 4 | [Cálculos do domínio](../../../../lib/features/portfolio/domain/services/overview_targets.dart) e [composição dos painéis de Risco](../../../../lib/app/risk_cerrado.dart). |

O [verificador](../../../../tool/architecture/check.cjs) rejeitou as mesmas 45 relações ao ler os 299 arquivos Dart de `b73733b` em memória. O teste de regressão inclui reexportação condicional, `part`, contrato ligado a UI ou rede, controle ligado à DI e ciclo por controle compartilhado. A referência mantém apenas as 12 entradas originais com destino a Ativos (6), Autenticação (2), IA e Importação (2) e Mercado (2).

## Verificação por etapa

A análise estática passou em cada grupo. Os grupos se sobrepõem e seus totais não devem ser somados.

| Grupo | Testes aprovados |
|---|---:|
| Filtros, distribuição e apresentação de valores | 72 |
| Leitura, extrato, cotações e telas consumidoras | 207 |
| Risco, composição e troca de titular | 24 |
| Conta, recálculo, importação e recuperação | 114 |
| Produtos e avaliação de ativos | 142 |
| Lançamento rápido, rascunho, tentativas e integridade | 156 |
| Releitura após escrita e ações tardias | 124 |

Os [testes do escopo](../../../../test/app/portfolio_scope_test.dart) distinguem repetição manual de releitura após importação. Concluir a importação substitui uma leitura anterior da mesma sessão. Uma ação da conta A não pode recarregar ou recalcular a conta B. A confirmação depende da revisão e da prévia vigentes. Remover o escopo cancela sua assinatura local e preserva o BLoC da DI. Consulte as [instruções para novas entregas](../../../../docs/arquitetura-e-design.md#consumidores-da-carteira).

## Validação local em 26/12/2026

- Duas execuções incrementais de `build_runner` preservaram a DI gerada. O [teste dos registros de Mercado](../../../../test/features/market_news/independent_market_loading_test.dart) passou. A única mudança no lockfile foi declarar `provider` 6.1.6 como dependência direta para os seletores do fluxo.
- `flutter analyze --no-pub` terminou sem ocorrências. Passaram 1.413 testes unitários e de widgets. As mesmas oito integrações passaram com as amostras do repositório e com as capturas sintéticas da API `9e34446`. O verificador dos relatórios confirmou a conclusão sem testes ignorados.
- O [comparador de contratos](../../../../tool/contracts/README.md) aprovou os 11 testes e as duas comparações, com 86 rotas e 58 operações públicas. A API não mudou e a suíte .NET não foi reexecutada.
- `flutter build web --release --no-pub` gerou o artefato JavaScript. A simulação opcional de WebAssembly repetiu os dois avisos de `image` 4.3.0. Sem dados de investidores, publicação ou alteração de persistência.
- Para desfazer o recorte, reverta apenas o commit do Flutter que inclui esta proposta. A E07 continua em validação local e a ativação depende da E06.
