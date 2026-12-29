# E07 · Controles compartilhados do Flutter

Retirar os quatro acessos a preferências e os dois acessos a Dio em `core/presentation` e `core/widgets`. Manter o contrato da API, as chaves locais, o comportamento de apresentação e os limites de atualização da E06.

1. Tema, privacidade, tamanho das páginas e acessibilidade devem sobreviver à reabertura. O perfil local e os Cubits devem interpretar os valores da mesma forma.
2. Uma nova verificação de saúde cancela a anterior. Uma resposta antiga ou recebida após o fechamento do Cubit não pode alterar o estado.
3. O logo usa a sessão autorizada e a origem configurada. Preservar monograma, detecção de SVG, cache em memória e agrupamento de chamadas concorrentes. Impedir reuso de conteúdo ou falhas entre sessões. O Widgetbook continua sem rede.
4. O verificador de arquitetura deve detectar regressões nos controles, incluindo reexportações e imports condicionais. O inventário anterior às seis remoções já registrava outras 70 ocorrências em funcionalidades. Não alterar essa referência.

## Implementação e verificação local

| Limite | Implementação | Evidência |
|---|---|---|
| Preferências | `DevicePreferences` e `SharedDevicePreferences` atendem os quatro Cubits e o perfil local com as sete chaves anteriores. Chave da máscara ausente mantém o padrão e valor de tipo inválido mantém os números ocultos. | [Reabertura, persistência e DI](../../../../test/core/preferences/device_preferences_test.dart). 34 testes no grupo de preferências, paginação, acessibilidade, privacidade e catálogo. |
| Saúde | `ApiHealthProbe` fornece uma operação cancelável. O serviço mantém HTTP e interpretação da resposta fora do Cubit. | [Serviço](../../../../test/core/network/api_health_service_test.dart) e [concorrência](../../../../test/core/presentation/cubit/api_health_cubit_test.dart). 21 testes com o painel administrativo. |
| Logos | `AssetLogoScope` recebe `AssetLogos` na composição. A URL e o token deixam de ser parâmetros do widget ou substituições globais de teste. O catálogo usa o monograma sem depender de uma chave global. | [Transporte, cache e sessão](../../../../test/core/network/asset_logo_service_test.dart) e [troca de ativo](../../../../test/core/widgets/cnt_content_states_test.dart). 39 testes com autenticação, mercado, pagadores e catálogo. |

Os grupos se sobrepõem e estão incluídos na suíte completa. O [verificador de arquitetura](../../../../tool/architecture/check.cjs) reprovou os seis imports diretos ao reavaliar os controles de `75683bf`. A regra adicional identificou duas dependências concretas em `core/network` nesses mesmos arquivos. A versão atual não tem ocorrências de nenhum dos dois grupos. O inventário das funcionalidades mantém 63 referências entre apresentações e sete pares com ciclos.

Repetir os [comandos de validação](../../../../tool/contracts/README.md) e seguir as [regras de composição](../../../../docs/arquitetura-e-design.md#controles-compartilhados). A reversão deste recorte é local ao Flutter e dispensa migração de dados.

Em 26/12/2026, `flutter analyze --no-pub` passou sem apontamentos. Passaram 1.406 testes unitários e de widgets, as oito integrações com amostras versionadas e a repetição com capturas sintéticas de `9e34446`. Os 11 testes do comparador passaram. As 86 rotas e 58 operações públicas foram preservadas. O build Web release em JavaScript passou. A verificação opcional de WebAssembly repetiu dois avisos no pacote `image` 4.3.0. O gerador de DI repetiu os avisos de `MarketQuotesRepository` e `MarketIntelligenceRepository`. A [resolução dos registros](../../../../test/features/market_news/independent_market_loading_test.dart) foi conferida nos testes. Sem publicação ou execução contra contas reais.
