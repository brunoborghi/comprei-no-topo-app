# Rotas do app

Para quem cria um link para uma tela ou procura qual código atende um endereço. Ao fim, você sabe os endereços que existem e os parâmetros que cada um lê.

A fonte são [app_router.dart](../../lib/app/router/app_router.dart), que liga endereço e página, e [app_destination.dart](../../lib/core/navigation/app_destination.dart), que dá nome, grupo e ordem do menu. As rotas da API são outro assunto: ver [Contratos](contratos.md).

Na Web, o endereço vem depois de `#`: `/#/ativos?ticker=ABCD11`. Os códigos desta página são fictícios.

## Telas

| Endereço | Tela | Parâmetros |
|---|---|---|
| `/visao-geral` | Visão geral. É a tela inicial | `painel=avisos` abre a caixa de avisos |
| `/bussola` | Bússola | `tab`: `achados`, `carta`, `perguntas`, `espelho`, `e-se` |
| `/ativos` | Meus ativos | `ticker` abre o Raio-X do ativo |
| `/proventos` | Proventos | `ticker`; `tab=mapa` |
| `/extrato` | Extrato | `month`, `q`, `ticker`; `tab=a-receber` |
| `/risco` | Risco e metas | `tab=metas` |
| `/mercado` | Mercado | `symbol` |
| `/noticias` | Panorama de mercado | `tab`: `noticias`, `focus`, `indicadores`, `tesouro`, `fluxo`, `calendario`; `ticker` |
| `/explorar` | Explorar ativos | `tab`: `buscador`, `fiis`, `comparador`, `alertas`; `ticker` |
| `/fire` | Independência financeira | nenhum |
| `/travessia` | Travessia | `tab`: `linha`, `topos`, `renda`, `habitos`, `retrospectiva` |
| `/ir` | Imposto de Renda | nenhum |
| `/pendencias` | Pendências | nenhum |
| `/admin` | Administração. Só aparece no menu de quem administra | `tab`: `estado`, `config`, `acesso`, `consumo`, `historico` |

Parâmetro ausente ou desconhecido abre a tela no estado padrão.

## Endereços que levam a outro

| Endereço | Vai para |
|---|---|
| `/avisos` | `/visao-geral?painel=avisos` |
| `/proventos?tab=extrato` ou `/proventos` com `month` | `/extrato`, com os demais parâmetros |
| `/assets` | `/ativos`, com os parâmetros |
| `/market` | `/mercado`, com os parâmetros |
| `/explore` | `/explorar`, com os parâmetros |
| `/dividends` | `/proventos`, com os parâmetros |

## O que não é rota

- A entrada e o acesso restrito: aparecem no lugar do app enquanto a sessão não está liberada.
- O Raio-X, o registro de movimentação, a conta e os demais painéis: abrem sobre a tela.
- Endereço que não existe mostra uma página própria, com o caminho para a Visão geral.

`/risco` e `/fire` podem ser desligadas por quem administra. A tela sai do menu e da busca, e o endereço explica que ela não está disponível.

Para acrescentar uma rota, siga [Criar uma tela](../guias/nova-tela.md).

Conferido em 2027-01-02.
