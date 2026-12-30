# Auditoria de consistência das telas

30/12/2026. Base: `origin/main` em `de9c309f`. Método: `flutter test test/widgetbook/cume_telas_capture.dart` com `CAPTURE_ONLY=-1440-` e `CAPTURE_ONLY=-390-`, 109 imagens do catálogo, tema escuro, dados fictícios. As imagens não entram no repositório: para refazer, rode os mesmos dois comandos.

Limites: no motor de teste o gráfico de velas é só um marcador. Cada história do catálogo tem os próprios dados, então valores diferentes entre telas não contam como achado. Nada foi conferido no app compilado.

## 1. O que a entrada promete

A entrada liga cinco momentos a cinco áreas (`auth_login_gate.dart`).

| Momento | Área | O que a área mostra | Cumpre |
|---|---|---|---|
| Euforia | Mercado | Cotações, índices e velas. Nada sobre a máxima nem sobre as compras | Não |
| Topo | Meus ativos | "Distância do topo" da carteira. As compras alfinetadas ficam no Raio-X, visão Técnica | Em parte |
| Arrependimento | Risco e metas | Abre com o medidor de concentração. A queda é o terceiro indicador de um cartão, sem a palavra topo | Não |
| Paciência | Proventos | Recebido, a receber, média e YoC. Os degraus ficam na Travessia, com um atalho | Em parte |
| Novo topo | Travessia | Linha com topos, marcos e hábitos, e uma frase | Sim |

### Depois da mudança

30/12/2026, na onda 8, pelas capturas do catálogo em 1440 e 390 e pelo código.

| Momento | Área | O que a área mostra agora | Cumpre |
|---|---|---|---|
| Euforia | Mercado | A frase traz só o peso do ativo na carteira ("VALE3 é 30,0% da sua carteira.") e um atalho para o Raio-X. Nada sobre a máxima nem sobre as compras | Não. A máxima não chega à tela (Q-07) |
| Topo | Meus ativos | "Distância do topo" da carteira e, com a contagem pronta, o caminho das compras em travessia para a aba Topos. A frase fala da maior classe | Em parte, melhor que antes |
| Arrependimento | Risco e metas | "Queda máxima" vem logo depois da frase, com a linha, o topo e o vão. A frase de abertura fala da concentração | Sim, com ressalva: sem série que confirme a queda, o cartão fica só com o texto (Q-13) |
| Paciência | Proventos | A frase conta os meses com renda. O próximo degrau continua como atalho, e os degraus, na Travessia | Em parte, melhor que antes |
| Novo topo | Travessia | Não mudou | Sim |

## 2. Duas vozes

Travessia: "4 superados, 2 em travessia.", "25 meses seguidos com aporte". Independência: "Prazo estimado: 2040". Telas da carteira: "Concentração", "Volatilidade", "Realizados".

Causa: `padroes.md` 4.2 pede título substantivo curto e deixa a frase do gráfico desligada por padrão. A Travessia e a entrada seguem outra regra.

## 3. Aberturas, do alto para baixo, em 1440

| Tela | Sequência |
|---|---|
| Visão geral | Aviso, número principal com 4 indicadores, seletor de visão, gráfico |
| Meus ativos | Número principal com um indicador embaixo e barras ao lado, busca, tabela |
| Proventos | Abas e ano, número principal com 3 indicadores, gráfico |
| Extrato | Contagem, busca, 3 indicadores sem principal, cartões |
| Risco e metas | Abas, cartões direto |
| Mercado | Busca, faixa de índices, ativo e gráfico |
| Panorama | Abas, busca, lista e resumo ao lado |
| Explorar | Abas, busca, tabela |
| Independência | Frase com o resultado, barra, 4 indicadores, parâmetros e gráfico |
| Travessia | Abas, título em cartaz com 4 indicadores, frase, gráfico |
| Imposto de Renda | Ano, passo numerado, grade de meses |

## 4. Nomes

| Ideia | Onde | Como aparece |
|---|---|---|
| Topo | Visão geral | "2,7% abaixo do topo" sob o gráfico, e a marca TOPO |
| | Meus ativos e Raio-X | "Distância do topo" |
| | Travessia | "1,4% abaixo do topo" e a aba Topos |
| | Risco e metas | "Queda máxima", sem a palavra topo |
| | Proventos, Mercado, Independência | Não aparece |
| Patrimônio | Visão geral | "Patrimônio total" (`overview_sections.dart`) |
| | Meus ativos | "Saldo em ativos" (`asset_perspectives.dart`) |
| | Travessia | "Patrimônio hoje" (`journey_line_tab.dart`) |
| | Independência | "Saldo da carteira" e "Patrimônio acumulado" (`fire_simulator_page_controls.dart`, `fire_answer.dart`) |
| Renda | Visão geral | "Proj. 12m" e "YoC" no alto; "Renda passiva" com "Recebido em 12 meses" e "Média mensal" |
| | Proventos | "Recebido em 2026" e "Média mensal" |
| | Travessia | "Renda mensal média · últimos 12 meses" |
| | Independência | "Renda passiva estimada (30 anos)" |
| Independência | Menu e tela | "Independência financeira" |
| | Visão geral | "Progresso FIRE" (`overview_sections_operations.dart`) |

`CntTerm.distanciaDoPico` tem o rótulo "Do topo"; as telas escrevem "Distância do topo" por fora do catálogo de termos.

## 5. Caminhos

Fora da Travessia, levam a ela a lembrança da Visão geral (`lib/app/portfolio_overview.dart`) e o próximo degrau em Proventos (`lib/app/router/app_router.dart`). No Raio-X, "Em travessia há N meses" (`purchase_crossings.dart`) é texto. Risco e metas não leva à Travessia.
