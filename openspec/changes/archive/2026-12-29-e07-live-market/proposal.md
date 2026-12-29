# E07 · Preferência da faixa de índices

Preservar a seleção local de índices ao abrir o mercado e ao reabrir o app. Manter a chave `live_market_macro_strip_v1`, o escopo por dispositivo, a ordem dos símbolos e os cinco índices padrão. O BLoC recebe uma porta de domínio. Somente o adaptador conhece o SDK de preferências.

- Uma preferência ausente ou sem símbolos úteis usa a seleção padrão.
- Duas edições rápidas devem ser persistidas em ordem. A seleção feita pelo usuário não pode mudar por mutação da lista entregue à tela.
- Fechar o BLoC enquanto a persistência estiver em curso não deve iniciar uma consulta tardia.
- Não alterar os intervalos de atualização, as fontes de cotações, os gráficos ou as assinaturas.

## Resultado local de 26/12/2026

O [BLoC e o adaptador](../../../../docs/arquitetura-e-design.md#preferência-do-mercado-ao-vivo) usam a porta registrada por `injectable`. A referência de arquitetura perdeu apenas o acesso a `SharedPreferences` na apresentação de mercado.

Passaram 56 testes focados, incluindo os [testes do BLoC](../../../../test/features/market_news/presentation/bloc/live_market_bloc_test.dart) e a [verificação das consultas de abertura](../../../../test/features/market_news/independent_market_loading_test.dart). O gerador repetiu os avisos anteriores sobre `MarketQuotesRepository` e `MarketIntelligenceRepository`. Ambos constam no arquivo gerado. O teste de abertura valida os registros e resolve a inteligência de mercado com transporte local. O teste da faixa resolve o BLoC gerado com o adaptador de preferências real e substitutos para os dois repositórios remotos.

Análise estática limpa, 1.394 testes unitários e de widgets e oito integrações aprovadas. As oito integrações passaram com os exemplos versionados e com as novas capturas locais da API. As duas execuções cobrem os mesmos casos. O comparador validou 86 rotas e 58 operações públicas e passou em seus 11 testes.

Para desfazer este recorte, retornar ao app `f728fa0`. A chave e o formato de armazenamento são os mesmos.
