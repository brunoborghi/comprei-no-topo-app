# Auditoria de UX e linguagem · 27/12/2026

## Como foi feita

- **Base:** `origin/main` em 8856459 (E10 integrada), Flutter 3.50.3, build web de produção.
- **Execução:** o app real, com autenticação, Firestore e API substituídos por versões locais em `tool/ux_sim`. A pessoa e a carteira são fictícias (13 posições, 8 classes, 84 movimentações).
- **Larguras:** 320, 390, 768, 1200 e 1440 px. Temas escuro e claro. Texto a 100% e 200%.
- **Situações:** carteira completa, parcial (2 de 13 sem preço), vazia, com falha geral e com resposta lenta.
- **Login:** build ligado à configuração real, só até a tela de entrada.

### O que esta auditoria não comprova

- Não houve sessão com dados reais. A API de produção não aceita chamadas de `localhost`, e isso não foi contornado.
- O celular foi avaliado na largura do navegador, não em aparelho Android ou iOS.
- Não houve leitor de tela, medição de contraste nem teste com usuários. O efeito sobre a compreensão é uma hipótese a validar.
- A administração ficou fora do escopo.
- Nem toda tela foi vista em toda combinação de tema, largura e situação. A coluna de evidência diz o que foi observado.

### Particularidades da simulação que não são defeitos

Rentabilidade igual em todas as classes, VOO marcado como "B3", "2048 vendas no ano" no Imposto de Renda, logos ausentes, salto na última vela e contagem de alertas divergente vieram dos dados fictícios.

## O que já funciona e deve ser preservado

- **Pendências** é o melhor texto do produto: diz o problema, a consequência e dois passos ([14](evidencias/14-pendencias-parcial.jpg)). Serve de modelo.
- A carteira vazia na Visão Geral oferece três caminhos claros.
- A máscara de valores cobre saldo, percentual e direção do ícone.
- A 200% o conteúdo reflui sem cortar valores, e a barra inferior passa para duas linhas.
- O patrimônio cabe inteiro em 320 px ([02](evidencias/02-visao-geral-320-claro.jpg)).
- O registro começa com quantidade vazia e mostra o resumo antes de salvar.
- Conta e preferências usam linguagem direta.

## Prioridades

- **P0:** a tela afirma algo falso ou leva a uma conclusão errada.
- **P1:** a pessoa não entende ou demora numa tarefa central.
- **P2:** acabamento e consistência.

Caminhos abreviados: `F/` = `lib/features/`, `C/` = `lib/core/`.

## Confiança no dado

| ID | Observado | Causa no código | Direção |
|---|---|---|---|
| A01 · P0 | Mercado com o serviço fora do ar mostra "Serviço temporariamente indisponível" e, logo abaixo, "Ao vivo (7s)" em verde ([11](evidencias/11-mercado-erro.jpg)) | O selo só considera a pausa: `F/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart:484` | Derivar o selo da última resposta válida |
| A02 · P0 | Classe sem preço aparece como "R$ 0,00 · Parcial" ([04](evidencias/04-ativos-parcial.jpg)) | Saldo formatado sem checar ausência: `F/assets/presentation/widgets/asset_class_row.dart:182` | "Sem preço" no valor. Somar só o que existe |
| A03 · P0 | Carteira vazia em Proventos mostra R$ 0,00, 0,00% e gráfico com eixo de R$ 0,60 a R$ 1 ([06](evidencias/06-proventos-vazio.jpg)) | A tela não usa o vazio compartilhado: `F/dividends/presentation/pages/dividends_ledger_page_layout.dart:123` | Vazio próprio, com o próximo passo |
| A04 · P0 | Carteira vazia em Risco mostra "0,0%" de concentração em verde, acima de quatro traços ([09](evidencias/09-risco-vazio.jpg)) | Aviso e indicadores aparecem juntos: `F/risk_cerrado/presentation/pages/risk_cerrado_page_layout.dart:151` | Substituir os indicadores pelo vazio |
| A05 · P0 | "Rent." pode exibir a variação sobre o custo, ou 0,00%, quando não há rentabilidade | Sem preço ou custo, a API envia o valor nulo e o método `unavailable` (`AssetPricing.cs`). O app só trata `modified_dietz_monthly` (`F/portfolio/domain/entities/portfolio_asset_entity.dart:113`) e usa a variação. O valor também entra na média da classe (`F/assets/domain/services/asset_class_summary_service.dart:93`) | Tratar todo valor nulo como indisponível e retirá-lo da média |
| A06 · P0 | Em Proventos, a comparação com o ano anterior exibiu +2.296,60% contra um ano de poucos meses | O ano corrente até hoje é comparado com o ano anterior inteiro: `F/dividends/domain/services/dividends_analytics_service.dart:376`. Com o ano anterior zerado, o cálculo devolve 100% | Comparar os mesmos meses. Os totais mensais dos dois anos já estão no app |
| A07 · P1 | Carteira parcial: patrimônio de R$ 149 mil, capital aplicado de R$ 158 mil e resultado de +R$ 25 mil | O patrimônio e o resultado excluem os 2 ativos sem preço, o capital não: `F/portfolio/presentation/widgets/overview_sections.dart:188` | Dizer o que ficou de fora junto do valor. Igualar a base no gráfico |
| A08 · P1 | Na falha, a mesma notícia aparece duas vezes, e o aviso cobre controles do gráfico ([03](evidencias/03-visao-geral-erro.jpg), [11](evidencias/11-mercado-erro.jpg)) | Mensagem na página em `F/portfolio/presentation/pages/portfolio_overview_page.dart:112` e aviso global em `lib/app/app.dart:204` | Falha de leitura fica na superfície. O aviso flutuante serve para resultado de ação |
| A09 · P1 | "Estimado N/D" aparece sempre em "A receber" | Texto fixo: `F/dividends/presentation/pages/dividends_ledger_page_income.dart:79` | Omitir enquanto não houver estimativa |
| A10 · P1 | Sem gráfico, a origem da cotação vira "TradingView v5" | Texto de reserva: `F/market_news/presentation/pages/live_market_page_quote.dart:208` | Omitir a origem ausente |

## Linguagem

| ID | Observado | Causa no código | Direção |
|---|---|---|---|
| L01 · P1 | Termos técnicos sem tradução: Sharpe, Beta, HHI, VaR, TWR, Dietz, YoC, DY, SWR, LPA, VPA, DPA, DRE | Rótulos soltos em cada tela, como `F/portfolio/presentation/widgets/overview_sections_risk.dart:68` | Catálogo único e ajuda no contexto |
| L02 · P1 | "Var." e "Rent." lado a lado, com sinais opostos e sem explicação | `F/assets/presentation/pages/assets_page.dart:923`, `F/assets/presentation/widgets/asset_class_row.dart:204` | "Sobre o custo" e "Rentabilidade" |
| L03 · P1 | Sete nomes para registrar uma operação | `lib/app/cnt_command_bar.dart:203`, `F/assets/presentation/widgets/quick_composer_sheet_layout.dart:105`, `F/explore_fire_tax/presentation/pages/fire_simulator_page.dart:767`, `F/market_news/presentation/widgets/treasury_flow_tab.dart:507` | "Registrar" no app inteiro |
| L04 · P1 | Mensagens expõem allowlist, backend, token, Firestore, HTTP e código da falha | `C/network/dio_client.dart:121`, `C/network/dio_client.dart:137`, `C/network/cnt_auth_client.dart:261`, `F/auth/data/repositories/auth_repository_impl.dart:337` | Tradução única por tipo de falha |
| L05 · P1 | Texto bruto do servidor vai para a tela | `serverMessage ??` em `C/network/dio_client.dart:130` | Exibir só mensagem associada a código conhecido |
| L06 · P1 | Meses como "2025-02" e "2026-12" nos gráficos e seletores | `F/portfolio/presentation/widgets/overview_history.dart:88` | "fev/2025" |
| L07 · P1 | "Patrimônio FIRE R$ 2.400.000,00" parece saldo, mas é a meta ([12](evidencias/12-independencia-1440.jpg)) | `F/explore_fire_tax/presentation/pages/fire_simulator_page.dart:160` | "Quanto você precisa juntar" |
| L08 · P1 | "Exercício 2027" domina uma tela sobre 2026 | `F/explore_fire_tax/presentation/pages/tax_report_page.dart:75` | "Imposto de 2026" e "declaração em 2027" |
| L09 · P1 | O resumo por IA termina em "Modelo: … (fallback) • cache" | `F/ai_import_export/presentation/widgets/ai_market_briefing_card.dart:182` | Mover para "Sobre este resumo" |
| L10 · P2 | Maiúsculas em cada palavra em alguns títulos e só na primeira em outros | `C/navigation/app_destination.dart` e títulos de seção | Só a primeira palavra e nomes próprios |
| L11 · P2 | "pp" e "p.p." | `C/widgets/cnt_analytical_charts.dart:797`, `F/assets/presentation/widgets/asset_perspectives.dart:42` | "p.p." com explicação na primeira ocorrência |
| L12 · P2 | Câmbio e DY com ponto decimal | `F/assets/presentation/widgets/security_raiox_pane_layout.dart:189`, `F/explore_fire_tax/presentation/pages/fire_simulator_page.dart:745` | Formatador pt-BR |
| L13 · P2 | Aviso cita Nubank e Investidor 10 como se valessem para todos | `F/portfolio/presentation/widgets/management_returns_table.dart:145` | "instituição" e "origem dos dados" |
| L14 · P2 | Subtítulos descrevem recursos: "gráficos candlestick", "Buscador fundamentalista", "Bola de Neve" | `C/navigation/app_destination.dart:92` | Dizer o que a pessoa consegue fazer |
| L15 · P2 | "Resumo Diário Inteligente com IA" e "Gerar Briefing" | `F/ai_import_export/presentation/widgets/ai_market_briefing_card.dart:106` | "Resumo do dia" e "Gerar resumo" |

## Leitura e composição por tela

| ID | Tela | Observado | Direção |
|---|---|---|---|
| V01 · P1 | Visão Geral | O patrimônio aparece duas vezes na primeira tela ([01](evidencias/01-visao-geral-1440-claro.jpg)) | O gráfico mostra o valor do ponto escolhido só durante a exploração |
| V02 · P1 | Visão Geral | Cerca de três telas no desktop e mais de seis no celular. Seis indicadores de risco, um por linha | Resumo de risco com até três sinais e acesso à tela completa |
| V03 · P1 | Visão Geral | Metas repetem o editor completo de Risco e metas | Mostrar os maiores desvios e um acesso para ajustar |
| V04 · P1 | Meus Ativos | Na Lista, a data da cotação vem em negrito acima do nome (`F/assets/presentation/pages/assets_page.dart:789`) | Nome primeiro. Data só se diferir do restante da lista |
| V05 · P1 | Meus Ativos | No celular e no tablet, o saldo total não aparece no topo | Total e quantidade em uma linha |
| V06 · P1 | Raio-X | No celular, três abas viram lista empilhada e centralizada ([05](evidencias/05-raio-x-390.jpg)). Os nomes não cabem (`F/assets/presentation/widgets/security_raiox_pane_layout.dart:52`) | "Análise", "Resultados" e "Movimentações" em uma linha |
| V07 · P1 | Raio-X | "Valuation indisponível: faltam preço, LPA, VPA ou DPA reais" ocupa a aba inicial | Abrir na primeira aba com conteúdo |
| V08 · P1 | Proventos | Card de ações americanas acima do total recebido | Total do ano primeiro |
| V09 · P1 | Proventos | O gráfico destaca R$ 0,00 do mês corrente em um ano de R$ 7.541 | Destacar o total do ano até a pessoa escolher um mês |
| V10 · P1 | Extrato | "Aportes − retiradas R$ 0,00" é o indicador principal ([07](evidencias/07-extrato-390.jpg)). `F/dividends/presentation/widgets/statement_widgets.dart:69` | Omitir quando não houver aportes. Liderar com o que existe |
| V11 · P1 | Extrato | Pagamento futuro no topo, junto dos já pagos | Grupo "Previstos" separado |
| V12 · P1 | Risco | "845" sem escala, enquanto a Visão Geral diz "Diversificada" para o mesmo índice ([08](evidencias/08-risco-1200.jpg)). `F/risk_cerrado/presentation/pages/risk_cerrado_page.dart:151` | Palavra primeiro, número na ajuda |
| V13 · P1 | Risco | Matriz de correlação aberta por padrão com "n=22" e "Dietz modificado" (`F/risk_cerrado/presentation/pages/risk_cerrado_page_exposure.dart:122`) | Fechada, com resumo em uma frase |
| V14 · P1 | Mercado | Três horários próximos e a fonte "brapi" no cabeçalho ([10](evidencias/10-mercado-768.jpg)) | Um horário. Fonte na ajuda |
| V15 · P1 | Mercado | EMA, SMA, BB, RSI e MACD sempre visíveis. Seletor "15s / 30s" sem rótulo | Agrupar em "Indicadores". Intervalo com rótulo, dentro das opções |
| V16 · P1 | Independência financeira | "Editar valores" encosta em "Saldo da carteira" e "Aporte mensal" ([12](evidencias/12-independencia-1440.jpg)). `F/explore_fire_tax/presentation/pages/fire_simulator_page.dart:986` | Espaço padrão entre os blocos |
| V17 · P1 | Explorar | Gráfico, alerta e registro só com ícones ([15](evidencias/15-explorar-390.jpg)) | Uma ação nomeada e as demais em menu |
| V18 · P1 | Imposto de Renda | Muitas ações com o mesmo peso. Aviso legal no rodapé | Uma ação principal por etapa. Aviso junto do valor |
| V19 · P2 | Registro | No desktop, o botão de fechar fica no meio do painel por causa do resumo lateral | Canto superior direito |
| V20 · P2 | Registro | "Taxas / Emolumentos" e classe exigida mesmo com ticker conhecido ([13](evidencias/13-lancamento-390.jpg)) | "Taxas" e classe preenchida e editável |
| V21 · P2 | Todas | Abas esticadas em algumas telas e à esquerda em outras | Regra única por largura |
| V22 · P2 | Todas | Sharpe amarelo, Beta azul, HHI verde e desvios roxos não seguem um significado | Cor reservada para ganho, perda, atenção e seleção |
| V23 · P2 | Celular | "Panorama de Mercado" quebra em duas linhas no cabeçalho | Usar o nome curto |
| V24 · P2 | Visão Geral e Risco vazio | Espaços inconsistentes entre aviso, indicador e legenda | Ritmo de 8, 16 e 24 |

## Divergência entre tokens e documentação

O tema claro usa branco puro, como `openspec/contracts/design-tokens.json:99` publica. `AGENTS.md`, a regra 03, a spec e o guia visual ainda descrevem "papel quente" (`#F4F1EA`). **Decidido em 27/12/2026:** vale o branco. O app não muda e a documentação é corrigida na tarefa 0.2.
